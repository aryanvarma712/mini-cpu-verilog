// =============================================================================
// Module      : mini_cpu_datapath
// Description : Mini CPU Datapath combining a 2R1W Register File and the
//               parameterized ALU, with immediate muxing and write-back select.
// =============================================================================

module mini_cpu_datapath #(
    parameter integer WIDTH      = 8,
    parameter integer ADDR_WIDTH = 3,
    parameter         R0_ZERO    = 1
) (
    input  wire                  clk,
    input  wire                  rst,
    input  wire                  reg_we,
    input  wire [ADDR_WIDTH-1:0] rs1,
    input  wire [ADDR_WIDTH-1:0] rs2,
    input  wire [ADDR_WIDTH-1:0] rd,
    input  wire [3:0]            alu_op,
    input  wire                  alu_src_imm, // 1: ALU b = imm, 0: ALU b = rs2_data
    input  wire [WIDTH-1:0]      imm,
    input  wire                  wb_sel_imm,  // 1: rd <= imm (LDI), 0: rd <= alu_result
    output wire [WIDTH-1:0]      alu_result,
    output wire                  zero,
    output wire                  carry,
    output wire                  overflow,
    output wire                  negative,
    output wire [WIDTH-1:0]      rs1_data,
    output wire [WIDTH-1:0]      rs2_data
);

    wire [WIDTH-1:0] alu_b_in;
    wire [WIDTH-1:0] reg_wdata;

    // Select between Register rs2 or Immediate for ALU operand B
    assign alu_b_in = alu_src_imm ? imm : rs2_data;

    // Select between Immediate (LDI) or ALU result for Register write-back
    assign reg_wdata = wb_sel_imm ? imm : alu_result;

    register_file #(
        .DATA_WIDTH (WIDTH),
        .ADDR_WIDTH (ADDR_WIDTH),
        .R0_ZERO    (R0_ZERO)
    ) u_regfile (
        .clk    (clk),
        .rst    (rst),
        .we     (reg_we),
        .waddr  (rd),
        .wdata  (reg_wdata),
        .raddr1 (rs1),
        .raddr2 (rs2),
        .rdata1 (rs1_data),
        .rdata2 (rs2_data)
    );

    alu #(
        .WIDTH (WIDTH)
    ) u_alu (
        .a        (rs1_data),
        .b        (alu_b_in),
        .op       (alu_op),
        .result   (alu_result),
        .zero     (zero),
        .carry    (carry),
        .overflow (overflow),
        .negative (negative)
    );

endmodule
