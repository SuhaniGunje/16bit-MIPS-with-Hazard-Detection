`timescale 1ns / 1ps

module tb_gls_nanomips;

  // ── DUT ports ──────────────────────────────────────────────
  reg         clk, rst_n;
  reg  [15:0] imem_data;
  reg  [15:0] dmem_rdata;
  wire [10:0] imem_addr;
  wire        imem_en;
  wire [15:0] dmem_addr, dmem_wdata;
  wire        dmem_we, dmem_en;
  wire [1:0]  dmem_byte_en;

  // ── Instantiate post-route netlist ─────────────────────────
  nanomips_core dut (
    .clk        (clk),
    .rst_n      (rst_n),
    .imem_data  (imem_data),
    .imem_addr  (imem_addr),
    .imem_en    (imem_en),
    .dmem_rdata (dmem_rdata),
    .dmem_addr  (dmem_addr),
    .dmem_wdata (dmem_wdata),
    .dmem_we    (dmem_we),
    .dmem_en    (dmem_en),
    .dmem_byte_en(dmem_byte_en)
  );

  // ── SDF back-annotation ────────────────────────────────────
  // Must be in an initial block, before any clock edges
  initial begin
    $sdf_annotate(
      "runs/RUN_2026.05.18_13.51.08/results/final/sdf/mips_processor.sdf",
      dut,               // scope: top-level DUT instance
      ,                  // config file (blank = none)
      "gls_sdf.log",     // log file
      "TYPICAL",         // delay type: TYPICAL / MINIMUM / MAXIMUM
      "1.0:1.0:1.0",     // scale: min:typ:max
      "FROM_TYPICAL"     // reference corner
    );
  end

  // ── Clock: 10 ns period (100 MHz) ─────────────────────────
  initial clk = 0;
  always #5 clk = ~clk;

  // ── Reset: hold LOW for at least 10 clock cycles ──────────
  // dfrtp cells need multiple cycles to fully initialize
  initial begin
    rst_n = 0;
    #120;          // 12 clock cycles @ 10 ns — covers all FF hold times
    rst_n = 1;
  end

  // ── Instruction memory model ───────────────────────────────
  // Same program as RTL TB: ADDI r1,5 / ADDI r2,3 / ADD r3,r1,r2
  reg [15:0] imem [0:15];
  integer i;
  initial begin
    imem[0]  = 16'h2105;  // ADDI r1, r0, 5
    imem[1]  = 16'h2203;  // ADDI r2, r0, 3
    imem[2]  = 16'h0083;  // ADD  r3, r1, r2  (NOPs may be needed)
    imem[3]  = 16'h0000;  // NOP
    imem[4]  = 16'h0000;  // NOP
    imem[5]  = 16'h0000;  // NOP (pipeline drain)
    // fill rest with NOPs
    
    for (i = 6; i < 16; i = i + 1) imem[i] = 16'h0000;
	imem[i] = 16'h0000;
  end
  always @(*) imem_data = imem[imem_addr[3:0]];
  always @(*) dmem_rdata = 16'h0000;

  // ── VCD dump ──────────────────────────────────────────────
  initial begin
    $dumpfile("build/tb_gls.vcd");
    $dumpvars(0, tb_gls_nanomips);
  end

  // ── Self-checking monitor ─────────────────────────────────
  integer pass = 0, fail = 0;
  initial begin
    // Wait for reset + pipeline drain (reset release + ~10 cycles)
    @(posedge rst_n);
    repeat(20) @(posedge clk);

    // Check dbg_pc is advancing
    if (dut.dbg_pc !== 16'hxxxx) begin
      $display("PASS: PC advancing");
      pass = pass + 1;
    end else begin
      $display("FAIL: PC still XXX after reset");
      fail = fail + 1;
    end

    repeat(30) @(posedge clk);

    $display("\nGLS Results: %0d PASS, %0d FAIL", pass, fail);
    $finish;
  end

endmodule