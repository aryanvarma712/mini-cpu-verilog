`timescale 1ns/1ps

// =============================================================================
// Testbench   : tb_mini_cpu
// Description : Runs the preloaded loop program (sum 1..4 = 10) on mini_cpu
//               and verifies PC, HALT, and final register values.
// =============================================================================

module tb_mini_cpu;

    localparam integer WIDTH      = 8;
    localparam integer ADDR_WIDTH = 3;
    localparam integer PC_WIDTH   = 6;

    reg                 clk;
    reg                 rst;
    wire [PC_WIDTH-1:0] pc;
    wire [15:0]         instr;
    wire [WIDTH-1:0]    alu_result;
    wire                zero;
    wire                halted;

    integer cycle_count;
    integer error_count;

    mini_cpu #(
        .WIDTH      (WIDTH),
        .ADDR_WIDTH (ADDR_WIDTH),
        .PC_WIDTH   (PC_WIDTH)
    ) dut (
        .clk        (clk),
        .rst        (rst),
        .pc         (pc),
        .instr      (instr),
        .alu_result (alu_result),
        .zero       (zero),
        .halted     (halted)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("sim/mini_cpu.vcd");
        $dumpvars(0, tb_mini_cpu);

        error_count = 0;
        cycle_count = 0;
        rst         = 1'b1;

        repeat (2) @(posedge clk);
        @(negedge clk);
        rst = 1'b0;

        // Run until halted or timeout (max 50 cycles)
        while (!halted && cycle_count < 50) begin
            @(posedge clk);
            cycle_count = cycle_count + 1;
            $display("Cycle %02d | PC=%02d | instr=%h | R1=%0d R2=%0d R3=%0d",
                     cycle_count, pc, instr,
                     dut.u_datapath.u_regfile.regs[1],
                     dut.u_datapath.u_regfile.regs[2],
                     dut.u_datapath.u_regfile.regs[3]);
            #1;
        end

        if (!halted) begin
            $display("[FAIL] CPU did not halt within 50 cycles!");
            error_count = error_count + 1;
        end else begin
            $display("[PASS] CPU halted at PC=%0d in %0d cycles", pc, cycle_count);
        end

        if (pc !== 6'd7) begin
            $display("[FAIL] Expected PC=7 at HALT, got %0d", pc);
            error_count = error_count + 1;
        end else begin
            $display("[PASS] PC=7 at HALT");
        end

        if (dut.u_datapath.u_regfile.regs[1] !== 8'd10) begin
            $display("[FAIL] Expected R1=10 (sum 1..4), got %0d", dut.u_datapath.u_regfile.regs[1]);
            error_count = error_count + 1;
        end else begin
            $display("[PASS] R1=10 (1 + 2 + 3 + 4)");
        end

        if (dut.u_datapath.u_regfile.regs[2] !== 8'd5) begin
            $display("[FAIL] Expected R2=5 (loop limit), got %0d", dut.u_datapath.u_regfile.regs[2]);
            error_count = error_count + 1;
        end else begin
            $display("[PASS] R2=5 (loop counter)");
        end

        $display("==================================================");
        if (error_count == 0) begin
            $display("ALL MINI CPU TESTS PASSED (0 errors)");
        end else begin
            $display("MINI CPU TESTS FAILED (%0d errors)", error_count);
        end
        $display("==================================================");
        $finish;
    end

endmodule
