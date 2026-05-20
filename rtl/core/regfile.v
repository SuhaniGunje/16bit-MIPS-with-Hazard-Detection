`include "nanomips_defs.vh"
module regfile (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [2:0]  rs_addr,
    output wire [15:0] rs_data,
    input  wire [2:0]  rt_addr,
    output wire [15:0] rt_data,
    input  wire [2:0]  rd_addr,
    input  wire [15:0] rd_data,
    input  wire        reg_write
);
    reg [15:0] regs [0:7];
    integer i;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (i = 0; i < 8; i = i + 1) regs[i] <= 16'd0;
        end else if (reg_write && rd_addr != 3'd0) begin
            regs[rd_addr] <= rd_data;
        end
    end
    assign rs_data = (rs_addr == 3'd0) ? 16'd0 :
                     (reg_write && rs_addr == rd_addr) ? rd_data :
                     regs[rs_addr];
    assign rt_data = (rt_addr == 3'd0) ? 16'd0 :
                     (reg_write && rt_addr == rd_addr) ? rd_data :
                     regs[rt_addr];
endmodule
