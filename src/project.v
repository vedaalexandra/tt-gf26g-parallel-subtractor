/*
 * Copyright (c) 2026 vedaalexandra
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

// 1-bit full adder
module vedaalexandra_sub_full_adder (
    input  wire a,
    input  wire b,
    input  wire cin,
    output wire sum,
    output wire cout
);
  assign sum  = a ^ b ^ cin;
  assign cout = (a & b) | (cin & (a ^ b));
endmodule

// 4-bit parallel (ripple carry) adder built from 4 full adders
module vedaalexandra_sub_adder4 (
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       cin,
    output wire [3:0] sum,
    output wire       cout
);
  wire [4:0] c;
  assign c[0] = cin;
  genvar i;
  generate
    for (i = 0; i < 4; i = i + 1) begin : g_fa
      vedaalexandra_sub_full_adder fa (.a(a[i]), .b(b[i]), .cin(c[i]), .sum(sum[i]), .cout(c[i+1]));
    end
  endgenerate
  assign cout = c[4];
endmodule

module tt_um_vedaalexandra_parallel_subtractor (
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);
  wire [3:0] diff;
  wire       cout;

  // A - B = A + ~B + 1 (two's complement). A = ui_in[3:0], B = ui_in[7:4]
  vedaalexandra_sub_adder4 adder (.a(ui_in[3:0]), .b(~ui_in[7:4]), .cin(1'b1), .sum(diff), .cout(cout));

  // No carry out means A < B, i.e. a borrow (result is negative)
  wire borrow = ~cout;

  assign uo_out  = {3'b000, borrow, diff};
  assign uio_out = 8'b0;
  assign uio_oe  = 8'b0;

  wire _unused = &{ena, clk, rst_n, uio_in, 1'b0};
endmodule
