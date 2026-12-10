# SPDX-FileCopyrightText: © 2026 vedaalexandra
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles

# 7-segment patterns {g,f,e,d,c,b,a}, active high
SEG = [0b0111111, 0b0000110, 0b1011011, 0b1001111, 0b1100110, 0b1101101,
       0b1111101, 0b0000111, 0b1111111, 0b1101111, 0b1110111, 0b1111100,
       0b0111001, 0b1011110, 0b1111001, 0b1110001]


@cocotb.test()
async def test_subtractor(dut):
    clock = Clock(dut.clk, 10, unit="us")
    cocotb.start_soon(clock.start())
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 5)
    dut.rst_n.value = 1

    for a in range(16):
        for b in range(16):
            dut.ui_in.value = (b << 4) | a
            await ClockCycles(dut.clk, 1)
            borrow = 1 if a < b else 0
            # Display: |A - B| as hex, decimal point = minus sign
            exp_uo = (borrow << 7) | SEG[abs(a - b)]
            # Raw data on uio: A - B (4-bit two's complement) and borrow
            exp_uio = (borrow << 4) | ((a - b) & 0xF)
            assert int(dut.uo_out.value) == exp_uo, f"A={a} B={b}: display {int(dut.uo_out.value):08b} != {exp_uo:08b}"
            assert int(dut.uio_out.value) == exp_uio, f"A={a} B={b}: uio {int(dut.uio_out.value):08b} != {exp_uio:08b}"
            assert int(dut.uio_oe.value) == 0b00011111
    dut._log.info("All 256 combinations passed")
