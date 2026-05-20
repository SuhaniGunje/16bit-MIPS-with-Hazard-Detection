// Auto-combined NanoMIPS RTL for Yosys synthesis
// Generated from individual source files

// === nanomips_defs.vh ===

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



// === pc_reg.v ===
module pc_reg (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        stall,
    input  wire [1:0]  pc_sel,
    input  wire [15:0] branch_target,
    input  wire [15:0] jump_target,
    input  wire [15:0] jr_target,
    output reg  [15:0] pc,
    output wire [15:0] pc_plus_2
);
    localparam PC_SEL_SEQ    = 2'b00;
    localparam PC_SEL_BRANCH = 2'b01;
    localparam PC_SEL_JUMP   = 2'b10;
    localparam PC_SEL_JR     = 2'b11;
    assign pc_plus_2 = pc + 16'd2;
    reg [15:0] pc_next;
    always @(*) begin
        case (pc_sel)
            PC_SEL_SEQ:    pc_next = pc_plus_2;
            PC_SEL_BRANCH: pc_next = branch_target;
            PC_SEL_JUMP:   pc_next = jump_target;
            PC_SEL_JR:     pc_next = jr_target;
            default:       pc_next = pc_plus_2;
        endcase
    end
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) pc <= 16'h0000;
        else if (!stall) pc <= pc_next;
    end
endmodule


// === if_id_reg.v ===
module if_id_reg (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        stall,
    input  wire        flush,
    input  wire [15:0] if_instr,
    input  wire [15:0] if_pc_plus_2,
    output reg  [15:0] id_instr,
    output reg  [15:0] id_pc_plus_2
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            id_instr     <= `NOP_INSTR;
            id_pc_plus_2 <= 16'h0002;
        end else if (flush) begin
            id_instr     <= `NOP_INSTR;
            id_pc_plus_2 <= 16'h0000;
        end else if (!stall) begin
            id_instr     <= if_instr;
            id_pc_plus_2 <= if_pc_plus_2;
        end
    end
endmodule


// === regfile.v ===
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


// === alu.v ===
module alu (
    input  wire [3:0]  alu_op,
    input  wire [15:0] a,
    input  wire [15:0] b,
    output reg  [15:0] result,
    output wire        zero
);
    assign zero = (result == 16'd0);
    always @(*) begin
        case (alu_op)
            `ALU_ADD:    result = a + b;
            `ALU_SUB:    result = a - b;
            `ALU_AND:    result = a & b;
            `ALU_OR:     result = a | b;
            `ALU_XOR:    result = a ^ b;
            `ALU_SLT:    result = ($signed(a) < $signed(b)) ? 16'd1 : 16'd0;
            `ALU_SLTU:   result = (a < b) ? 16'd1 : 16'd0;
            `ALU_LUI:    result = b;
            `ALU_PASS_A: result = a;
            `ALU_PASS_B: result = b;
            default:     result = 16'd0;
        endcase
    end
endmodule


// === control.v ===
// =============================================================================
// Nano MIPS Control Unit
// =============================================================================
// Decodes instruction opcode/func to generate control signals
// - Purely combinational
// - Outputs control signals for ID, EX, MEM, and WB stages
// =============================================================================


module control (
    input  wire [3:0]  opcode,        // Instruction opcode [15:12]
    input  wire [2:0]  func,          // R-type function code [2:0]
    input  wire        link_bit,      // J-type bit [11] - 0=J, 1=JAL

    // EX stage control
    output reg  [3:0]  alu_op,        // ALU operation
    output reg         alu_src,       // 0=rt_val, 1=immediate

    // MEM stage control
    output reg         mem_read,      // Memory read enable
    output reg         mem_write,     // Memory write enable
    output reg         mem_byte,      // Byte access (vs word)
    output reg         mem_unsigned,  // Zero-extend loaded byte (LBU)

    // WB stage control
    output reg         reg_write,     // Register write enable
    output reg         mem_to_reg,    // 0=ALU result, 1=memory data

    // Branch/Jump control
    output reg         branch,        // Branch instruction (BEQ/BNE)
    output reg         branch_ne,     // 0=BEQ, 1=BNE
    output reg         jump,          // Jump instruction (J/JAL)
    output reg         jump_reg,      // Jump register (JR)
    output reg         link           // JAL - save return address to r7
);

    always @(*) begin
        // Default: no operation (safe defaults)
        alu_op       = `ALU_ADD;
        alu_src      = 1'b0;
        mem_read     = 1'b0;
        mem_write    = 1'b0;
        mem_byte     = 1'b0;
        mem_unsigned = 1'b0;
        reg_write    = 1'b0;
        mem_to_reg   = 1'b0;
        branch       = 1'b0;
        branch_ne    = 1'b0;
        jump         = 1'b0;
        jump_reg     = 1'b0;
        link         = 1'b0;

        case (opcode)
            `OP_RTYPE: begin
                // R-type: operation determined by func field
                reg_write = 1'b1;
                case (func)
                    `FUNC_ADD:  alu_op = `ALU_ADD;
                    `FUNC_SUB:  alu_op = `ALU_SUB;
                    `FUNC_AND:  alu_op = `ALU_AND;
                    `FUNC_OR:   alu_op = `ALU_OR;
                    `FUNC_XOR:  alu_op = `ALU_XOR;
                    `FUNC_SLT:  alu_op = `ALU_SLT;
                    `FUNC_SLTU: alu_op = `ALU_SLTU;
                    `FUNC_JR: begin
                        // JR: no register write, just jump
                        alu_op    = `ALU_PASS_A;
                        reg_write = 1'b0;
                        jump_reg  = 1'b1;
                    end
                    default: begin
                        // Unknown func - treat as NOP
                        reg_write = 1'b0;
                    end
                endcase
            end

            `OP_ADDI: begin
                alu_op    = `ALU_ADD;
                alu_src   = 1'b1;  // Use immediate
                reg_write = 1'b1;
            end

            `OP_ANDI: begin
                alu_op    = `ALU_AND;
                alu_src   = 1'b1;
                reg_write = 1'b1;
            end

            `OP_ORI: begin
                alu_op    = `ALU_OR;
                alu_src   = 1'b1;
                reg_write = 1'b1;
            end

            `OP_XORI: begin
                alu_op    = `ALU_XOR;
                alu_src   = 1'b1;
                reg_write = 1'b1;
            end

            `OP_SLTI: begin
                alu_op    = `ALU_SLT;
                alu_src   = 1'b1;
                reg_write = 1'b1;
            end

            `OP_SLTIU: begin
                alu_op    = `ALU_SLTU;
                alu_src   = 1'b1;
                reg_write = 1'b1;
            end

            `OP_LUI: begin
                alu_op    = `ALU_LUI;
                alu_src   = 1'b1;
                reg_write = 1'b1;
            end

            `OP_LW: begin
                alu_op     = `ALU_ADD;  // Address calculation
                alu_src    = 1'b1;
                mem_read   = 1'b1;
                reg_write  = 1'b1;
                mem_to_reg = 1'b1;
            end

            `OP_SW: begin
                alu_op    = `ALU_ADD;  // Address calculation
                alu_src   = 1'b1;
                mem_write = 1'b1;
            end

            `OP_LB: begin
                alu_op     = `ALU_ADD;
                alu_src    = 1'b1;
                mem_read   = 1'b1;
                mem_byte   = 1'b1;
                reg_write  = 1'b1;
                mem_to_reg = 1'b1;
            end

            `OP_LBU: begin
                alu_op       = `ALU_ADD;
                alu_src      = 1'b1;
                mem_read     = 1'b1;
                mem_byte     = 1'b1;
                mem_unsigned = 1'b1;
                reg_write    = 1'b1;
                mem_to_reg   = 1'b1;
            end

            `OP_SB: begin
                alu_op    = `ALU_ADD;
                alu_src   = 1'b1;
                mem_write = 1'b1;
                mem_byte  = 1'b1;
            end

            `OP_BEQ: begin
                alu_op    = `ALU_SUB;  // Compare rs - rt
                branch    = 1'b1;
                branch_ne = 1'b0;
            end

            `OP_BNE: begin
                alu_op    = `ALU_SUB;
                branch    = 1'b1;
                branch_ne = 1'b1;
            end

            `OP_JUMP: begin
                jump = 1'b1;
                if (link_bit) begin
                    // JAL: write return address to r7
                    link      = 1'b1;
                    reg_write = 1'b1;
                end
            end

            default: begin
                // Unknown opcode - all control signals stay at defaults (NOP)
            end
        endcase
    end

endmodule


// === stage_if.v ===
/* verilator lint_off UNUSEDSIGNAL */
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


// === stage_id.v ===
/* verilator lint_off UNUSEDSIGNAL */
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


// === id_ex_reg.v ===
// =============================================================================
// Nano MIPS ID/EX Pipeline Register
// =============================================================================
// Holds decoded instruction and control signals between ID and EX stages
// - Supports flush (insert bubble on branch taken or hazard)
// =============================================================================


module id_ex_reg (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        flush,         // Insert bubble (branch taken, stall)

    // From ID stage: register addresses (for hazard detection)
    input  wire [2:0]  id_rs_addr,
    input  wire [2:0]  id_rt_addr,
    input  wire [2:0]  id_rd_addr,

    // From ID stage: register values
    input  wire [15:0] id_rs_val,
    input  wire [15:0] id_rt_val,

    // From ID stage: immediate and targets
    input  wire [15:0] id_imm_ext,
    input  wire [15:0] id_pc_plus_2,
    input  wire [15:0] id_branch_offset,

    // From ID stage: control signals
    input  wire [3:0]  id_alu_op,
    input  wire        id_alu_src,
    input  wire        id_mem_read,
    input  wire        id_mem_write,
    input  wire        id_mem_byte,
    input  wire        id_mem_unsigned,
    input  wire        id_reg_write,
    input  wire        id_mem_to_reg,
    input  wire        id_branch,
    input  wire        id_branch_ne,
    input  wire        id_link,

    // To EX stage: register addresses
    output reg  [2:0]  ex_rs_addr,
    output reg  [2:0]  ex_rt_addr,
    output reg  [2:0]  ex_rd_addr,

    // To EX stage: register values
    output reg  [15:0] ex_rs_val,
    output reg  [15:0] ex_rt_val,

    // To EX stage: immediate and targets
    output reg  [15:0] ex_imm_ext,
    output reg  [15:0] ex_pc_plus_2,
    output reg  [15:0] ex_branch_offset,

    // To EX stage: control signals
    output reg  [3:0]  ex_alu_op,
    output reg         ex_alu_src,
    output reg         ex_mem_read,
    output reg         ex_mem_write,
    output reg         ex_mem_byte,
    output reg         ex_mem_unsigned,
    output reg         ex_reg_write,
    output reg         ex_mem_to_reg,
    output reg         ex_branch,
    output reg         ex_branch_ne,
    output reg         ex_link
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            // Reset: clear all (insert NOP)
            ex_rs_addr      <= 3'd0;
            ex_rt_addr      <= 3'd0;
            ex_rd_addr      <= 3'd0;
            ex_rs_val       <= 16'd0;
            ex_rt_val       <= 16'd0;
            ex_imm_ext      <= 16'd0;
            ex_pc_plus_2    <= 16'd0;
            ex_branch_offset<= 16'd0;
            ex_alu_op       <= `ALU_ADD;
            ex_alu_src      <= 1'b0;
            ex_mem_read     <= 1'b0;
            ex_mem_write    <= 1'b0;
            ex_mem_byte     <= 1'b0;
            ex_mem_unsigned <= 1'b0;
            ex_reg_write    <= 1'b0;
            ex_mem_to_reg   <= 1'b0;
            ex_branch       <= 1'b0;
            ex_branch_ne    <= 1'b0;
            ex_link         <= 1'b0;
        end else if (flush) begin
            // Flush: insert bubble (clear control signals, keep addresses for debug)
            ex_rs_addr      <= 3'd0;
            ex_rt_addr      <= 3'd0;
            ex_rd_addr      <= 3'd0;
            ex_rs_val       <= 16'd0;
            ex_rt_val       <= 16'd0;
            ex_imm_ext      <= 16'd0;
            ex_pc_plus_2    <= 16'd0;
            ex_branch_offset<= 16'd0;
            ex_alu_op       <= `ALU_ADD;
            ex_alu_src      <= 1'b0;
            ex_mem_read     <= 1'b0;
            ex_mem_write    <= 1'b0;
            ex_mem_byte     <= 1'b0;
            ex_mem_unsigned <= 1'b0;
            ex_reg_write    <= 1'b0;
            ex_mem_to_reg   <= 1'b0;
            ex_branch       <= 1'b0;
            ex_branch_ne    <= 1'b0;
            ex_link         <= 1'b0;
        end else begin
            // Normal operation: pass through
            ex_rs_addr      <= id_rs_addr;
            ex_rt_addr      <= id_rt_addr;
            ex_rd_addr      <= id_rd_addr;
            ex_rs_val       <= id_rs_val;
            ex_rt_val       <= id_rt_val;
            ex_imm_ext      <= id_imm_ext;
            ex_pc_plus_2    <= id_pc_plus_2;
            ex_branch_offset<= id_branch_offset;
            ex_alu_op       <= id_alu_op;
            ex_alu_src      <= id_alu_src;
            ex_mem_read     <= id_mem_read;
            ex_mem_write    <= id_mem_write;
            ex_mem_byte     <= id_mem_byte;
            ex_mem_unsigned <= id_mem_unsigned;
            ex_reg_write    <= id_reg_write;
            ex_mem_to_reg   <= id_mem_to_reg;
            ex_branch       <= id_branch;
            ex_branch_ne    <= id_branch_ne;
            ex_link         <= id_link;
        end
    end

endmodule


// === stage_ex.v ===
// =============================================================================
// Nano MIPS Execute Stage
// =============================================================================
// Performs ALU operations, handles forwarding, and resolves branches
// - Forwarding muxes for data hazards
// - Branch target and condition evaluation
// - Jump target calculation
// =============================================================================


module stage_ex (
    // From ID/EX pipeline register
    input  wire [15:0] rs_val,           // rs register value
    input  wire [15:0] rt_val,           // rt register value
    input  wire [15:0] imm_ext,          // Sign/zero extended immediate
    input  wire [15:0] pc_plus_2,        // PC + 2 (for link address)
    input  wire [15:0] branch_offset,    // Pre-calculated branch offset

    // Control signals from ID/EX
    input  wire [3:0]  alu_op,           // ALU operation
    input  wire        alu_src,          // 0=rt_val, 1=immediate
    input  wire        branch,           // Branch instruction
    input  wire        branch_ne,        // 0=BEQ, 1=BNE
    input  wire        link,             // JAL - use PC+2 as result

    // Forwarding inputs (from later pipeline stages)
    input  wire [15:0] fwd_ex_mem,       // Forwarded from EX/MEM (ALU result)
    input  wire [15:0] fwd_mem_wb,       // Forwarded from MEM/WB (ALU or mem data)

    // Forwarding control (from hazard unit)
    input  wire [1:0]  fwd_a_sel,        // 00=rs_val, 01=ex_mem, 10=mem_wb
    input  wire [1:0]  fwd_b_sel,        // 00=rt_val, 01=ex_mem, 10=mem_wb

    // Outputs
    output wire [15:0] alu_result,       // ALU result (or link address)
    output wire [15:0] store_data,       // Data for store (forwarded rt)
    output wire        branch_taken,     // Branch condition met
    output wire [15:0] branch_target,    // Branch target address
    output wire        zero              // ALU zero flag
);

    // -------------------------------------------------------------------------
    // Forwarding Muxes
    // -------------------------------------------------------------------------
    // Select rs operand
    reg [15:0] rs_fwd;
    always @(*) begin
        case (fwd_a_sel)
            2'b00:   rs_fwd = rs_val;
            2'b01:   rs_fwd = fwd_ex_mem;
            2'b10:   rs_fwd = fwd_mem_wb;
            default: rs_fwd = rs_val;
        endcase
    end

    // Select rt operand
    reg [15:0] rt_fwd;
    always @(*) begin
        case (fwd_b_sel)
            2'b00:   rt_fwd = rt_val;
            2'b01:   rt_fwd = fwd_ex_mem;
            2'b10:   rt_fwd = fwd_mem_wb;
            default: rt_fwd = rt_val;
        endcase
    end

    // -------------------------------------------------------------------------
    // ALU Operand Selection
    // -------------------------------------------------------------------------
    wire [15:0] alu_a = rs_fwd;
    wire [15:0] alu_b = alu_src ? imm_ext : rt_fwd;

    // -------------------------------------------------------------------------
    // ALU Instance
    // -------------------------------------------------------------------------
    wire [15:0] alu_out;

    alu alu_inst (
        .alu_op (alu_op),
        .a      (alu_a),
        .b      (alu_b),
        .result (alu_out),
        .zero   (zero)
    );

    // -------------------------------------------------------------------------
    // Result Selection (ALU result or link address)
    // -------------------------------------------------------------------------
    // For JAL, the result is PC+2 (return address), not ALU output
    assign alu_result = link ? pc_plus_2 : alu_out;

    // -------------------------------------------------------------------------
    // Store Data (forwarded rt value for SW/SB)
    // -------------------------------------------------------------------------
    assign store_data = rt_fwd;

    // -------------------------------------------------------------------------
    // Branch Logic
    // -------------------------------------------------------------------------
    // Compare forwarded rs and rt for equality
    wire rs_eq_rt = (rs_fwd == rt_fwd);

    // Branch taken when:
    // - BEQ (branch && !branch_ne): rs == rt
    // - BNE (branch && branch_ne):  rs != rt
    assign branch_taken = branch && (branch_ne ? !rs_eq_rt : rs_eq_rt);

    // Branch target: PC + 2 + offset (offset already sign-extended and shifted)
    assign branch_target = pc_plus_2 + branch_offset;

endmodule


// === ex_mem_reg.v ===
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


// === stage_mem.v ===
// =============================================================================
// Nano MIPS Memory Stage
// =============================================================================
// Handles data memory interface, byte selection, and sign extension
// - Word/byte load and store operations
// - Address decoding for DMEM, UART, and GPIO regions
// - Sign/zero extension for byte loads
// =============================================================================


module stage_mem (
    // From EX/MEM pipeline register
    input  wire [15:0] alu_result,       // Effective address for loads/stores
    input  wire [15:0] store_data,       // Data to store (SW/SB)
    input  wire        mem_read,         // Memory read enable
    input  wire        mem_write,        // Memory write enable
    input  wire        mem_byte,         // Byte access (vs word)
    input  wire        mem_unsigned,     // Zero-extend byte (LBU)

    // From data memory (1-cycle latency)
    input  wire [15:0] dmem_rdata,       // Read data from DMEM

    // To data memory
    output wire [15:0] dmem_addr,        // Full 16-bit address for peripheral routing
    output wire [15:0] dmem_wdata,       // Write data to DMEM
    output wire        dmem_we,          // DMEM write enable
    output wire [1:0]  dmem_byte_en,     // Byte enables: [1]=high, [0]=low
    output wire        dmem_en,          // DMEM chip enable

    // Address region signals (active high)
    output wire        region_dmem,      // Address in DMEM region
    output wire        region_uart,      // Address in UART region
    output wire        region_gpio,      // Address in GPIO region

    // Outputs to MEM/WB pipeline register
    output wire [15:0] mem_data          // Loaded data (after byte handling)
);

    // -------------------------------------------------------------------------
    // Address Decoder
    // -------------------------------------------------------------------------
    // Memory map:
    //   0x0000-0x07FF  Instruction memory (not accessed here)
    //   0x1000-0x8FFF  Data memory (32KB)
    //   0xF000-0xF00F  UART registers
    //   0xF010-0xF01F  GPIO registers

    // DMEM region: 0x1000 - 0x8FFF
    assign region_dmem = (alu_result >= `DMEM_BASE) && (alu_result <= `DMEM_END);

    // UART region: 0xF000 - 0xF00F
    assign region_uart = (alu_result >= `UART_BASE) && (alu_result < `GPIO_BASE);

    // GPIO region: 0xF010 - 0xF01F
    assign region_gpio = (alu_result >= `GPIO_BASE) && (alu_result <= 16'hF01F);

    // -------------------------------------------------------------------------
    // Memory Address Output
    // -------------------------------------------------------------------------
    // Output full 16-bit address for peripheral routing by top-level
    assign dmem_addr = alu_result;

    // -------------------------------------------------------------------------
    // Byte Selection
    // -------------------------------------------------------------------------
    // Little-endian: address[0] selects byte within word
    //   addr[0] = 0: low byte (bits 7:0)
    //   addr[0] = 1: high byte (bits 15:8)
    wire byte_sel = alu_result[0];  // 0=low byte, 1=high byte

    // -------------------------------------------------------------------------
    // Write Data and Byte Enables
    // -------------------------------------------------------------------------
    // For word write: both bytes enabled, data as-is
    // For byte write: only one byte enabled, data replicated

    // Byte enables for write
    reg [1:0] byte_en_reg;
    always @(*) begin
        if (mem_byte) begin
            // Byte access: enable only the addressed byte
            byte_en_reg = byte_sel ? 2'b10 : 2'b01;
        end else begin
            // Word access: enable both bytes
            byte_en_reg = 2'b11;
        end
    end
    assign dmem_byte_en = byte_en_reg;

    // Write data: for byte stores, replicate low byte to both positions
    // The byte_en will mask off the unwanted byte
    assign dmem_wdata = mem_byte ? {store_data[7:0], store_data[7:0]} : store_data;

    // Write enable: for any memory-mapped write (routing handled by membus)
    assign dmem_we = mem_write && region_dmem;

    // Chip enable: active during any memory access
    assign dmem_en = (mem_read || mem_write) && region_dmem;

    // -------------------------------------------------------------------------
    // Read Data Processing
    // -------------------------------------------------------------------------
    // For word load: use full 16-bit data
    // For byte load: extract addressed byte, sign/zero extend

    // Extract the addressed byte
    wire [7:0] byte_data = byte_sel ? dmem_rdata[15:8] : dmem_rdata[7:0];

    // Sign or zero extend the byte
    wire [15:0] byte_extended = mem_unsigned ?
                                {8'h00, byte_data} :           // Zero-extend (LBU)
                                {{8{byte_data[7]}}, byte_data}; // Sign-extend (LB)

    // Select word or extended byte
    assign mem_data = mem_byte ? byte_extended : dmem_rdata;

endmodule


// === mem_wb_reg.v ===
module mem_wb_reg (
    input  wire        clk, input wire rst_n,
    input  wire [2:0]  mem_rd_addr,
    input  wire [15:0] mem_alu_result, mem_mem_data,
    input  wire        mem_reg_write, mem_mem_to_reg,
    output reg  [2:0]  wb_rd_addr,
    output reg  [15:0] wb_alu_result, wb_mem_data,
    output reg         wb_reg_write, wb_mem_to_reg
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wb_rd_addr <= 0; wb_alu_result <= 0; wb_mem_data <= 0;
            wb_reg_write <= 0; wb_mem_to_reg <= 0;
        end else begin
            wb_rd_addr    <= mem_rd_addr;
            wb_alu_result <= mem_alu_result;
            wb_mem_data   <= mem_mem_data;
            wb_reg_write  <= mem_reg_write;
            wb_mem_to_reg <= mem_mem_to_reg;
        end
    end
endmodule


// === stage_wb.v ===
// =============================================================================
// Nano MIPS Write Back Stage
// =============================================================================
// Selects result for register file writeback
// - ALU result for arithmetic/logic instructions
// - Memory data for load instructions
// =============================================================================


module stage_wb (
    // From MEM/WB pipeline register
    input  wire [15:0] alu_result,    // ALU result
    input  wire [15:0] mem_data,      // Data from memory (loads)
    input  wire        mem_to_reg,    // 0=ALU result, 1=memory data

    // To register file
    output wire [15:0] wb_data        // Data to write back
);

    // Result mux: select ALU result or memory data
    assign wb_data = mem_to_reg ? mem_data : alu_result;

endmodule


// === hazard.v ===
/* verilator lint_off UNUSEDSIGNAL */
// =============================================================================
// Nano MIPS Hazard Detection and Forwarding Unit
// =============================================================================
// Detects data and control hazards, generates forwarding and stall signals
// - EX hazard: forward from EX/MEM stage
// - MEM hazard: forward from MEM/WB stage
// - Load-use hazard: stall pipeline for one cycle
// - Control hazards: flush on branches/jumps
// - r0 exception: never forward to/from r0 (hardwired zero)
// =============================================================================


module hazard (
    // From ID stage: source register addresses being read (IF/ID outputs)
    input  wire [2:0]  id_rs_addr,      // rs address in ID stage
    input  wire [2:0]  id_rt_addr,      // rt address in ID stage

    // From ID/EX pipeline register: addresses and control in EX stage
    input  wire [2:0]  ex_rs_addr,      // rs address in EX stage
    input  wire [2:0]  ex_rt_addr,      // rt address in EX stage
    input  wire [2:0]  ex_rd_addr,      // rd (destination) address in EX stage
    input  wire        ex_mem_read,     // load instruction in EX stage
    input  wire        ex_reg_write,    // register write in EX stage

    // From EX/MEM pipeline register: destination and control
    input  wire [2:0]  mem_rd_addr,     // rd address in MEM stage
    input  wire        mem_reg_write,   // register write enable in MEM stage
    input  wire        mem_mem_to_reg,  // load instruction in MEM stage (selects mem data)

    // From MEM/WB pipeline register: destination and control
    input  wire [2:0]  wb_rd_addr,      // rd address in WB stage
    input  wire        wb_reg_write,    // register write enable in WB stage

    // From ID stage: control signals for branch/jump detection
    input  wire        id_jump_reg,     // JR instruction in ID stage
    input  wire        id_branch,       // branch instruction in ID stage

    // From EX stage: branch taken signal
    input  wire        ex_branch_taken, // branch was taken in EX stage

    // From ID stage: jump signal
    input  wire        id_jump,         // J/JAL instruction in ID stage

    // Forwarding outputs to EX stage
    output reg  [1:0]  fwd_a_sel,       // 00=regfile, 01=EX/MEM, 10=MEM/WB
    output reg  [1:0]  fwd_b_sel,       // 00=regfile, 01=EX/MEM, 10=MEM/WB

    // Stall/flush outputs
    output wire        stall_pc,        // stall PC register
    output wire        stall_if_id,     // stall IF/ID register
    output wire        flush_if_id,     // flush IF/ID register (insert NOP)
    output wire        flush_id_ex      // flush ID/EX register (insert bubble)
);

    // =========================================================================
    // Data Hazard Detection - EX Forwarding (from EX/MEM stage)
    // =========================================================================
    // EX hazard: instruction in MEM stage writes to register that EX needs
    // Forward from EX/MEM when:
    //   - MEM stage will write to register file (mem_reg_write)
    //   - Destination is not r0 (can't forward from r0)
    //   - Destination matches EX source register
    //   - NOT a load instruction (load data not available until after MEM)
    //     Actually, for MEM stage forwarding: ALU result IS available
    //     Load result is NOT available (mem_mem_to_reg indicates load)

    wire ex_hazard_a = mem_reg_write &&
                       (mem_rd_addr != 3'd0) &&
                       (mem_rd_addr == ex_rs_addr) &&
                       (ex_rs_addr != 3'd0) &&
                       !mem_mem_to_reg;  // Not a load (ALU result available)

    wire ex_hazard_b = mem_reg_write &&
                       (mem_rd_addr != 3'd0) &&
                       (mem_rd_addr == ex_rt_addr) &&
                       (ex_rt_addr != 3'd0) &&
                       !mem_mem_to_reg;

    // =========================================================================
    // Data Hazard Detection - MEM Forwarding (from MEM/WB stage)
    // =========================================================================
    // MEM hazard: instruction in WB stage writes to register that EX needs
    // Forward from MEM/WB when:
    //   - WB stage will write to register file (wb_reg_write)
    //   - Destination is not r0
    //   - Destination matches EX source register
    //   - No EX hazard for same register (EX/MEM has priority - more recent value)

    wire mem_hazard_a = wb_reg_write &&
                        (wb_rd_addr != 3'd0) &&
                        (wb_rd_addr == ex_rs_addr) &&
                        (ex_rs_addr != 3'd0) &&
                        !(mem_reg_write && (mem_rd_addr != 3'd0) &&
                          (mem_rd_addr == ex_rs_addr) && !mem_mem_to_reg);

    wire mem_hazard_b = wb_reg_write &&
                        (wb_rd_addr != 3'd0) &&
                        (wb_rd_addr == ex_rt_addr) &&
                        (ex_rt_addr != 3'd0) &&
                        !(mem_reg_write && (mem_rd_addr != 3'd0) &&
                          (mem_rd_addr == ex_rt_addr) && !mem_mem_to_reg);

    // =========================================================================
    // Load Data Forwarding from MEM stage
    // =========================================================================
    // When MEM stage has a load, we can forward from MEM/WB in next cycle
    // But if EX needs it NOW, we must stall (handled by load_use_stall)
    //
    // This handles: LW r1,0(r2); NOP; ADD r3,r1,r4
    // After the NOP, load result is in WB stage and can be forwarded

    wire mem_load_fwd_a = mem_reg_write &&
                          mem_mem_to_reg &&
                          (mem_rd_addr != 3'd0) &&
                          (mem_rd_addr == ex_rs_addr) &&
                          (ex_rs_addr != 3'd0);

    wire mem_load_fwd_b = mem_reg_write &&
                          mem_mem_to_reg &&
                          (mem_rd_addr != 3'd0) &&
                          (mem_rd_addr == ex_rt_addr) &&
                          (ex_rt_addr != 3'd0);

    // =========================================================================
    // Forwarding MUX Control
    // =========================================================================
    // Priority: EX/MEM forward (01) > MEM/WB forward (10) > regfile (00)
    // For loads in MEM: forward from MEM/WB (via mem_alu_result which has load data)

    always @(*) begin
        // Default: no forwarding, use register file value
        fwd_a_sel = 2'b00;
        fwd_b_sel = 2'b00;

        // Forward A (rs operand)
        if (ex_hazard_a) begin
            fwd_a_sel = 2'b01;  // Forward from EX/MEM (ALU result)
        end else if (mem_hazard_a || mem_load_fwd_a) begin
            fwd_a_sel = 2'b10;  // Forward from MEM/WB (ALU or load data)
        end

        // Forward B (rt operand)
        if (ex_hazard_b) begin
            fwd_b_sel = 2'b01;  // Forward from EX/MEM (ALU result)
        end else if (mem_hazard_b || mem_load_fwd_b) begin
            fwd_b_sel = 2'b10;  // Forward from MEM/WB (ALU or load data)
        end
    end

    // =========================================================================
    // Load-Use Hazard Detection (requires stall)
    // =========================================================================
    // Detect when instruction in EX stage (ID/EX) is a load and instruction
    // in ID stage (IF/ID) needs that value immediately.
    // Must stall for one cycle until load data is available in MEM stage.
    //
    // Load-use stall when:
    //   - EX stage has a load instruction (ex_mem_read)
    //   - EX destination (ex_rd_addr) matches ID source (id_rs_addr or id_rt_addr)
    //   - Destination is not r0

    wire load_use_rs = ex_mem_read &&
                       (ex_rd_addr != 3'd0) &&
                       (ex_rd_addr == id_rs_addr) &&
                       (id_rs_addr != 3'd0);

    wire load_use_rt = ex_mem_read &&
                       (ex_rd_addr != 3'd0) &&
                       (ex_rd_addr == id_rt_addr) &&
                       (id_rt_addr != 3'd0);

    wire load_use_stall = load_use_rs || load_use_rt;

    // =========================================================================
    // JR Hazard Detection
    // =========================================================================
    // JR reads rs in ID stage to compute jump target (id_jr_target = id_rs_val)
    // If the instruction in EX is writing to rs (load or ALU), must stall
    // because JR target is computed in ID, before EX forwarding can help.
    //
    // Also check MEM stage for loads that haven't completed yet.

    wire jr_ex_hazard = id_jump_reg &&
                        ex_reg_write &&
                        (ex_rd_addr != 3'd0) &&
                        (ex_rd_addr == id_rs_addr);

    wire jr_mem_load_hazard = id_jump_reg &&
                              mem_reg_write &&
                              mem_mem_to_reg &&
                              (mem_rd_addr != 3'd0) &&
                              (mem_rd_addr == id_rs_addr);

    wire jr_stall = jr_ex_hazard || jr_mem_load_hazard;

    // =========================================================================
    // Branch Hazard Detection (for early branch resolution)
    // =========================================================================
    // If we resolved branches in ID stage, we'd need to forward/stall there too
    // Currently branches resolve in EX stage, so forwarding handles most cases
    // But branches compare rs and rt in EX stage, so forwarding works

    // =========================================================================
    // Control Hazards - Flush Signals
    // =========================================================================
    // Flush IF/ID when branch is taken (from EX stage)
    // Jump/JR flushes happen naturally through delay slot mechanism
    //
    // MIPS delay slot architecture:
    // - Instruction after branch/jump (delay slot) always executes
    // - Branch/Jump target fetched while delay slot executes
    // - For taken branches, instruction after delay slot must be flushed
    //
    // Timing:
    //   Cycle N:   Branch in EX, delay slot in ID, next instr in IF
    //   Cycle N+1: Delay slot in EX, next instr in ID (needs flush if branch taken)
    //
    // branch_taken is resolved in EX stage
    // At that point, delay slot is in ID, instruction after delay slot is in IF
    // We need to flush IF/ID on next cycle, but actually...
    // With our pipeline, when branch_taken asserts, the instruction in IF/ID
    // is the delay slot - we DON'T want to flush it!
    // The instruction we want to flush is the one currently being fetched.
    //
    // Actually, looking at the stage_if and if_id_reg:
    // - flush input to if_id_reg inserts NOP
    // - This prevents the instruction currently in IF from entering ID
    //
    // So flush_if_id should assert when branch is taken to prevent
    // the instruction AFTER the delay slot from entering the pipeline.

    wire flush_on_branch = ex_branch_taken;

    // For J/JAL/JR: similar logic - delay slot executes, then jump
    // Jump target is computed in ID, so by the time JR is in ID,
    // the delay slot is in IF and will enter ID next cycle
    // We don't flush here because we want delay slot to execute

    // =========================================================================
    // Combined Stall Signal
    // =========================================================================
    wire stall = load_use_stall || jr_stall;

    // =========================================================================
    // Output Assignments
    // =========================================================================
    assign stall_pc = stall;
    assign stall_if_id = stall;
    assign flush_if_id = flush_on_branch && !stall;  // Don't flush if stalling
    assign flush_id_ex = stall;  // Insert bubble into ID/EX when stalling

endmodule
/* verilator lint_on UNUSEDSIGNAL */


// === nanomips_core.v ===
// =============================================================================
// Nano MIPS Core - Top-Level Pipeline Integration
// =============================================================================
// 5-stage pipelined MIPS-inspired processor
// Stages: IF -> ID -> EX -> MEM -> WB
// Pipeline registers between each stage
// =============================================================================


module nanomips_core (
    input  wire        clk,
    input  wire        rst_n,

    // Instruction memory interface
    output wire [10:0] imem_addr,
    output wire        imem_en,
    input  wire [15:0] imem_data,

    // Data memory interface (full 16-bit address for peripheral access)
    output wire [15:0] dmem_addr,
    output wire [15:0] dmem_wdata,
    output wire        dmem_we,
    output wire [1:0]  dmem_byte_en,
    output wire        dmem_en,
    input  wire [15:0] dmem_rdata,

    // Debug outputs for oscilloscope probing
    output wire [15:0] dbg_pc,           // Current PC value
    output wire [15:0] dbg_instr,        // Current instruction
    output wire        dbg_branch_taken, // Branch was taken
    output wire        dbg_jump,         // Jump executing
    output wire        dbg_mem_write,    // Memory write active
    output wire        dbg_mem_read,     // Memory read active
    output wire        dbg_reg_write,    // Register write in WB
    output wire        dbg_stall         // Pipeline stalled
);

    // =========================================================================
    // Hazard Unit Signals
    // =========================================================================
    wire [1:0] fwd_a_sel;       // Forwarding control for rs operand
    wire [1:0] fwd_b_sel;       // Forwarding control for rt operand
    wire       stall_pc;        // Stall PC register
    wire       stall_if_id;     // Stall IF/ID register
    wire       flush_if_id;     // Flush IF/ID register
    wire       flush_id_ex;     // Flush ID/EX register (insert bubble)

    // =========================================================================
    // IF Stage Wires
    // =========================================================================
    wire [15:0] if_instr;
    wire [15:0] if_pc_plus_2;

    // PC control signals
    wire [1:0]  pc_sel;
    wire [15:0] branch_target;
    wire [15:0] jump_target;
    wire [15:0] jr_target;

    // =========================================================================
    // IF/ID Pipeline Register Wires
    // =========================================================================
    wire [15:0] id_instr;
    wire [15:0] id_pc_plus_2;

    // =========================================================================
    // ID Stage Wires
    // =========================================================================
    wire [2:0]  id_rs_addr;
    wire [2:0]  id_rt_addr;
    wire [2:0]  id_rd_addr;
    wire [15:0] id_rs_val;
    wire [15:0] id_rt_val;
    wire [15:0] id_imm_ext;
    wire [15:0] id_jump_target;
    wire [15:0] id_jr_target;
    wire [15:0] id_branch_offset;

    // ID stage control signals
    wire [3:0]  id_alu_op;
    wire        id_alu_src;
    wire        id_mem_read;
    wire        id_mem_write;
    wire        id_mem_byte;
    wire        id_mem_unsigned;
    wire        id_reg_write;
    wire        id_mem_to_reg;
    wire        id_branch;
    wire        id_branch_ne;
    wire        id_jump;
    wire        id_jump_reg;
    wire        id_link;

    // =========================================================================
    // ID/EX Pipeline Register Wires
    // =========================================================================
    wire [2:0]  ex_rs_addr;
    wire [2:0]  ex_rt_addr;
    wire [2:0]  ex_rd_addr;
    wire [15:0] ex_rs_val;
    wire [15:0] ex_rt_val;
    wire [15:0] ex_imm_ext;
    wire [15:0] ex_pc_plus_2;
    wire [15:0] ex_branch_offset;

    // EX stage control signals
    wire [3:0]  ex_alu_op;
    wire        ex_alu_src;
    wire        ex_mem_read;
    wire        ex_mem_write;
    wire        ex_mem_byte;
    wire        ex_mem_unsigned;
    wire        ex_reg_write;
    wire        ex_mem_to_reg;
    wire        ex_branch;
    wire        ex_branch_ne;
    wire        ex_link;

    // =========================================================================
    // EX Stage Wires
    // =========================================================================
    wire [15:0] ex_alu_result;
    wire [15:0] ex_store_data;
    wire        ex_branch_taken;
    wire [15:0] ex_branch_target;
    /* verilator lint_off UNUSEDSIGNAL */ wire ex_zero; /* verilator lint_on UNUSEDSIGNAL */

    // =========================================================================
    // EX/MEM Pipeline Register Wires
    // =========================================================================
    wire [2:0]  mem_rd_addr;
    wire [15:0] mem_alu_result;
    wire [15:0] mem_store_data;
    wire        mem_mem_read;
    wire        mem_mem_write;
    wire        mem_mem_byte;
    wire        mem_mem_unsigned;
    wire        mem_reg_write;
    wire        mem_mem_to_reg;

    // =========================================================================
    // MEM Stage Wires
    // =========================================================================
    wire [15:0] mem_data;
/* verilator lint_off UNUSEDSIGNAL */
    wire        region_dmem;
    wire        region_uart;
    wire        region_gpio;
/* verilator lint_on UNUSEDSIGNAL */

    // =========================================================================
    // MEM/WB Pipeline Register Wires
    // =========================================================================
    wire [2:0]  wb_rd_addr;
    wire [15:0] wb_alu_result;
    wire [15:0] wb_mem_data;
    wire        wb_reg_write;
    wire        wb_mem_to_reg;

    // =========================================================================
    // WB Stage Wires
    // =========================================================================
    wire [15:0] wb_data;

    // =========================================================================
    // PC Selection Logic
    // =========================================================================
    // PC source selection:
    // 00 = sequential (PC + 2)
    // 01 = branch target (from EX stage)
    // 10 = jump target (from ID stage)
    // 11 = JR target (from ID stage)

    assign pc_sel = ex_branch_taken ? 2'b01 :
                    id_jump         ? 2'b10 :
                    id_jump_reg     ? 2'b11 :
                                      2'b00;

    assign branch_target = ex_branch_target;
    assign jump_target   = id_jump_target;
    assign jr_target     = id_jr_target;

    // =========================================================================
    // Forwarding Data Paths (for MEM/WB forwarding to EX stage)
    // =========================================================================
    wire [15:0] fwd_ex_mem = mem_alu_result;
    wire [15:0] fwd_mem_wb = wb_data;

    // =========================================================================
    // Hazard Detection and Forwarding Unit
    // =========================================================================
    hazard u_hazard (
        // ID stage inputs (from IF/ID outputs / stage_id)
        .id_rs_addr     (id_rs_addr),
        .id_rt_addr     (id_rt_addr),

        // EX stage inputs (from ID/EX outputs)
        .ex_rs_addr     (ex_rs_addr),
        .ex_rt_addr     (ex_rt_addr),
        .ex_rd_addr     (ex_rd_addr),
        .ex_mem_read    (ex_mem_read),
        .ex_reg_write   (ex_reg_write),

        // MEM stage inputs (from EX/MEM outputs)
        .mem_rd_addr    (mem_rd_addr),
        .mem_reg_write  (mem_reg_write),
        .mem_mem_to_reg (mem_mem_to_reg),

        // WB stage inputs (from MEM/WB outputs)
        .wb_rd_addr     (wb_rd_addr),
        .wb_reg_write   (wb_reg_write),

        // Control inputs from ID stage
        .id_jump_reg    (id_jump_reg),
        .id_branch      (id_branch),

        // Control inputs from EX stage
        .ex_branch_taken(ex_branch_taken),

        // Control inputs from ID stage
        .id_jump        (id_jump),

        // Forwarding outputs
        .fwd_a_sel      (fwd_a_sel),
        .fwd_b_sel      (fwd_b_sel),

        // Stall/flush outputs
        .stall_pc       (stall_pc),
        .stall_if_id    (stall_if_id),
        .flush_if_id    (flush_if_id),
        .flush_id_ex    (flush_id_ex)
    );

    // =========================================================================
    // IF Stage
    // =========================================================================
    stage_if u_stage_if (
        .clk           (clk),
        .rst_n         (rst_n),
        .stall         (stall_pc),
        .flush         (flush_if_id),
        .pc_sel        (pc_sel),
        .branch_target (branch_target),
        .jump_target   (jump_target),
        .jr_target     (jr_target),
        .imem_addr     (imem_addr),
        .imem_en       (imem_en),
        .imem_data     (imem_data),
        .if_instr      (if_instr),
        .if_pc_plus_2  (if_pc_plus_2)
    );

    // =========================================================================
    // IF/ID Pipeline Register
    // =========================================================================
    if_id_reg u_if_id_reg (
        .clk           (clk),
        .rst_n         (rst_n),
        .stall         (stall_if_id),
        .flush         (flush_if_id),
        .if_instr      (if_instr),
        .if_pc_plus_2  (if_pc_plus_2),
        .id_instr      (id_instr),
        .id_pc_plus_2  (id_pc_plus_2)
    );

    // =========================================================================
    // ID Stage
    // =========================================================================
    stage_id u_stage_id (
        .clk              (clk),
        .rst_n            (rst_n),
        .id_instr         (id_instr),
        .id_pc_plus_2     (id_pc_plus_2),
        .wb_rd_addr       (wb_rd_addr),
        .wb_rd_data       (wb_data),
        .wb_reg_write     (wb_reg_write),
        .id_rs_addr       (id_rs_addr),
        .id_rt_addr       (id_rt_addr),
        .id_rd_addr       (id_rd_addr),
        .id_rs_val        (id_rs_val),
        .id_rt_val        (id_rt_val),
        .id_imm_ext       (id_imm_ext),
        .id_jump_target   (id_jump_target),
        .id_jr_target     (id_jr_target),
        .id_branch_offset (id_branch_offset),
        .id_alu_op        (id_alu_op),
        .id_alu_src       (id_alu_src),
        .id_mem_read      (id_mem_read),
        .id_mem_write     (id_mem_write),
        .id_mem_byte      (id_mem_byte),
        .id_mem_unsigned  (id_mem_unsigned),
        .id_reg_write     (id_reg_write),
        .id_mem_to_reg    (id_mem_to_reg),
        .id_branch        (id_branch),
        .id_branch_ne     (id_branch_ne),
        .id_jump          (id_jump),
        .id_jump_reg      (id_jump_reg),
        .id_link          (id_link)
    );

    // =========================================================================
    // ID/EX Pipeline Register
    // =========================================================================
    id_ex_reg u_id_ex_reg (
        .clk              (clk),
        .rst_n            (rst_n),
        .flush            (flush_id_ex),
        .id_rs_addr       (id_rs_addr),
        .id_rt_addr       (id_rt_addr),
        .id_rd_addr       (id_rd_addr),
        .id_rs_val        (id_rs_val),
        .id_rt_val        (id_rt_val),
        .id_imm_ext       (id_imm_ext),
        .id_pc_plus_2     (id_pc_plus_2),
        .id_branch_offset (id_branch_offset),
        .id_alu_op        (id_alu_op),
        .id_alu_src       (id_alu_src),
        .id_mem_read      (id_mem_read),
        .id_mem_write     (id_mem_write),
        .id_mem_byte      (id_mem_byte),
        .id_mem_unsigned  (id_mem_unsigned),
        .id_reg_write     (id_reg_write),
        .id_mem_to_reg    (id_mem_to_reg),
        .id_branch        (id_branch),
        .id_branch_ne     (id_branch_ne),
        .id_link          (id_link),
        .ex_rs_addr       (ex_rs_addr),
        .ex_rt_addr       (ex_rt_addr),
        .ex_rd_addr       (ex_rd_addr),
        .ex_rs_val        (ex_rs_val),
        .ex_rt_val        (ex_rt_val),
        .ex_imm_ext       (ex_imm_ext),
        .ex_pc_plus_2     (ex_pc_plus_2),
        .ex_branch_offset (ex_branch_offset),
        .ex_alu_op        (ex_alu_op),
        .ex_alu_src       (ex_alu_src),
        .ex_mem_read      (ex_mem_read),
        .ex_mem_write     (ex_mem_write),
        .ex_mem_byte      (ex_mem_byte),
        .ex_mem_unsigned  (ex_mem_unsigned),
        .ex_reg_write     (ex_reg_write),
        .ex_mem_to_reg    (ex_mem_to_reg),
        .ex_branch        (ex_branch),
        .ex_branch_ne     (ex_branch_ne),
        .ex_link          (ex_link)
    );

    // =========================================================================
    // EX Stage
    // =========================================================================
    stage_ex u_stage_ex (
        .rs_val        (ex_rs_val),
        .rt_val        (ex_rt_val),
        .imm_ext       (ex_imm_ext),
        .pc_plus_2     (ex_pc_plus_2),
        .branch_offset (ex_branch_offset),
        .alu_op        (ex_alu_op),
        .alu_src       (ex_alu_src),
        .branch        (ex_branch),
        .branch_ne     (ex_branch_ne),
        .link          (ex_link),
        .fwd_ex_mem    (fwd_ex_mem),
        .fwd_mem_wb    (fwd_mem_wb),
        .fwd_a_sel     (fwd_a_sel),
        .fwd_b_sel     (fwd_b_sel),
        .alu_result    (ex_alu_result),
        .store_data    (ex_store_data),
        .branch_taken  (ex_branch_taken),
        .branch_target (ex_branch_target),
        .zero          (ex_zero)
    );

    // =========================================================================
    // EX/MEM Pipeline Register
    // =========================================================================
    ex_mem_reg u_ex_mem_reg (
        .clk              (clk),
        .rst_n            (rst_n),
        .flush            (1'b0),  // EX/MEM flush not used for now
        .ex_rd_addr       (ex_rd_addr),
        .ex_alu_result    (ex_alu_result),
        .ex_store_data    (ex_store_data),
        .ex_mem_read      (ex_mem_read),
        .ex_mem_write     (ex_mem_write),
        .ex_mem_byte      (ex_mem_byte),
        .ex_mem_unsigned  (ex_mem_unsigned),
        .ex_reg_write     (ex_reg_write),
        .ex_mem_to_reg    (ex_mem_to_reg),
        .mem_rd_addr      (mem_rd_addr),
        .mem_alu_result   (mem_alu_result),
        .mem_store_data   (mem_store_data),
        .mem_mem_read     (mem_mem_read),
        .mem_mem_write    (mem_mem_write),
        .mem_mem_byte     (mem_mem_byte),
        .mem_mem_unsigned (mem_mem_unsigned),
        .mem_reg_write    (mem_reg_write),
        .mem_mem_to_reg   (mem_mem_to_reg)
    );

    // =========================================================================
    // MEM Stage
    // =========================================================================
    stage_mem u_stage_mem (
        .alu_result    (mem_alu_result),
        .store_data    (mem_store_data),
        .mem_read      (mem_mem_read),
        .mem_write     (mem_mem_write),
        .mem_byte      (mem_mem_byte),
        .mem_unsigned  (mem_mem_unsigned),
        .dmem_rdata    (dmem_rdata),
        .dmem_addr     (dmem_addr),
        .dmem_wdata    (dmem_wdata),
        .dmem_we       (dmem_we),
        .dmem_byte_en  (dmem_byte_en),
        .dmem_en       (dmem_en),
        .region_dmem   (region_dmem),
        .region_uart   (region_uart),
        .region_gpio   (region_gpio),
        .mem_data      (mem_data)
    );

    // =========================================================================
    // MEM/WB Pipeline Register
    // =========================================================================
    mem_wb_reg u_mem_wb_reg (
        .clk            (clk),
        .rst_n          (rst_n),
        .mem_rd_addr    (mem_rd_addr),
        .mem_alu_result (mem_alu_result),
        .mem_mem_data   (mem_data),
        .mem_reg_write  (mem_reg_write),
        .mem_mem_to_reg (mem_mem_to_reg),
        .wb_rd_addr     (wb_rd_addr),
        .wb_alu_result  (wb_alu_result),
        .wb_mem_data    (wb_mem_data),
        .wb_reg_write   (wb_reg_write),
        .wb_mem_to_reg  (wb_mem_to_reg)
    );

    // =========================================================================
    // WB Stage
    // =========================================================================
    stage_wb u_stage_wb (
        .alu_result (wb_alu_result),
        .mem_data   (wb_mem_data),
        .mem_to_reg (wb_mem_to_reg),
        .wb_data    (wb_data)
    );

    // =========================================================================
    // Debug Outputs
    // =========================================================================
    assign dbg_pc           = {5'b0, imem_addr};  // Current fetch address
    assign dbg_instr        = id_instr;           // Instruction in ID stage
    assign dbg_branch_taken = ex_branch_taken;    // Branch taken in EX
    assign dbg_jump         = id_jump | id_jump_reg;  // Jump in ID
    assign dbg_mem_write    = mem_mem_write;      // Store in MEM stage
    assign dbg_mem_read     = mem_mem_read;       // Load in MEM stage
    assign dbg_reg_write    = wb_reg_write;       // Writeback active
    assign dbg_stall        = stall_pc;           // Pipeline stalled

endmodule


