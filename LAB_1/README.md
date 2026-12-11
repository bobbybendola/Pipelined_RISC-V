# Lab 1: ALU and Flip-Flops

Verification of combinational and sequential logic in Verilog, simulated in Vivado.

- Report: [Steven_Kuzhipala_Lab1.pdf](Steven_Kuzhipala_Lab1.pdf)
- Project: `LAB_1.xpr`
- Sources: `LAB_1.srcs/sources_1/new/` (`alu.v` as provided, `alu_fixed.v` with corrections, `dff_SR.v`, `dff_PC.v`)
- Testbenches: `LAB_1.srcs/sim_1/new/` (`tb_alu.v`, `tb_dff_SR.v`, `tb_dff_PC.v`)

## ALU

The provided `alu.v` had a carry-out that stayed high for most operations, a logical AND (`&&`) where a bitwise AND was needed, and incorrect output on a comparison. `alu_fixed.v` sets the carry-out per operation (the fifth bit of the result for add and multiply, the bit shifted out for shifts and rotates) and fixes the logic errors. The report walks through each operation with the failing waveform and the corrected one.

Addition with carry-out (1 + 15 = 16 sets the carry):

![ALU addition with carry-out](images/alu_addition_carryout.png)

Multiplication sweep:

![ALU multiplication](images/alu_multiplication.png)

Logical shift left (4 shifts to 8):

![ALU shift left](images/alu_shift_left.png)

## D flip-flops

`dff_SR` is a D flip-flop with synchronous set and reset, and `dff_PC` has asynchronous preset and clear. Each was checked against the truth table from the lab manual.

Synchronous set/reset:

![Synchronous D flip-flop](images/dff_sync_set_reset.png)

Set taking effect on the next clock edge:

![Synchronous set close-up](images/dff_sync_set_closeup.png)

Asynchronous preset and clear, where Q changes without waiting for the clock:

![Asynchronous D flip-flop](images/dff_async_preset_clear.png)
