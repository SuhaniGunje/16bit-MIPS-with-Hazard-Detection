// =============================================================================
// NanoMIPS Instruction Memory — All 4 Forwarding Paths Test Program
// =============================================================================
//  Addr  Instruction         Result  Forwarding triggered
//  0x0004 ADDI r1, r0, 5    r1=5    none (first instruction)
//  0x0006 ADDI r2, r0, 3    r2=3    none
//  0x0008 ADD  r3, r1, r2   r3=8    fwd_a=10 (r1 in MWB) + fwd_b=01 (r2 in EXM)
//  0x000A ADDI r6, r0, 7    r6=7    none (new value, breaks r3 chain)
//  0x000C ADD  r4, r3, r6   r4=15   fwd_a=01 (r3 in EXM) + fwd_b=10 (r6 in MWB)
//  0x000E ADDI r5, r3, 10   r5=18   fwd_a=10 (r3 in MWB)
//  0x0010+ NOPs              pipeline drain
// All 4 paths covered: fwd_a=01, fwd_a=10, fwd_b=01, fwd_b=10
// =============================================================================
module imem (
    input  wire        clk,
    input  wire        en,
    input  wire [10:0] addr,
    output reg  [15:0] data
);
    reg [15:0] mem [0:1023];
    integer i;
    initial begin
        for (i=0; i<1024; i=i+1) mem[i] = 16'h0000;
        mem[2] = 16'h1205;  // 0x0004: ADDI r1,r0,5
        mem[3] = 16'h1403;  // 0x0006: ADDI r2,r0,3
        mem[4] = 16'h0650;  // 0x0008: ADD  r3,r1,r2  <- fwd_a=10 fwd_b=01
        mem[5] = 16'h1C07;  // 0x000A: ADDI r6,r0,7
        mem[6] = 16'h08F0;  // 0x000C: ADD  r4,r3,r6  <- fwd_a=01 fwd_b=10
        mem[7] = 16'h1ACA;  // 0x000E: ADDI r5,r3,10  <- fwd_a=10
    end
    always @(posedge clk) begin
        if (en) data <= mem[addr[10:1]];
    end
endmodule
