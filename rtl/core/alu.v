`include "nanomips_defs.vh"
module alu (
    input  wire [3:0]  alu_op,
    input  wire [15:0] a,
    input  wire [15:0] b,
    output reg  [15:0] result,
    output wire        zero
);
    assign zero = (result == 16'd0);
    always @(*) begin
        case (alu_op)
            `ALU_ADD:    result = a + b;
            `ALU_SUB:    result = a - b;
            `ALU_AND:    result = a & b;
            `ALU_OR:     result = a | b;
            `ALU_XOR:    result = a ^ b;
            `ALU_SLT:    result = ($signed(a) < $signed(b)) ? 16'd1 : 16'd0;
            `ALU_SLTU:   result = (a < b) ? 16'd1 : 16'd0;
            `ALU_LUI:    result = b;
            `ALU_PASS_A: result = a;
            `ALU_PASS_B: result = b;
            default:     result = 16'd0;
        endcase
    end
endmodule
