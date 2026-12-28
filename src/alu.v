// =============================================================================
// Module      : alu
// Description : Parameterized N-bit Arithmetic Logic Unit (default 8-bit) with
//               Zero, Carry, Overflow, and Negative status flags.
//
// Opcodes (op[3:0]):
//   4'b0000 : ADD  (a + b)
//   4'b0001 : SUB  (a - b)
//   4'b0010 : AND  (a & b)
//   4'b0011 : OR   (a | b)
//   4'b0100 : XOR  (a ^ b)
//   4'b0101 : SLL  (Logical Left Shift:  a << b[SHIFT_W-1:0])
//   4'b0110 : SRL  (Logical Right Shift: a >> b[SHIFT_W-1:0])
//   4'b0111 : SLT  (Signed Set Less Than: ($signed(a) < $signed(b)) ? 1 : 0)
// =============================================================================

module alu #(
    parameter integer WIDTH = 8
) (
    input  wire [WIDTH-1:0] a,
    input  wire [WIDTH-1:0] b,
    input  wire [3:0]       op,
    output reg  [WIDTH-1:0] result,
    output wire             zero,
    output reg              carry,
    output reg              overflow,
    output wire             negative
);

    localparam integer SHIFT_W = (WIDTH > 1) ? $clog2(WIDTH) : 1;

    // Opcode definitions
    localparam [3:0] OP_ADD = 4'b0000,
                     OP_SUB = 4'b0001,
                     OP_AND = 4'b0010,
                     OP_OR  = 4'b0011,
                     OP_XOR = 4'b0100,
                     OP_SLL = 4'b0101,
                     OP_SRL = 4'b0110,
                     OP_SLT = 4'b0111;

    // Extended arithmetic wires to capture carry-out
    wire [WIDTH:0] add_ext = {1'b0, a} + {1'b0, b};
    wire [WIDTH:0] sub_ext = {1'b0, a} + {1'b0, ~b} + {{WIDTH{1'b0}}, 1'b1};

    always @(*) begin
        result   = {WIDTH{1'b0}};
        carry    = 1'b0;
        overflow = 1'b0;

        case (op)
            OP_ADD: begin
                result   = add_ext[WIDTH-1:0];
                carry    = add_ext[WIDTH];
                overflow = (a[WIDTH-1] == b[WIDTH-1]) && (result[WIDTH-1] != a[WIDTH-1]);
            end

            OP_SUB: begin
                result   = sub_ext[WIDTH-1:0];
                carry    = sub_ext[WIDTH]; // 1 = no borrow (a >= b unsigned)
                overflow = (a[WIDTH-1] != b[WIDTH-1]) && (result[WIDTH-1] != a[WIDTH-1]);
            end

            OP_AND: result = a & b;
            OP_OR:  result = a | b;
            OP_XOR: result = a ^ b;
            OP_SLL: result = a << b[SHIFT_W-1:0];
            OP_SRL: result = a >> b[SHIFT_W-1:0];
            OP_SLT: result = ($signed(a) < $signed(b)) ? {{(WIDTH-1){1'b0}}, 1'b1} : {WIDTH{1'b0}};

            default: begin
                result   = {WIDTH{1'b0}};
                carry    = 1'b0;
                overflow = 1'b0;
            end
        endcase
    end

    assign zero     = (result == {WIDTH{1'b0}});
    assign negative = result[WIDTH-1];

endmodule
