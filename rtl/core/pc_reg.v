`include "nanomips_defs.vh"
module pc_reg (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        stall,
    input  wire [1:0]  pc_sel,
    input  wire [15:0] branch_target,
    input  wire [15:0] jump_target,
    input  wire [15:0] jr_target,
    output reg  [15:0] pc,
    output wire [15:0] pc_plus_2
);
    localparam PC_SEL_SEQ    = 2'b00;
    localparam PC_SEL_BRANCH = 2'b01;
    localparam PC_SEL_JUMP   = 2'b10;
    localparam PC_SEL_JR     = 2'b11;
    assign pc_plus_2 = pc + 16'd2;
    reg [15:0] pc_next;
    always @(*) begin
    	pc_next = pc_plus_2;

    	case (pc_sel)
        	PC_SEL_SEQ:    pc_next = pc_plus_2;
        	PC_SEL_BRANCH: pc_next = branch_target;
        	PC_SEL_JUMP:   pc_next = jump_target;
        	PC_SEL_JR:     pc_next = jr_target;
        	default:       pc_next = pc_plus_2;
    	endcase

    	if (^pc_sel === 1'bX)
        	pc_next = pc_plus_2;
    end
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) pc <= 16'h0000;
        else if (!stall) pc <= pc_next;
    end
endmodule
