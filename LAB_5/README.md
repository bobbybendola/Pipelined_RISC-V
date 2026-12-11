# Lab 5: FPGA Synthesis on the Basys 3

Synthesis of three designs with Vivado, with the ALU from the processor programmed onto a Digilent Basys 3 (Artix-7 XC7A35T) and tested with the on-board switches and LEDs.

- Report: [Steven_Kuzhipala_Lab5.pdf](Steven_Kuzhipala_Lab5.pdf) (cover page omitted)
- `counter/`: 8-bit counter project used to check the board and constraints first
- `alu_basys3/`: Vivado project for the ALU on the board
- `alu_32.v`, `basys_alu.xdc`: ALU source and pin constraints used by `alu_basys3`

## ALU on the Basys 3

`alu_32.v` is the processor's ALU with a parameterized width, set to 3 bits so the operands fit on the switches. Pin assignments are in `basys_alu.xdc`.

| Basys 3 | Signal |
| --- | --- |
| SW0 to SW2 | A |
| SW3 to SW5 | B |
| SW6 to SW9 | ALU select |
| LD0 to LD2 | A (echo) |
| LD3 to LD5 | B (echo) |
| LD6 to LD9 | ALU select (echo) |
| LD10 to LD12 | ALU output |
| LD13 | Carry out |
| LD14 | Zero |
| LD15 | Overflow |

| Select | Operation |
| --- | --- |
| 0000 | AND |
| 0001 | OR |
| 0010 | ADD (signed, with carry and overflow) |
| 0110 | SUB (signed, with overflow) |
| 0111 | SLT (signed) |
| 1100 | NOR |
| 1111 | EQ |

### Hardware test cases

Fifteen cases from the report, each with a photo of the board. Inputs are set on the switches and the result is read from the LEDs.

| Case | A | B | Select | Output | Zero | Carry | Overflow | Photo |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 111 | 001 | 0000 AND | 001 | 0 | 0 | 0 | [photo](images/basys3/case_01_and.jpg) |
| 2 | 100 | 000 | 0000 AND | 000 | 1 | 0 | 0 | [photo](images/basys3/case_02_and_zero.jpg) |
| 3 | 110 | 101 | 0001 OR | 111 | 0 | 0 | 0 | [photo](images/basys3/case_03_or.jpg) |
| 4 | 000 | 000 | 0001 OR | 000 | 1 | 0 | 0 | [photo](images/basys3/case_04_or_zero.jpg) |
| 5 | 001 | 010 | 0010 ADD | 011 | 0 | 0 | 0 | [photo](images/basys3/case_05_add.jpg) |
| 6 | 100 | 111 | 0010 ADD | 011 | 0 | 1 | 1 | [photo](images/basys3/case_06_add_overflow.jpg) |
| 7 | 110 | 110 | 0010 ADD | 100 | 0 | 1 | 0 | [photo](images/basys3/case_07_add_carry.jpg) |
| 8 | 011 | 010 | 0110 SUB | 001 | 0 | 0 | 0 | [photo](images/basys3/case_08_sub.jpg) |
| 9 | 100 | 111 | 0110 SUB | 101 | 0 | 0 | 0 | [photo](images/basys3/case_09_sub_negative.jpg) |
| 10 | 001 | 011 | 0111 SLT | 001 | 0 | 0 | 0 | [photo](images/basys3/case_10_slt.jpg) |
| 11 | 100 | 000 | 0111 SLT | 001 | 0 | 0 | 0 | [photo](images/basys3/case_11_slt_negative.jpg) |
| 12 | 111 | 001 | 1100 NOR | 000 | 1 | 0 | 0 | [photo](images/basys3/case_12_nor_zero.jpg) |
| 13 | 001 | 101 | 1100 NOR | 010 | 0 | 0 | 0 | [photo](images/basys3/case_13_nor.jpg) |
| 14 | 000 | 000 | 1111 EQ | 001 | 0 | 0 | 0 | [photo](images/basys3/case_14_eq_true.jpg) |
| 15 | 100 | 001 | 1111 EQ | 000 | 1 | 0 | 0 | [photo](images/basys3/case_15_eq_false.jpg) |

Signed overflow (case 6, -4 + -1 = -5 does not fit in 3 bits):

![Case 6: ADD overflow](images/basys3/case_06_add_overflow.jpg)

Signed set-less-than (case 11, -4 < 0):

![Case 11: SLT with a negative operand](images/basys3/case_11_slt_negative.jpg)

## Counter synthesis

The 8-bit counter (`behav_counter`) met timing with positive slack. It uses 12 LUTs, 8 flip-flops, and 20 I/O pins, so I/O is the limiting resource on this part. Total on-chip power is 0.084 W, mostly device static power; the I/O buffers dominate the dynamic share.

![Counter timing summary](images/counter_timing.png)

![Counter utilization](images/counter_utilization.png)

![Counter power](images/counter_power.png)

![Counter schematic](images/counter_schematic.png)

## Pipelined processor synthesis

The Lab 4 pipelined processor (`mips_32`) synthesized with timing not met: worst setup slack of about -39.7 ns and a small hold violation. This is a synthesis-only result; the design was not taken through implementation. It uses 2,342 LUTs, 1,291 registers, and 3 DSP blocks, with an estimated 0.167 W on-chip power.

![Pipelined processor timing summary](images/pipeline_timing.png)

![Pipelined processor utilization](images/pipeline_utilization.png)

![Pipelined processor power](images/pipeline_power.png)

![Pipelined processor schematic](images/pipeline_schematic.png)
