# Lab 3: MIPS Programs on the Single-Cycle Processor

Four small programs written in MIPS assembly, hand-assembled to machine code, and run on the single-cycle processor from Lab 2. Each is simulated in Vivado with `tb_mips_32` and checked in the waveform.

- Report: [Steven_Kuzhipala_Lab3.pdf](Steven_Kuzhipala_Lab3.pdf)
- Code: [lab3.txt](lab3.txt) holds the assembly and 32-bit machine code for each program.

## Program 1: arithmetic

Computes `f = (g + h) - (i + j)` with `addi`, `add`, and `sub`. The result lands in `$s1`.

![Program 1 result](images/prog1_result.png)

Register file contents used in the calculation:

![Program 1 registers](images/prog1_registers.png)

## Program 2: if / else

Conditional on `i != j`, using `beq`. Branch not taken:

![Program 2 branch not taken](images/prog2_branch_not_taken.png)

With `j` changed so that `i == j`, the branch is taken:

![Program 2 beq taken](images/prog2_beq_taken.png)

## Program 3: array search loop

A `while (save[i] != k) i += 1;` loop. The first instructions build the test array in memory with `addi` and `sw`, then the loop walks it with `lw` and `beq`.

![Program 3 array search](images/prog3_array_search.png)

## Program 4: array element swap

Swaps two array elements using `lw` and `sw`. Instruction sequence:

![Program 4 instructions](images/prog4_swap_instructions.png)

Data memory before and after the swap (11 and 22 exchange places):

![Program 4 memory](images/prog4_swap_memory.png)
