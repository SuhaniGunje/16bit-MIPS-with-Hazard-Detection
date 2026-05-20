`include "nanomips_defs.vh"
module mem_wb_reg (
    input  wire        clk, input wire rst_n,
    input  wire [2:0]  mem_rd_addr,
    input  wire [15:0] mem_alu_result, mem_mem_data,
    input  wire        mem_reg_write, mem_mem_to_reg,
    output reg  [2:0]  wb_rd_addr,
    output reg  [15:0] wb_alu_result, wb_mem_data,
    output reg         wb_reg_write, wb_mem_to_reg
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wb_rd_addr <= 0; wb_alu_result <= 0; wb_mem_data <= 0;
            wb_reg_write <= 0; wb_mem_to_reg <= 0;
        end else begin
            wb_rd_addr    <= mem_rd_addr;
            wb_alu_result <= mem_alu_result;
            wb_mem_data   <= mem_mem_data;
            wb_reg_write  <= mem_reg_write;
            wb_mem_to_reg <= mem_mem_to_reg;
        end
    end
endmodule
