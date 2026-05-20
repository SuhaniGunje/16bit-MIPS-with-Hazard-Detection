/* verilator lint_off UNUSEDSIGNAL */
`include "nanomips_defs.vh"
module stage_if (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        stall,
    input  wire        flush,
    input  wire [1:0]  pc_sel,
    input  wire [15:0] branch_target,
    input  wire [15:0] jump_target,
    input  wire [15:0] jr_target,
    output wire [10:0] imem_addr,
    output wire        imem_en,
    input  wire [15:0] imem_data,
    output wire [15:0] if_instr,
    output wire [15:0] if_pc_plus_2
);
    wire [15:0] pc, pc_plus_2;
    pc_reg u_pc_reg (
        .clk(clk), .rst_n(rst_n), .stall(stall),
        .pc_sel(pc_sel),
        .branch_target(branch_target), .jump_target(jump_target), .jr_target(jr_target),
        .pc(pc), .pc_plus_2(pc_plus_2)
    );
    assign imem_addr = pc[10:0];
    assign imem_en   = 1'b1;
    reg [15:0] pc_plus_2_delayed;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) pc_plus_2_delayed <= 16'h0002;
        else        pc_plus_2_delayed <= pc_plus_2;
    end
    assign if_instr     = imem_data;
    assign if_pc_plus_2 = pc_plus_2_delayed;
endmodule
/* verilator lint_on UNUSEDSIGNAL */
