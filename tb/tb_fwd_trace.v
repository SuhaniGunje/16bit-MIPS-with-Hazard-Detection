`timescale 1ns/1ps
`include "nanomips_defs.vh"
module tb_fwd_trace;
    reg clk=0, rst_n=0;
    wire [10:0] imem_addr;
    wire [15:0] imem_data,dmem_rdata,dmem_addr,dmem_wdata;
    wire imem_en,dmem_en,dmem_we;
    wire [1:0] dmem_byte_en;
    wire [15:0] dbg_pc,dbg_instr;
    wire dbg_branch_taken,dbg_jump,dbg_mem_write,
         dbg_mem_read,dbg_reg_write,dbg_stall;

    wire [1:0] fwd_a = dut.u_hazard.fwd_a_sel;
    wire [1:0] fwd_b = dut.u_hazard.fwd_b_sel;
    wire [15:0] ex_rs  = dut.u_stage_ex.rs_val;
    wire [15:0] ex_rt  = dut.u_stage_ex.rt_val;
    wire [15:0] alu_out= dut.u_stage_ex.alu_result;
    wire [15:0] id_i   = dut.u_if_id_reg.id_instr;
    wire [2:0]  ex_rs_a= dut.u_id_ex_reg.ex_rs_addr;
    wire [2:0]  ex_rt_a= dut.u_id_ex_reg.ex_rt_addr;
    wire [2:0]  ex_rd_a= dut.u_id_ex_reg.ex_rd_addr;
    wire [2:0]  mem_rd = dut.u_ex_mem_reg.mem_rd_addr;
    wire [2:0]  wb_rd  = dut.u_mem_wb_reg.wb_rd_addr;

    imem u_imem(.clk(clk),.en(imem_en),.addr(imem_addr),.data(imem_data));
    dmem u_dmem(.clk(clk),.en(dmem_en),.we(dmem_we),.byte_en(dmem_byte_en),
                .addr(dmem_addr),.wdata(dmem_wdata),.rdata(dmem_rdata));
    nanomips_core dut(
        .clk(clk),.rst_n(rst_n),
        .imem_addr(imem_addr),.imem_en(imem_en),.imem_data(imem_data),
        .dmem_addr(dmem_addr),.dmem_wdata(dmem_wdata),.dmem_rdata(dmem_rdata),
        .dmem_we(dmem_we),.dmem_byte_en(dmem_byte_en),.dmem_en(dmem_en),
        .dbg_pc(dbg_pc),.dbg_instr(dbg_instr),.dbg_branch_taken(dbg_branch_taken),
        .dbg_jump(dbg_jump),.dbg_mem_write(dbg_mem_write),
        .dbg_mem_read(dbg_mem_read),.dbg_reg_write(dbg_reg_write),
        .dbg_stall(dbg_stall));

    always #5 clk=~clk;

    integer cycle=0;
    always @(posedge clk) begin
        cycle <= cycle+1;
        if (rst_n && cycle>2 && cycle<22)
            $display("cy%2d pc=%04h id_instr=%04h | ex_rs=r%0d rt=r%0d rd=r%0d | mem_rd=r%0d wb_rd=r%0d | fwd_a=%2b fwd_b=%2b | alu=%04h",
                cycle,dbg_pc,id_i,ex_rs_a,ex_rt_a,ex_rd_a,mem_rd,wb_rd,fwd_a,fwd_b,alu_out);
    end

    initial begin
        repeat(4) @(posedge clk); rst_n=1;
        repeat(30) @(posedge clk);
        $display("r1=%04h r2=%04h r3=%04h r4=%04h r5=%04h r6=%04h",
            dut.u_stage_id.u_regfile.regs[1],
            dut.u_stage_id.u_regfile.regs[2],
            dut.u_stage_id.u_regfile.regs[3],
            dut.u_stage_id.u_regfile.regs[4],
            dut.u_stage_id.u_regfile.regs[5],
            dut.u_stage_id.u_regfile.regs[6]);
        $finish;
    end
endmodule
