/* verilator lint_off UNUSEDSIGNAL */
`include "nanomips_defs.vh"
module stage_id (
    input  wire        clk, rst_n,
    input  wire [15:0] id_instr, id_pc_plus_2,
    input  wire [2:0]  wb_rd_addr,
    input  wire [15:0] wb_rd_data,
    input  wire        wb_reg_write,
    output wire [2:0]  id_rs_addr, id_rt_addr, id_rd_addr,
    output wire [15:0] id_rs_val, id_rt_val,
    output wire [15:0] id_imm_ext,
    output wire [15:0] id_jump_target, id_jr_target, id_branch_offset,
    output wire [3:0]  id_alu_op,
    output wire        id_alu_src, id_mem_read, id_mem_write, id_mem_byte,
    output wire        id_mem_unsigned, id_reg_write, id_mem_to_reg,
    output wire        id_branch, id_branch_ne, id_jump, id_jump_reg, id_link
);
    wire [3:0] opcode   = id_instr[15:12];
    wire [2:0] rd_field = id_instr[11:9];
    wire [2:0] rs_field = id_instr[8:6];
    wire [2:0] rt_field = id_instr[5:3];
    wire [2:0] func     = id_instr[2:0];
    wire [5:0] imm6     = id_instr[5:0];
    wire [10:0] target11= id_instr[10:0];
    wire        link_bit= id_instr[11];

    wire is_store  = (opcode == `OP_SW) || (opcode == `OP_SB);
    wire is_branch = (opcode == `OP_BEQ) || (opcode == `OP_BNE);

    assign id_rs_addr = rs_field;
    assign id_rt_addr = (is_store || is_branch) ? rd_field : rt_field;
    assign id_rd_addr = id_link ? `REG_RA : rd_field;

    wire [2:0] rt_read_addr = (is_store || is_branch) ? rd_field : rt_field;

    regfile u_regfile (
        .clk(clk), .rst_n(rst_n),
        .rs_addr(rs_field),  .rs_data(id_rs_val),
        .rt_addr(rt_read_addr), .rt_data(id_rt_val),
        .rd_addr(wb_rd_addr), .rd_data(wb_rd_data), .reg_write(wb_reg_write)
    );

    wire use_zero_ext = (opcode==`OP_ANDI)||(opcode==`OP_ORI)||(opcode==`OP_XORI);
    wire use_lui_ext  = (opcode==`OP_LUI);
    wire [15:0] sign_extended = {{10{imm6[5]}}, imm6};
    wire [15:0] zero_extended = {10'b0, imm6};
    wire [15:0] lui_extended  = {imm6, 10'b0};
    assign id_imm_ext = use_lui_ext ? lui_extended : use_zero_ext ? zero_extended : sign_extended;

    assign id_jump_target  = {id_pc_plus_2[15:12], target11, 1'b0};
    assign id_jr_target    = id_rs_val;
    assign id_branch_offset= {{9{imm6[5]}}, imm6, 1'b0};

    control u_control (
        .opcode(opcode), .func(func), .link_bit(link_bit),
        .alu_op(id_alu_op), .alu_src(id_alu_src),
        .mem_read(id_mem_read), .mem_write(id_mem_write),
        .mem_byte(id_mem_byte), .mem_unsigned(id_mem_unsigned),
        .reg_write(id_reg_write), .mem_to_reg(id_mem_to_reg),
        .branch(id_branch), .branch_ne(id_branch_ne),
        .jump(id_jump), .jump_reg(id_jump_reg), .link(id_link)
    );
endmodule

/* verilator lint_on UNUSEDSIGNAL */
