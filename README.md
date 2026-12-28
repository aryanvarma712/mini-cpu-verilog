# Parameterized N-Bit ALU with Status Flags (Verilog)

A parameterized combinational **Arithmetic Logic Unit (ALU)** in Verilog HDL (default `WIDTH = 8`), supporting arithmetic, bitwise logic, logical shifts, signed comparison, and full **Z, C, V, N** status flags.

## Key VLSI Concepts Covered
- **Combinational Datapath Design**: `always @(*)` with safe defaults to prevent unintended latches.
- **Two's Complement Arithmetic**: Extended `(WIDTH+1)`-bit addition/subtraction for Carry-out and MSB-comparison for signed Overflow.
- **Status Flags**: Zero (`Z`), Carry (`C`), Signed Overflow (`V`), and Negative (`N`).
- **Self-Checking Testbench**: Verifies all 8 opcodes and flag corner cases.

## Opcodes (`op[3:0]`)
| Opcode | Mnemonic | Operation | Flags Updated |
|---|---|---|---|
| `4'b0000` | `OP_ADD` | `a + b` | `Z, C, V, N` |
| `4'b0001` | `OP_SUB` | `a - b` (`a + ~b + 1`) | `Z, C, V, N` |
| `4'b0010` | `OP_AND` | `a & b` | `Z, N` |
| `4'b0011` | `OP_OR`  | `a \| b` | `Z, N` |
| `4'b0100` | `OP_XOR` | `a ^ b` | `Z, N` |
| `4'b0101` | `OP_SLL` | `a << b[SHIFT_W-1:0]` | `Z, N` |
| `4'b0110` | `OP_SRL` | `a >> b[SHIFT_W-1:0]` | `Z, N` |
| `4'b0111` | `OP_SLT` | `$signed(a) < $signed(b) ? 1 : 0` | `Z, N` |

## How to Simulate (Icarus Verilog + GTKWave)
From the `alu/` directory:
```powershell
# Standalone ALU simulation
iverilog -g2012 -Wall -o sim/sim.vvp src/alu.v tb/tb_alu.v
vvp sim/sim.vvp
gtkwave sim/alu.vcd

# Mini CPU Datapath (Register File + ALU) simulation
iverilog -g2012 -Wall -o sim/sim_datapath.vvp src/alu.v src/register_file.v src/mini_cpu_datapath.v tb/tb_mini_cpu_datapath.v
vvp sim/sim_datapath.vvp
gtkwave sim/mini_cpu_datapath.vcd

# Full Single-Cycle Mini CPU simulation (runs 1+2+3+4=10 loop program)
iverilog -g2012 -Wall -o sim/sim_cpu.vvp src/alu.v src/register_file.v src/mini_cpu_datapath.v src/program_counter.v src/instruction_memory.v src/mini_cpu.v tb/tb_mini_cpu.v
vvp sim/sim_cpu.vvp
gtkwave sim/mini_cpu.vcd
```

## Full Single-Cycle Mini CPU
- **[program_counter.v](src/program_counter.v)**: 6-bit PC with synchronous reset, branch/jump load (`pc_load`), and `halted` hold.
- **[instruction_memory.v](src/instruction_memory.v)**: 16-bit ROM preloaded with a loop program computing `1 + 2 + 3 + 4 = 10` in `R1`.
- **[mini_cpu.v](src/mini_cpu.v)**: Top-level single-cycle CPU with 16-bit instruction decoder (`ADD`..`SLT`, `LDI`, `ADDI`, `BEQ`, `JMP`, `HALT`).

### 16-Bit Instruction Format
| Opcode `[15:12]` | Mnemonic | Fields | Operation |
|---|---|---|---|
| `0000`–`0111` | `ADD`..`SLT` | `rd[11:9], rs1[8:6], rs2[5:3]` | `R[rd] = R[rs1] op R[rs2]` |
| `1000` | `LDI` | `rd[11:9], imm[7:0]` | `R[rd] = imm` |
| `1001` | `ADDI` | `rd[11:9], rs1[8:6], imm[5:0]` | `R[rd] = R[rs1] + imm` |
| `1010` | `BEQ` | `rs1[11:9], rs2[8:6], target[5:0]` | `if (R[rs1] == R[rs2]) PC = target` |
| `1011` | `JMP` | `target[5:0]` | `PC = target` |
| `1111` | `HALT` | — | Freeze PC (`halted = 1`) |

## Mini CPU Datapath Extension
- **[register_file.v](src/register_file.v)**: Parameterized 2-read, 1-write register file (`R0`–`R7`, with optional `R0_ZERO = 1` hardwired zero like RISC-V/MIPS).
- **[mini_cpu_datapath.v](src/mini_cpu_datapath.v)**: Connects `register_file` to `alu` with immediate operand selection (`alu_src_imm`) and write-back selection (`wb_sel_imm` for `LDI` vs ALU result).
