# Lab 4: Pipelined MIPS Processor

A five-stage pipelined version of the Lab 2 processor with pipeline registers, a hazard detection unit, and a forwarding unit.

- Project: `LAB_4/LAB_4.xpr` (relative to this folder)
- Sources and testbench: `LAB_4/`, inside this folder (simulation top: `tb_mips_32`)
- `LAB_4/LAB_4.srcs/constrs_1/new/constraints.xdc`: clock constraint used for the synthesis results in the Lab 5 report

| Module | Role |
| --- | --- |
| `mips_32.v` | Top level |
| `IF_pipe_stage.v`, `ID_pipe_stage.v`, `EX_pipe_stage.v` | Fetch, decode, and execute stages |
| `pipe_reg.v`, `pipe_reg_en.v` | Pipeline registers (with and without enable) |
| `Hazard_detection.v` | Load-use stall detection and IF/ID flush on a taken branch or jump |
| `EX_Forwarding_unit.v` | Forwarding into the execute stage |
| `control.v`, `ALU.v`, `ALUControl.v` | Control and ALU |
| `register_file.v`, `data_memory.v`, `instruction_mem.v` | Register file and memories |

Synthesis results for this design (timing, utilization, power) are in [Lab 5](../LAB_5/README.md#pipelined-processor-synthesis).
