// =============================================================================
// Module      : mini_cpu
// Description : Single-Cycle 8-bit Mini CPU combining Program Counter,
//               16-bit Instruction Memory, Control Decoder, Register File,
//               and Parameterized ALU.
// =============================================================================

module mini_cpu #(
    parameter integer WIDTH      = 8,
    parameter integer ADDR_WIDTH = 3,
    parameter integer PC_WIDTH   = 6
) (
    input  wire                clk,
    input  wire                rst,
    output wire [PC_WIDTH-1:0] pc,
    output wire [15:0]         instr,
    output wire [WIDTH-1:0]    alu_result,
    output wire                zero,
    output reg                 halted
);

    // Instruction opcodes
    localparam [3:0] OPC_LDI  = 4'b1000,
                     OPC_ADDI = 4'b1001,
                     OPC_BEQ  = 4'b1010,
                     OPC_JMP  = 4'b1011,
                     OPC_HALT = 4'b1111;

    localparam [3:0] ALU_ADD  = 4'b0000,
                     ALU_SUB  = 4'b0001;

    // Control signals
    reg                  reg_we;
    reg [ADDR_WIDTH-1:0] dp_rs1;
    reg [ADDR_WIDTH-1:0] dp_rs2;
    reg [ADDR_WIDTH-1:0] dp_rd;
    reg [3:0]            alu_op;
    reg                  alu_src_imm;
    reg [WIDTH-1:0]      imm;
    reg                  wb_sel_imm;
    wire                 pc_load;

    wire [PC_WIDTH-1:0]  pc_target = instr[PC_WIDTH-1:0];
    wire                 carry;
    wire                 overflow;
    wire                 negative;
    wire [WIDTH-1:0]     rs1_data;
    wire [WIDTH-1:0]     rs2_data;

    // Instruction decode
    wire [3:0] opcode = instr[15:12];

    always @(*) begin
        // Safe defaults
        reg_we      = 1'b0;
        dp_rs1      = instr[8:6];
        dp_rs2      = instr[5:3];
        dp_rd       = instr[11:9];
        alu_op      = ALU_ADD;
        alu_src_imm = 1'b0;
        imm         = {WIDTH{1'b0}};
        wb_sel_imm  = 1'b0;
        halted      = 1'b0;

        if (opcode[3] == 1'b0) begin
            // R-type ALU instructions (ADD, SUB, AND, OR, XOR, SLL, SRL, SLT)
            reg_we      = 1'b1;
            alu_op      = opcode;
            alu_src_imm = 1'b0;
            wb_sel_imm  = 1'b0;
        end else begin
            case (opcode)
                OPC_LDI: begin
                    reg_we     = 1'b1;
                    imm        = instr[7:0];
                    wb_sel_imm = 1'b1;
                end

                OPC_ADDI: begin
                    reg_we      = 1'b1;
                    alu_op      = ALU_ADD;
                    alu_src_imm = 1'b1;
                    imm         = {{(WIDTH-6){1'b0}}, instr[5:0]};
                    wb_sel_imm  = 1'b0;
                end

                OPC_BEQ: begin
                    dp_rs1      = instr[11:9];
                    dp_rs2      = instr[8:6];
                    alu_op      = ALU_SUB;
                    alu_src_imm = 1'b0;
                end

                OPC_JMP: begin
                    // Handled by pc_load assign below
                end

                OPC_HALT: begin
                    halted = 1'b1;
                end

                default: begin
                    halted = 1'b1;
                end
            endcase
        end
    end

    assign pc_load = (opcode == OPC_JMP) || ((opcode == OPC_BEQ) && zero);

    program_counter #(
        .PC_WIDTH (PC_WIDTH)
    ) u_pc (
        .clk       (clk),
        .rst       (rst),
        .halted    (halted),
        .pc_load   (pc_load),
        .pc_target (pc_target),
        .pc        (pc)
    );

    instruction_memory #(
        .PC_WIDTH (PC_WIDTH)
    ) u_imem (
        .addr  (pc),
        .instr (instr)
    );

    mini_cpu_datapath #(
        .WIDTH      (WIDTH),
        .ADDR_WIDTH (ADDR_WIDTH),
        .R0_ZERO    (1)
    ) u_datapath (
        .clk         (clk),
        .rst         (rst),
        .reg_we      (reg_we),
        .rs1         (dp_rs1),
        .rs2         (dp_rs2),
        .rd          (dp_rd),
        .alu_op      (alu_op),
        .alu_src_imm (alu_src_imm),
        .imm         (imm),
        .wb_sel_imm  (wb_sel_imm),
        .alu_result  (alu_result),
        .zero        (zero),
        .carry       (carry),
        .overflow    (overflow),
        .negative    (negative),
        .rs1_data    (rs1_data),
        .rs2_data    (rs2_data)
    );

endmodule
