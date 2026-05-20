`ifndef NANOMIPS_DEFS_VH
`define NANOMIPS_DEFS_VH

// ============================================================
// Instruction opcodes [15:12]
// ============================================================
`define OP_RTYPE  4'b0000
`define OP_ADDI   4'b0001
`define OP_ANDI   4'b0010
`define OP_ORI    4'b0011
`define OP_XORI   4'b0100
`define OP_SLTI   4'b0101
`define OP_SLTIU  4'b0110
`define OP_LUI    4'b0111
`define OP_LW     4'b1000
`define OP_SW     4'b1001
`define OP_LB     4'b1010
`define OP_LBU    4'b1011
`define OP_SB     4'b1100
`define OP_BEQ    4'b1101
`define OP_BNE    4'b1110
`define OP_JUMP   4'b1111

// ============================================================
// R-type function codes [2:0]
// ============================================================
`define FUNC_ADD   3'b000
`define FUNC_SUB   3'b001
`define FUNC_AND   3'b010
`define FUNC_OR    3'b011
`define FUNC_XOR   3'b100
`define FUNC_SLT   3'b101
`define FUNC_SLTU  3'b110
`define FUNC_JR    3'b111

// ============================================================
// ALU operation codes
// ============================================================
`define ALU_ADD    4'b0000
`define ALU_SUB    4'b0001
`define ALU_AND    4'b0010
`define ALU_OR     4'b0011
`define ALU_XOR    4'b0100
`define ALU_SLT    4'b0101
`define ALU_SLTU   4'b0110
`define ALU_LUI    4'b0111
`define ALU_PASS_A 4'b1000
`define ALU_PASS_B 4'b1001

// ============================================================
// Register aliases
// ============================================================
`define REG_ZERO  3'd0
`define REG_RA    3'd7   // Return address (JAL)

// ============================================================
// PC select
// ============================================================
`define PC_SEL_SEQ    2'b00
`define PC_SEL_BRANCH 2'b01
`define PC_SEL_JUMP   2'b10
`define PC_SEL_JR     2'b11

// ============================================================
// NOP instruction
// ============================================================
`define NOP_INSTR  16'h0000   // R-type ADD r0,r0,r0

// ============================================================
// Memory map
// ============================================================
`define DMEM_BASE  16'h1000
`define DMEM_END   16'h8FFF
`define UART_BASE  16'hF000
`define GPIO_BASE  16'hF010

`endif
