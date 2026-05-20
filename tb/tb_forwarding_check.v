`timescale 1ns/1ps
`include "nanomips_defs.vh"
module tb_forwarding_check;
    reg clk = 0, rst_n = 0;
    wire [10:0] imem_addr;
    wire [15:0] imem_data, dmem_rdata, dmem_addr, dmem_wdata;
    wire imem_en, dmem_en, dmem_we;
    wire [1:0] dmem_byte_en;
    wire [15:0] dbg_pc, dbg_instr;
    wire dbg_branch_taken, dbg_jump, dbg_mem_write,
         dbg_mem_read, dbg_reg_write, dbg_stall;

    // Hierarchical probes into hazard unit
    wire [1:0] fwd_a = dut.u_hazard.fwd_a_sel;
    wire [1:0] fwd_b = dut.u_hazard.fwd_b_sel;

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

    always #5 clk = ~clk;

    // Latch any non-zero fwd seen after reset
    reg saw_fwd_a_01=0, saw_fwd_a_10=0;
    reg saw_fwd_b_01=0, saw_fwd_b_10=0;
    always @(posedge clk) if (rst_n) begin
        if (fwd_a==2'b01) saw_fwd_a_01<=1;
        if (fwd_a==2'b10) saw_fwd_a_10<=1;
        if (fwd_b==2'b01) saw_fwd_b_01<=1;
        if (fwd_b==2'b10) saw_fwd_b_10<=1;
    end

    integer pass=0, fail=0;
    task chk; input ok; input [255:0] name;
    begin
        if (ok) begin $display("  PASS: %s", name); pass=pass+1; end
        else    begin $display("  FAIL: %s", name); fail=fail+1; end
    end endtask

    // Regfile shorthand
    `define R(n) dut.u_stage_id.u_regfile.regs[n]

    initial begin
        $dumpfile("build/tb_forwarding_check.vcd");
        $dumpvars(0, tb_forwarding_check);
        repeat(4) @(posedge clk); rst_n = 1;
        repeat(30) @(posedge clk); #1;

        $display("=========================================");
        $display("  Hazard & Forwarding Unit Verification");
        $display("=========================================");
        $display("");
        $display("Program executed (back-to-back, no NOPs):");
        $display("  0x0004: ADDI r1, r0, 5");
        $display("  0x0006: ADDI r2, r0, 3");
        $display("  0x0008: ADD  r3, r1, r2   <- RAW hazard: needs r1+r2");
        $display("  0x000A: ADD  r4, r3, r1   <- RAW hazard: needs r3+r1");
        $display("  0x000C: ADDI r5, r3, 10   <- RAW hazard: needs r3");
        $display("");

        $display("--- Register Results (must be correct despite no NOPs) ---");
        chk(`R(1)==16'h0005, "r1 = 5   (ADDI r1,r0,5)");
        chk(`R(2)==16'h0003, "r2 = 3   (ADDI r2,r0,3)");
        chk(`R(3)==16'h0008, "r3 = 8   (ADD r3,r1,r2)  hazard handled by forwarding");
        chk(`R(4)==16'h000F, "r4 = 15  (ADD r4,r3,r6)  hazard handled by forwarding");
        chk(`R(5)==16'h0012, "r5 = 18  (ADDI r5,r3,10) hazard handled by forwarding");

        $display("");
        $display("--- Forwarding Paths (must all fire at least once) ---");
        chk(saw_fwd_a_01, "fwd_a_sel = 01  EX/MEM -> rs  (r3 one cycle back)");
        chk(saw_fwd_a_10, "fwd_a_sel = 10  MEM/WB -> rs  (r1 two cycles back)");
        chk(saw_fwd_b_01, "fwd_b_sel = 01  EX/MEM -> rt  (r2 one cycle back)");
        chk(saw_fwd_b_10, "fwd_b_sel = 10  MEM/WB -> rt  (r1 two cycles back)");

        $display("");
        $display("--- No Spurious Stalls ---");
        chk(!dbg_stall,   "No stall active at end of program");

        $display("");
        $display("=========================================");
        $display("  %0d passed, %0d failed", pass, fail);
        if (fail==0)
            $display("  ALL HAZARD & FORWARDING PATHS VERIFIED");
        else
            $display("  SOME PATHS FAILED");
        $display("=========================================");
        $finish;
    end
endmodule
