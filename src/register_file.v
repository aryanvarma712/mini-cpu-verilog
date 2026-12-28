// =============================================================================
// Module      : register_file
// Description : Parameterized 2-Read, 1-Write Register File for a Mini CPU.
//               - Combinational (asynchronous) reads on rs1 and rs2
//               - Synchronous write on positive clock edge when we == 1
//               - Optional R0 hardwired to zero (R0_ZERO = 1, RISC-style)
// =============================================================================

module register_file #(
    parameter integer DATA_WIDTH = 8,
    parameter integer ADDR_WIDTH = 3,  // 2^3 = 8 registers (R0..R7)
    parameter         R0_ZERO    = 1   // 1: R0 is always 0; 0: R0 is writable
) (
    input  wire                  clk,
    input  wire                  rst,
    input  wire                  we,
    input  wire [ADDR_WIDTH-1:0] waddr,
    input  wire [DATA_WIDTH-1:0] wdata,
    input  wire [ADDR_WIDTH-1:0] raddr1,
    input  wire [ADDR_WIDTH-1:0] raddr2,
    output wire [DATA_WIDTH-1:0] rdata1,
    output wire [DATA_WIDTH-1:0] rdata2
);

    localparam integer NUM_REGS = (1 << ADDR_WIDTH);

    reg [DATA_WIDTH-1:0] regs [0:NUM_REGS-1];
    integer i;

    // Synchronous reset and write
    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < NUM_REGS; i = i + 1) begin
                regs[i] <= {DATA_WIDTH{1'b0}};
            end
        end else if (we) begin
            if (!(R0_ZERO && (waddr == {ADDR_WIDTH{1'b0}}))) begin
                regs[waddr] <= wdata;
            end
        end
    end

    // Combinational reads
    assign rdata1 = (R0_ZERO && (raddr1 == {ADDR_WIDTH{1'b0}})) ? {DATA_WIDTH{1'b0}} : regs[raddr1];
    assign rdata2 = (R0_ZERO && (raddr2 == {ADDR_WIDTH{1'b0}})) ? {DATA_WIDTH{1'b0}} : regs[raddr2];

endmodule
