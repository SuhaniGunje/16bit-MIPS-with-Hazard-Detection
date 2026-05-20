`include "nanomips_defs.vh"
// =============================================================================
// EX/MEM Pipeline Register
// Async reset (negedge rst_n), sync flush on posedge clk
// Separated for Yosys compatibility
// =============================================================================
module ex_mem_reg (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        flush,
    input  wire [2:0]  ex_rd_addr,
    input  wire [15:0] ex_alu_result,
    input  wire [15:0] ex_store_data,
    input  wire        ex_mem_read,
    input  wire        ex_mem_write,
    input  wire        ex_mem_byte,
    input  wire        ex_mem_unsigned,
    input  wire        ex_reg_write,
    input  wire        ex_mem_to_reg,
    output reg  [2:0]  mem_rd_addr,
    output reg  [15:0] mem_alu_result,
    output reg  [15:0] mem_store_data,
    output reg         mem_mem_read,
    output reg         mem_mem_write,
    output reg         mem_mem_byte,
    output reg         mem_mem_unsigned,
    output reg         mem_reg_write,
    output reg         mem_mem_to_reg
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            // Async reset
            mem_rd_addr      <= 3'd0;
            mem_alu_result   <= 16'd0;
            mem_store_data   <= 16'd0;
            mem_mem_read     <= 1'b0;
            mem_mem_write    <= 1'b0;
            mem_mem_byte     <= 1'b0;
            mem_mem_unsigned <= 1'b0;
            mem_reg_write    <= 1'b0;
            mem_mem_to_reg   <= 1'b0;
        end else if (flush) begin
            // Sync flush — insert bubble
            mem_rd_addr      <= 3'd0;
            mem_alu_result   <= 16'd0;
            mem_store_data   <= 16'd0;
            mem_mem_read     <= 1'b0;
            mem_mem_write    <= 1'b0;
            mem_mem_byte     <= 1'b0;
            mem_mem_unsigned <= 1'b0;
            mem_reg_write    <= 1'b0;
            mem_mem_to_reg   <= 1'b0;
        end else begin
            mem_rd_addr      <= ex_rd_addr;
            mem_alu_result   <= ex_alu_result;
            mem_store_data   <= ex_store_data;
            mem_mem_read     <= ex_mem_read;
            mem_mem_write    <= ex_mem_write;
            mem_mem_byte     <= ex_mem_byte;
            mem_mem_unsigned <= ex_mem_unsigned;
            mem_reg_write    <= ex_reg_write;
            mem_mem_to_reg   <= ex_mem_to_reg;
        end
    end
endmodule
