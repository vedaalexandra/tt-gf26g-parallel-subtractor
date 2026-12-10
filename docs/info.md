## How it works

A - B is computed as A + (NOT B) + 1 (two's complement) on a 4-bit parallel adder
of four full adders, with the carry in tied to 1. out0-out3 hold the 4-bit difference.
out4 is the borrow: it is 1 when A < B, and then out0-out3 hold the result in two's
complement (out4..out0 read as a 5-bit signed number).

| Signal | Pins |
|--------|------|
| A (A3..A0) | in3..in0 |
| B (B3..B0) | in7..in4 |
| Result | see the pinout table |

## How to test

Set A with switches in0-in3 and B with in4-in7, then read the outputs in binary
(LEDs or a logic analyzer). Example: A = 0101 (5), B = 0011 (3): out4..out0 = 0 0010 (2). A = 0011, B = 0101: out4..out0 = 1 1110 (-2).

## External hardware

None. Uses the DIP switches on the Tiny Tapeout demo board; read the outputs as binary.
