## How it works

A - B is computed as A + (NOT B) + 1 (two's complement) on a 4-bit parallel adder made of four
full adders with the carry in tied to 1. No carry out means A < B, i.e. a borrow (negative result).

For the demo board display, a second parallel adder takes the magnitude |A - B| (when negative it
inverts the bits and adds 1), and a hex-to-7-segment decoder shows it as one hex digit. The decimal
point is the minus sign.

The raw result is also available on the bidirectional pins: uio[3:0] = A - B (4-bit two's
complement) and uio[4] = borrow.

| Signal | Pins |
|--------|------|
| A (A3..A0) | in3..in0 |
| B (B3..B0) | in7..in4 |
| 7-segment display | out0..out6 = segments a..g, out7 = decimal point (minus sign) |
| Raw difference / borrow | uio0..uio3 / uio4 (outputs) |

## How to test

Select the project in Tiny Tapeout Commander (or with the RP2350 SDK), set A with in0-in3 and
B with in4-in7. The display shows |A - B| in hex; the decimal point is lit when the result is negative.

| A | B | Display | uio[4:0] |
|---|---|---------|----------|
| 0101 (5) | 0011 (3) | `2` | 0 0010 |
| 0011 (3) | 0101 (5) | `2.` (minus) | 1 1110 |
| 1111 (15) | 0000 (0) | `F` | 0 1111 |
| 0000 (0) | 1111 (15) | `F.` (minus) | 1 0001 |

No clock is needed (purely combinational).

## External hardware

None. Uses the DIP switches and 7-segment display on the Tiny Tapeout demo board.
