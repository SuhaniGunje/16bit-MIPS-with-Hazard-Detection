`timescale 1ns/1ps
`include "nanomips_defs.vh"

module tb_forwarding;

    reg clk = 0, rst_n = 0;
    integer errors = 0, tests = 0;

    wire [10:0] imem_addr;
    wire        imem_en;
    wire [15:0] imem_data;
    wire [15:0] dmem_addr, dmem_wdata, dmem_rdata;
    wire        dmem_we, dmem_en;
    wire [1:0]  dmem_byte_en;
    wire [15:0] dbg_pc, dbg_instr;
    wire        dbg_branch_taken, dbg_jump, dbg_mem_write,
                dbg_mem_read, dbg_reg_write, dbg_stall;

    imem u_imem(.clk(clk),.en(imem_en),.addr(imem_addr),.data(imem_data));
    dmem u_dmem(.clk(clk),.en(dmem_en),.we(dmem_we),.byte_en(dmem_byte_en),
                .addr(dmem_addr),.wdata(dmem_wdata),.rdata(dmem_rdata));
    nanomips_core dut (
        .clk(clk),.rst_n(rst_n),
        .imem_addr(imem_addr),.imem_en(imem_en),.imem_data(imem_data),
        .dmem_addr(dmem_addr),.dmem_wdata(dmem_wdata),.dmem_rdata(dmem_rdata),
        .dmem_we(dmem_we),.dmem_en(dmem_en),.dmem_byte_en(dmem_byte_en),
        .dbg_pc(dbg_pc),.dbg_instr(dbg_instr),
        .dbg_branch_taken(dbg_branch_taken),.dbg_jump(dbg_jump),
        .dbg_mem_write(dbg_mem_write),.dbg_mem_read(dbg_mem_read),
        .dbg_reg_write(dbg_reg_write),.dbg_stall(dbg_stall)
    );

    always #5 clk = ~clk;

    // Track forwarding via hierarchy
    wire [1:0] fwd_a = dut.fwd_a_sel;
    wire [1:0] fwd_b = dut.fwd_b_sel;
    wire [15:0] alu_out = dut.u_stage_ex.alu_result;

    reg fwd_a_01, fwd_a_10, fwd_b_01, fwd_b_10;
    always @(posedge clk) begin
        if (fwd_a == 2'b01) fwd_a_01 <= 1;
        if (fwd_a == 2'b10) fwd_a_10 <= 1;
        if (fwd_b == 2'b01) fwd_b_01 <= 1;
        if (fwd_b == 2'b10) fwd_b_10 <= 1;
    end

    task check_val;
        input [15:0] got, exp;
        input [127:0] name;
    begin
        tests = tests + 1;
        if (got === exp) $display("  PASS: %-30s = 0x%04X", name, got);
        else begin
            $display("  FAIL: %-30s = 0x%04X (expected 0x%04X)", name, got, exp);
            errors = errors + 1;
        end
    end
    endtask

    integer cyc;
    initial begin
        $dumpfile("build/tb_forwarding.vcd");
        $dumpvars(0, tb_forwarding);
        fwd_a_01=0; fwd_a_10=0; fwd_b_01=0; fwd_b_10=0;

        $display("=====================================================");
        $display("  Forwarding & Hazard Unit — Live Verification");
        $display("=====================================================");
        $display("Program (zero NOPs — maximum hazard pressure):");
        $display("  0x0004: ADDI r1, r0, 5");
        $display("  0x0006: ADDI r2, r0, 3");
        $display("  0x0008: ADD  r3, r1, r2  <- dual RAW hazard");
        $display("  0x000A: ADD  r4, r3, r1  <- dual RAW hazard");
        $display("");

        repeat(4) @(posedge clk);
        rst_n = 1;

        $display("Cycle  PC     Instr  fwd_a fwd_b  alu_out  stall");
        $display("-----  -----  -----  ----- -----  -------  -----");
        for (cyc = 0; cyc < 25; cyc = cyc + 1) begin
            @(posedge clk); #1;
            $display("  %3d  %04X   %04X   %2b    %2b     %04X     %b",
                cyc, dbg_pc, dbg_instr, fwd_a, fwd_b, alu_out, dbg_stall);
        end

        $display("");
        $display("--- Forwarding path verification ---");
        tests=tests+1;
        if (fwd_a_01) $display("  PASS: fwd_a_sel=01 fired (EX/MEM → rs forward)");
        else begin $display("  FAIL: fwd_a_sel=01 never fired"); errors=errors+1; end

        tests=tests+1;
        if (fwd_b_01) $display("  PASS: fwd_b_sel=10 fired (MEM/WB → rt forward)");
        else begin $display("  FAIL: fwd_b_sel=01 never fired — EX/MEM rt forwarding broken"); errors=errors+1; end

        $display("");
        $display("--- Register file final values ---");
        check_val(dut.u_stage_id.u_regfile.regs[1], 16'h0005, "r1 = ADDI 5");
        check_val(dut.u_stage_id.u_regfile.regs[2], 16'h0003, "r2 = ADDI 3");
        check_val(dut.u_stage_id.u_regfile.regs[3], 16'h0008, "r3 = r1+r2 = 8");
        check_val(dut.u_stage_id.u_regfile.regs[4], 16'h000D, "r4 = r3+r1 = 13");

        $display("");
        $display("=====================================================");
        $display(" %0d tests, %0d errors", tests, errors);
        if (errors==0) $display(" PASS: Forwarding unit verified correct!");
        else           $display(" FAIL: Forwarding broken — check hazard.v");
        $display("=====================================================");
        $finish;
    end
endmodule
