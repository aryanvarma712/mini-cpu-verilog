`timescale 1ns/1ps

// =============================================================================
// Testbench   : tb_mini_cpu_datapath
// Description : Executes a mini instruction sequence on mini_cpu_datapath
//               (R0 hardwired zero, LDI, ADD, SUB, ADDI, SLL, and Zero flag).
// =============================================================================

module tb_mini_cpu_datapath;

    localparam integer WIDTH      = 8;
    localparam integer ADDR_WIDTH = 3;

    localparam [3:0] OP_ADD = 4'b0000,
                     OP_SUB = 4'b0001,
                     OP_SLL = 4'b0101;

    reg                  clk;
    reg                  rst;
    reg                  reg_we;
    reg [ADDR_WIDTH-1:0] rs1;
    reg [ADDR_WIDTH-1:0] rs2;
    reg [ADDR_WIDTH-1:0] rd;
    reg [3:0]            alu_op;
    reg                  alu_src_imm;
    reg [WIDTH-1:0]      imm;
    reg                  wb_sel_imm;

    wire [WIDTH-1:0]     alu_result;
    wire                 zero;
    wire                 carry;
    wire                 overflow;
    wire                 negative;
    wire [WIDTH-1:0]     rs1_data;
    wire [WIDTH-1:0]     rs2_data;

    integer error_count;

    mini_cpu_datapath #(
        .WIDTH      (WIDTH),
        .ADDR_WIDTH (ADDR_WIDTH),
        .R0_ZERO    (1)
    ) dut (
        .clk         (clk),
        .rst         (rst),
        .reg_we      (reg_we),
        .rs1         (rs1),
        .rs2         (rs2),
        .rd          (rd),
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

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task check_reg;
        input [ADDR_WIDTH-1:0] r;
        input [WIDTH-1:0]      exp_val;
        input [8*32-1:0]       label;
        begin
            reg_we = 1'b0;
            rs1    = r;
            #1;
            if (rs1_data !== exp_val) begin
                $display("[FAIL] (%0s): R%0d = %0d, expected %0d", label, r, rs1_data, exp_val);
                error_count = error_count + 1;
            end else begin
                $display("[PASS] (%0s): R%0d = %0d", label, r, rs1_data);
            end
        end
    endtask

    initial begin
        $dumpfile("sim/mini_cpu_datapath.vcd");
        $dumpvars(0, tb_mini_cpu_datapath);

        error_count = 0;
        rst         = 1'b1;
        reg_we      = 1'b0;
        rs1         = 3'd0;
        rs2         = 3'd0;
        rd          = 3'd0;
        alu_op      = OP_ADD;
        alu_src_imm = 1'b0;
        imm         = 8'd0;
        wb_sel_imm  = 1'b0;

        repeat (2) @(posedge clk);
        @(negedge clk);
        rst = 1'b0;

        // 1. Try writing to R0 (must remain 0)
        reg_we = 1'b1; rd = 3'd0; imm = 8'd99; wb_sel_imm = 1'b1;
        @(posedge clk); #1;
        check_reg(3'd0, 8'd0, "R0 hardwired to 0");

        // 2. LDI R1, 15
        @(negedge clk);
        reg_we = 1'b1; rd = 3'd1; imm = 8'd15; wb_sel_imm = 1'b1;
        @(posedge clk); #1;
        check_reg(3'd1, 8'd15, "LDI R1, 15");

        // 3. LDI R2, 10
        @(negedge clk);
        reg_we = 1'b1; rd = 3'd2; imm = 8'd10; wb_sel_imm = 1'b1;
        @(posedge clk); #1;
        check_reg(3'd2, 8'd10, "LDI R2, 10");

        // 4. ADD R3, R1, R2 -> 25
        @(negedge clk);
        reg_we = 1'b1; rd = 3'd3; rs1 = 3'd1; rs2 = 3'd2;
        alu_op = OP_ADD; alu_src_imm = 1'b0; wb_sel_imm = 1'b0;
        @(posedge clk); #1;
        check_reg(3'd3, 8'd25, "ADD R3, R1, R2");

        // 5. SUB R4, R3, R2 -> 15
        @(negedge clk);
        reg_we = 1'b1; rd = 3'd4; rs1 = 3'd3; rs2 = 3'd2;
        alu_op = OP_SUB; alu_src_imm = 1'b0; wb_sel_imm = 1'b0;
        @(posedge clk); #1;
        check_reg(3'd4, 8'd15, "SUB R4, R3, R2");

        // 6. ADDI R5, R4, 5 -> 20
        @(negedge clk);
        reg_we = 1'b1; rd = 3'd5; rs1 = 3'd4; imm = 8'd5;
        alu_op = OP_ADD; alu_src_imm = 1'b1; wb_sel_imm = 1'b0;
        @(posedge clk); #1;
        check_reg(3'd5, 8'd20, "ADDI R5, R4, 5");

        // 7. SUB R6, R1, R4 -> 0 (also check zero flag before clock edge)
        @(negedge clk);
        reg_we = 1'b1; rd = 3'd6; rs1 = 3'd1; rs2 = 3'd4;
        alu_op = OP_SUB; alu_src_imm = 1'b0; wb_sel_imm = 1'b0;
        #1;
        if (zero !== 1'b1) begin
            $display("[FAIL] (SUB zero flag): zero=%b, expected 1", zero);
            error_count = error_count + 1;
        end else begin
            $display("[PASS] (SUB zero flag): zero=1");
        end
        @(posedge clk); #1;
        check_reg(3'd6, 8'd0, "SUB R6, R1, R4");

        // 8. SLL R7, R5, 1 -> 40
        @(negedge clk);
        reg_we = 1'b1; rd = 3'd7; rs1 = 3'd5; imm = 8'd1;
        alu_op = OP_SLL; alu_src_imm = 1'b1; wb_sel_imm = 1'b0;
        @(posedge clk); #1;
        check_reg(3'd7, 8'd40, "SLL R7, R5, 1");

        #10;
        $display("==================================================");
        if (error_count == 0) begin
            $display("ALL 9 DATAPATH TESTS PASSED (0 errors)");
        end else begin
            $display("DATAPATH TESTS FAILED (%0d errors)", error_count);
        end
        $display("==================================================");
        $finish;
    end

endmodule
