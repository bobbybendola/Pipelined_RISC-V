# Pipelined_RISC-V

Coursework for EECS 112L (UC Irvine): a 32-bit MIPS processor built in Verilog, from a basic ALU through a single-cycle datapath and a five-stage pipeline, finishing with synthesis on a Digilent Basys 3 FPGA. Designs are simulated and synthesized in Xilinx Vivado.

![ALU running on the Basys 3](LAB_5/images/basys3/case_06_add_overflow.jpg)

*The processor's ALU on the Basys 3: signed add overflow (-4 + -1). Switches set the operands, LEDs show the result and flags.*

## Labs

| Lab | Topic | Folder |
| --- | --- | --- |
| 1 | ALU and D flip-flops: finding and fixing bugs, waveform verification | [LAB_1](LAB_1/) |
| 2 | Single-cycle MIPS processor | [LAB_2](LAB_2/) |
| 3 | MIPS assembly programs run on the Lab 2 processor | [LAB_3](LAB_3/) |
| 4 | Pipelined processor with hazard detection and forwarding | [LAB_4](LAB_4/) |
| 5 | FPGA synthesis: counter, pipelined processor, and the ALU on a Basys 3 | [LAB_5](LAB_5/) |

Each folder has its own README. Labs 1, 3, and 5 include the report PDF, and the READMEs reuse figures from those reports.

## Running a simulation

1. Open the lab's `.xpr` file in Vivado (`LAB_2/LAB_2/LAB_2.xpr`, `LAB_4/LAB_4/LAB_4.xpr`, and so on).
2. Set the testbench as the simulation top module (`tb_alu`, `tb_dff_SR`, `tb_dff_PC` for Lab 1; `tb_mips_32` for Labs 2 to 4).
3. Run Behavioral Simulation.

Vivado regenerates its `.cache`, `.sim`, `.hw`, `.runs`, and `.ip_user_files` folders, so they are not tracked.

## Branches

| Branch | Contents |
| --- | --- |
| `main` | Current state of all labs |
| `ALU_Fixes_8Bit` | Lab 1 development, including notes on errors found and design choices |
| `MIPS_Processor_Single_Cycle` | Lab 2 development history |
| `C_on_MIPs_Processor` | Lab 3 development history |
| `Counter_on_Basys3` | First Basys 3 bring-up with a counter |
| `ALU_Basys3` | ALU on the Basys 3 and the Lab 5 projects |
