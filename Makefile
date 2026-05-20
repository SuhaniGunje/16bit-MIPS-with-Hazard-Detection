# =============================================================================
# NanoMIPS 16-bit Pipelined CPU — Icarus Verilog Build System
# =============================================================================
# Usage:
#   make all          — build and run all testbenches
#   make tb_control   — single testbench
#   make sim          — full pipeline integration simulation
#   make waves        — open waveform in GTKWave (requires gtkwave)
#   make clean        — remove build artefacts

IVERILOG = iverilog
VVP      = vvp
GTKWAVE  = gtkwave
FLAGS    = -g2012
INC      = -I rtl/core
BUILD    = build
RTL      = rtl/core
TB       = tb

# All RTL source files (dependency order)
RTL_SRCS = \
  $(RTL)/pc_reg.v       \
  $(RTL)/if_id_reg.v    \
  $(RTL)/stage_if.v     \
  $(RTL)/regfile.v      \
  $(RTL)/control.v      \
  $(RTL)/stage_id.v     \
  $(RTL)/id_ex_reg.v    \
  $(RTL)/alu.v          \
  $(RTL)/stage_ex.v     \
  $(RTL)/ex_mem_reg.v   \
  $(RTL)/stage_mem.v    \
  $(RTL)/mem_wb_reg.v   \
  $(RTL)/stage_wb.v     \
  $(RTL)/hazard.v       \
  $(RTL)/imem.v         \
  $(RTL)/dmem.v         \
  $(RTL)/nanomips_core.v

.PHONY: all sim waves clean \
        tb_control tb_hazard tb_stage_wb tb_stage_ex \
        tb_stage_mem tb_stage_id tb_nanomips_core

# ── Default: run every testbench ─────────────────────────────────────────────
all: tb_control tb_hazard tb_stage_wb tb_stage_ex \
     tb_stage_mem tb_stage_id tb_nanomips_core
	@echo ""
	@echo "============================================="
	@echo "  All testbenches complete"
	@echo "============================================="

$(BUILD):
	mkdir -p $(BUILD)

# ── Unit testbenches ──────────────────────────────────────────────────────────
tb_control: $(BUILD)
	@echo "\n--- Compiling tb_control ---"
	$(IVERILOG) $(FLAGS) $(INC) -o $(BUILD)/tb_control \
	    $(RTL)/control.v $(TB)/tb_control.v
	@echo "--- Running tb_control ---"
	$(VVP) $(BUILD)/tb_control

tb_hazard: $(BUILD)
	@echo "\n--- Compiling tb_hazard ---"
	$(IVERILOG) $(FLAGS) $(INC) -o $(BUILD)/tb_hazard \
	    $(RTL)/hazard.v $(TB)/tb_hazard.v
	@echo "--- Running tb_hazard ---"
	$(VVP) $(BUILD)/tb_hazard

tb_stage_wb: $(BUILD)
	@echo "\n--- Compiling tb_stage_wb ---"
	$(IVERILOG) $(FLAGS) $(INC) -o $(BUILD)/tb_stage_wb \
	    $(RTL)/stage_wb.v $(TB)/tb_stage_wb.v
	@echo "--- Running tb_stage_wb ---"
	$(VVP) $(BUILD)/tb_stage_wb

tb_stage_ex: $(BUILD)
	@echo "\n--- Compiling tb_stage_ex ---"
	$(IVERILOG) $(FLAGS) $(INC) -o $(BUILD)/tb_stage_ex \
	    $(RTL)/alu.v $(RTL)/stage_ex.v $(TB)/tb_stage_ex.v
	@echo "--- Running tb_stage_ex ---"
	$(VVP) $(BUILD)/tb_stage_ex

tb_stage_mem: $(BUILD)
	@echo "\n--- Compiling tb_stage_mem ---"
	$(IVERILOG) $(FLAGS) $(INC) -o $(BUILD)/tb_stage_mem \
	    $(RTL)/stage_mem.v $(TB)/tb_stage_mem.v
	@echo "--- Running tb_stage_mem ---"
	$(VVP) $(BUILD)/tb_stage_mem

tb_stage_id: $(BUILD)
	@echo "\n--- Compiling tb_stage_id ---"
	$(IVERILOG) $(FLAGS) $(INC) -o $(BUILD)/tb_stage_id \
	    $(RTL)/regfile.v $(RTL)/control.v $(RTL)/stage_id.v \
	    $(TB)/tb_stage_id.v
	@echo "--- Running tb_stage_id ---"
	$(VVP) $(BUILD)/tb_stage_id

# ── Full pipeline integration simulation ──────────────────────────────────────
tb_nanomips_core sim: $(BUILD)
	@echo "\n--- Compiling full pipeline ---"
	$(IVERILOG) $(FLAGS) $(INC) -o $(BUILD)/tb_nanomips_core \
	    $(RTL_SRCS) $(TB)/tb_nanomips_core.v
	@echo "--- Running full pipeline simulation ---"
	$(VVP) $(BUILD)/tb_nanomips_core

# ── Waveform viewer ───────────────────────────────────────────────────────────
waves: sim
	$(GTKWAVE) $(BUILD)/tb_nanomips_core.vcd &

# ── Cleanup ───────────────────────────────────────────────────────────────────
clean:
	rm -rf $(BUILD)
