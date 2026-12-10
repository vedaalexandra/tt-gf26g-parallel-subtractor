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

// Hex digit to 7-segment decoder for the Tiny Tapeout demo board.
// seg = {g,f,e,d,c,b,a}, active high (uo_out[0]=a ... uo_out[6]=g, uo_out[7]=dp)
module vedaalexandra_sub_hex_to_7seg (
    input  wire [3:0] hex,
    output reg  [6:0] seg
);
  always @(*) begin
    case (hex)
      4'h0: seg = 7'b0111111;
      4'h1: seg = 7'b0000110;
      4'h2: seg = 7'b1011011;
      4'h3: seg = 7'b1001111;
      4'h4: seg = 7'b1100110;
      4'h5: seg = 7'b1101101;
      4'h6: seg = 7'b1111101;
      4'h7: seg = 7'b0000111;
      4'h8: seg = 7'b1111111;
      4'h9: seg = 7'b1101111;
      4'hA: seg = 7'b1110111;
      4'hB: seg = 7'b1111100;
      4'hC: seg = 7'b0111001;
      4'hD: seg = 7'b1011110;
      4'hE: seg = 7'b1111001;
      default: seg = 7'b1110001;  // F
    endcase
  end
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

  // Parallel subtractor: A - B = A + ~B + 1 (two's complement)
  // A = ui_in[3:0], B = ui_in[7:4]
  vedaalexandra_sub_adder4 sub (.a(ui_in[3:0]), .b(~ui_in[7:4]), .cin(1'b1), .sum(diff), .cout(cout));

  // No carry out means A < B (borrow, negative result)
  wire borrow = ~cout;

  // Magnitude for the display: if negative, negate the two's complement result
  // (invert the bits and add 1, using the same parallel adder)
  wire [3:0] magnitude;
  wire       unused_c;
  vedaalexandra_sub_adder4 neg (.a(diff ^ {4{borrow}}), .b(4'b0000), .cin(borrow), .sum(magnitude), .cout(unused_c));

  wire [6:0] seg;
  vedaalexandra_sub_hex_to_7seg dec (.hex(magnitude), .seg(seg));

  // 7-segment display: |A - B| as a hex digit, decimal point = minus sign
  assign uo_out  = {borrow, seg};
  // Raw binary result for the RP2350 / logic analyzer: uio[3:0] = A - B (two's complement), uio[4] = borrow
  assign uio_out = {3'b000, borrow, diff};
  assign uio_oe  = 8'b00011111;

  wire _unused = &{ena, clk, rst_n, uio_in, unused_c, 1'b0};
endmodule
