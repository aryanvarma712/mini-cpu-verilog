`timescale 1ns/1ps

// =============================================================================
// Testbench   : tb_alu
// Description : Self-checking testbench for the 8-bit parameterized ALU.
//               Verifies all 8 opcodes and Z, C, V, N status flags.
// =============================================================================

module tb_alu;

    localparam integer WIDTH = 8;

    localparam [3:0] OP_ADD = 4'b0000,
                     OP_SUB = 4'b0001,
                     OP_AND = 4'b0010,
                     OP_OR  = 4'b0011,
                     OP_XOR = 4'b0100,
                     OP_SLL = 4'b0101,
                     OP_SRL = 4'b0110,
                     OP_SLT = 4'b0111;

    reg  [WIDTH-1:0] a;
    reg  [WIDTH-1:0] b;
    reg  [3:0]       op;
    wire [WIDTH-1:0] result;
    wire             zero;
    wire             carry;
    wire             overflow;
    wire             negative;

    integer error_count;

    alu #(.WIDTH(WIDTH)) dut (
        .a        (a),
        .b        (b),
        .op       (op),
        .result   (result),
        .zero     (zero),
        .carry    (carry),
        .overflow (overflow),
        .negative (negative)
    );

    task check_alu;
        input [WIDTH-1:0] in_a;
        input [WIDTH-1:0] in_b;
        input [3:0]       in_op;
        input [WIDTH-1:0] exp_res;
        input             exp_z;
        input             exp_c;
        input             exp_v;
        input             exp_n;
        input [8*32-1:0]  label;
        begin
            a  = in_a;
            b  = in_b;
            op = in_op;
            #5;
            if (result !== exp_res || zero !== exp_z || carry !== exp_c ||
                overflow !== exp_v || negative !== exp_n) begin
                $display("[FAIL] (%0s): res=%h(exp %h) Z=%b(%b) C=%b(%b) V=%b(%b) N=%b(%b)",
                         label, result, exp_res, zero, exp_z, carry, exp_c,
                         overflow, exp_v, negative, exp_n);
                error_count = error_count + 1;
            end else begin
                $display("[PASS] (%0s): res=0x%02h Z=%b C=%b V=%b N=%b",
                         label, result, zero, carry, overflow, negative);
            end
        end
    endtask

    initial begin
        $dumpfile("sim/alu.vcd");
        $dumpvars(0, tb_alu);

        error_count = 0;

        // ADD tests: (a, b, op, res, Z, C, V, N, label)
        check_alu(8'd15,  8'd10,  OP_ADD, 8'd25,  1'b0, 1'b0, 1'b0, 1'b0, "ADD normal");
        check_alu(8'd200, 8'd100, OP_ADD, 8'd44,  1'b0, 1'b1, 1'b0, 1'b0, "ADD unsigned carry");
        check_alu(8'd127, 8'd1,   OP_ADD, 8'h80,  1'b0, 1'b0, 1'b1, 1'b1, "ADD signed overflow");
        check_alu(8'd0,   8'd0,   OP_ADD, 8'd0,   1'b1, 1'b0, 1'b0, 1'b0, "ADD zero");

        // SUB tests
        check_alu(8'd25,  8'd10,  OP_SUB, 8'd15,  1'b0, 1'b1, 1'b0, 1'b0, "SUB normal");
        check_alu(8'd42,  8'd42,  OP_SUB, 8'd0,   1'b1, 1'b1, 1'b0, 1'b0, "SUB zero");
        check_alu(8'd10,  8'd20,  OP_SUB, 8'hF6,  1'b0, 1'b0, 1'b0, 1'b1, "SUB negative/borrow");
        check_alu(8'h80,  8'd1,   OP_SUB, 8'd127, 1'b0, 1'b1, 1'b1, 1'b0, "SUB signed overflow");

        // Bitwise logic tests
        check_alu(8'b1010_1100, 8'b1111_0000, OP_AND, 8'b1010_0000, 1'b0, 1'b0, 1'b0, 1'b1, "AND");
        check_alu(8'b1010_1100, 8'b0000_1111, OP_OR,  8'b1010_1111, 1'b0, 1'b0, 1'b0, 1'b1, "OR");
        check_alu(8'b1010_1010, 8'b1010_1010, OP_XOR, 8'b0000_0000, 1'b1, 1'b0, 1'b0, 1'b0, "XOR self -> zero");

        // Shift tests
        check_alu(8'b0000_1101, 8'd2, OP_SLL, 8'b0011_0100, 1'b0, 1'b0, 1'b0, 1'b0, "SLL by 2");
        check_alu(8'b1011_0000, 8'd3, OP_SRL, 8'b0001_0110, 1'b0, 1'b0, 1'b0, 1'b0, "SRL by 3");

        // SLT (signed) tests
        check_alu(8'hFB, 8'd3,  OP_SLT, 8'd1, 1'b0, 1'b0, 1'b0, 1'b0, "SLT -5 < 3 -> 1");
        check_alu(8'd3,  8'hFB, OP_SLT, 8'd0, 1'b1, 1'b0, 1'b0, 1'b0, "SLT 3 < -5 -> 0");
        check_alu(8'd5,  8'd5,  OP_SLT, 8'd0, 1'b1, 1'b0, 1'b0, 1'b0, "SLT 5 < 5 -> 0");

        #5;
        $display("==================================================");
        if (error_count == 0) begin
            $display("ALL 16 ALU TESTS PASSED (0 errors)");
        end else begin
            $display("ALU TESTS FAILED (%0d errors)", error_count);
        end
        $display("==================================================");
        $finish;
    end

endmodule
