![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg) ![](../../workflows/test/badge.svg) ![](../../workflows/fpga/badge.svg)

# 4-bit Parallel Subtractor (Tiny Tapeout GF26g)

Subtracts two 4-bit numbers (A - B) using two's complement and a 4-bit parallel adder.

- [Project documentation](docs/info.md)
- Design: [src/project.v](src/project.v) (top module `tt_um_vedaalexandra_parallel_subtractor`)
- Testbench: [test/test.py](test/test.py) (cocotb, all 256 input combinations)

Inputs: A = in3..in0, B = in7..in4. Output: |A - B| in hex on the 7-segment display (decimal point = minus), raw result on uio[4:0].

Run the test locally: `cd test && make`
