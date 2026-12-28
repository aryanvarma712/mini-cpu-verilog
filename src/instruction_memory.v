// =============================================================================
// Module      : instruction_memory
// Description : Parameterized 16-bit Instruction Memory (ROM).
//               Preloaded with a demo program that sums 1 + 2 + 3 + 4 = 10
//               using a loop (LDI, ADDI, ADD, BEQ, JMP, HALT), and can also
//               be overwritten/loaded in a testbench via mem[] if desired.
// =============================================================================

module instruction_memory #(
    parameter integer PC_WIDTH = 6
) (
    input  wire [PC_WIDTH-1:0] addr,
    output wire [15:0]         instr
);

    localparam integer DEPTH = (1 << PC_WIDTH);

    reg [15:0] mem [0:DEPTH-1];
    integer i;

    initial begin
        // Default all locations to HALT (16'hF000)
        for (i = 0; i < DEPTH; i = i + 1) begin
            mem[i] = 16'hF000;
        end

        // Demo Program: Compute R1 = 1 + 2 + 3 + 4 = 10
        // R1 = sum (0), R2 = counter (1), R3 = limit (5)
        // 0: LDI  R1, 0        (op=1000, rd=001, imm=0x00) -> 16'b1000_001_0_00000000
        mem[0] = 16'b1000_001_0_00000000;
        // 1: LDI  R2, 1        (op=1000, rd=010, imm=0x01) -> 16'b1000_010_0_00000001
        mem[1] = 16'b1000_010_0_00000001;
        // 2: LDI  R3, 5        (op=1000, rd=011, imm=0x05) -> 16'b1000_011_0_00000101
        mem[2] = 16'b1000_011_0_00000101;
        // 3: BEQ  R2, R3, 7    (op=1010, rs1=010, rs2=011, target=7)
        mem[3] = 16'b1010_010_011_000111;
        // 4: ADD  R1, R1, R2   (op=0000, rd=001, rs1=001, rs2=010)
        mem[4] = 16'b0000_001_001_010_000;
        // 5: ADDI R2, R2, 1    (op=1001, rd=010, rs1=010, imm=1)
        mem[5] = 16'b1001_010_010_000001;
        // 6: JMP  3            (op=1011, target=3)
        mem[6] = 16'b1011_000_000_000011;
        // 7: HALT              (op=1111)
        mem[7] = 16'b1111_000_000_000000;
    end

    assign instr = mem[addr];

endmodule
