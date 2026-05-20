`include "nanomips_defs.vh"
module if_id_reg (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        stall,
    input  wire        flush,
    input  wire [15:0] if_instr,
    input  wire [15:0] if_pc_plus_2,
    output reg  [15:0] id_instr,
    output reg  [15:0] id_pc_plus_2
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            id_instr     <= `NOP_INSTR;
            id_pc_plus_2 <= 16'h0002;
        end else if (flush) begin
            id_instr     <= `NOP_INSTR;
            id_pc_plus_2 <= 16'h0000;
        end else if (!stall) begin
            id_instr     <= if_instr;
            id_pc_plus_2 <= if_pc_plus_2;
        end
    end
endmodule
