# Lab 2: Single-Cycle MIPS Processor

A 32-bit single-cycle MIPS processor in Verilog supporting R-type instructions, `addi`, `lw`, `sw`, `beq`, and `j`.

- Project: `LAB_2/LAB_2.xpr`
- Sources: `LAB_2/LAB_2.srcs/sources_1/new/`
- Testbench: `LAB_2/LAB_2.srcs/sim_1/new/tb_mips_32.v` (simulation top: `tb_mips_32`)

| Module | Role |
| --- | --- |
| `mips_32.v` | Top level |
| `datapath.v` | Datapath, PC update, and branch/jump muxing |
| `control.v`, `ALUControl.v` | Main control and ALU control decoding |
| `ALU.v` | ALU operations |
| `register_file.v` | 32-entry register file |
| `instruction_mem.v`, `data_memory.v` | Instruction and data memories |
| `sign_extend.v`, `mux2.v` | Supporting blocks |

Lab 3 runs MIPS programs on this processor by loading them into `instruction_mem.v`.
