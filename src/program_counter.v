// =============================================================================
// Module      : program_counter
// Description : Parameterized Program Counter (PC) for the Mini CPU.
//               - Synchronous reset to 0
//               - Holds value when halted == 1
//               - Loads branch/jump target when pc_load == 1; else increments
// =============================================================================

module program_counter #(
    parameter integer PC_WIDTH = 6  // 2^6 = 64 instruction addresses
) (
    input  wire                clk,
    input  wire                rst,
    input  wire                halted,
    input  wire                pc_load,
    input  wire [PC_WIDTH-1:0] pc_target,
    output reg  [PC_WIDTH-1:0] pc
);

    always @(posedge clk) begin
        if (rst) begin
            pc <= {PC_WIDTH{1'b0}};
        end else if (!halted) begin
            if (pc_load)
                pc <= pc_target;
            else
                pc <= pc + 1'b1;
        end
    end

endmodule
