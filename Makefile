# Tools
VERILATOR ?= verilator
YOSYS     ?= yosys
NEXTPNR   ?= nextpnr-ecp5
ECPPACK   ?= ecppack
ICESPROG  ?= icesprog

# Files and directories
SRC_DIR   := src
HDR_DIR   := headers
TB_DIR    := tb
SYNTH_DIR := synthesis
CONSTR_DIR := constraints
BUILD_DIR := build

SRC := $(wildcard $(SRC_DIR)/*.sv)
HDR := $(wildcard $(HDR_DIR)/*.svh)
TB  := $(TB_DIR)/tb_top.sv

TOP     := top_module
JSON    := $(BUILD_DIR)/$(TOP).json
CONFIG  := $(BUILD_DIR)/$(TOP).config
BIT     := $(BUILD_DIR)/$(TOP).bit
LPF     := $(CONSTR_DIR)/constraints.lpf
SYNTH_SCRIPT := $(SYNTH_DIR)/synth_ecp5.ys

# Simulation (Verilator)
VERILATOR_FLAGS  = -sv --timing --trace --binary -Wall
VERILATOR_FLAGS += -Wno-UNUSEDSIGNAL -Wno-UNDRIVEN -Wno-DECLFILENAME -Wno-SYNCASYNCNET
VERILATOR_FLAGS += +incdir+$(HDR_DIR)
SIM_BIN := $(BUILD_DIR)/tb_top

# Nextpnr flags for ECP5 (iCESugar-Pro: LFE5U-25F-6BG256C)
NEXTPNR_FLAGS  = --speed 6 --25k --package CABGA256
NEXTPNR_FLAGS += --json $(JSON)
NEXTPNR_FLAGS += --lpf $(LPF)
NEXTPNR_FLAGS += --textcfg $(CONFIG)

export TRELLIS_DB=/opt/oss-cad-suite/share/trellis/database

# Phony targets
.PHONY: all sim synth place route prog clean

all: $(BIT)

# ---------- Simulation ----------
sim: $(SIM_BIN)
	./$(SIM_BIN)

$(SIM_BIN): $(SRC) $(TB) $(HDR)
	@mkdir -p $(BUILD_DIR)
	$(VERILATOR) $(VERILATOR_FLAGS) --top-module tb_top --Mdir $(BUILD_DIR) -o $(SIM_BIN) $(SRC) $(TB)

# ---------- Synthesis ----------
synth: $(JSON)

$(JSON): $(SRC) $(HDR) $(SYNTH_SCRIPT)
	@mkdir -p $(BUILD_DIR)
	$(YOSYS) -s $(SYNTH_SCRIPT) > $(BUILD_DIR)/synth.log 2>&1

# Vector schematic (SVG)
svg-schematic: $(JSON)
	$(YOSYS) -p "read_json $(JSON); show -format svg -prefix build/schematic -viewer none"
	@echo "SVG schematic saved to build/schematic.svg"

# Dot file for interactive viewing
dot-schematic: $(JSON)
	$(YOSYS) -p "read_json $(JSON); show -format dot -prefix build/schematic -viewer none"
	@echo "Dot file saved to build/schematic.dot"
	@echo "Open with: xdot build/schematic.dot"

# ---------- Place & Route ----------
place: $(CONFIG)

$(CONFIG): $(JSON)
	$(NEXTPNR) $(NEXTPNR_FLAGS) 2>&1 | tee $(BUILD_DIR)/pnr.log

# ---------- Place & Route in GUI mode ----------
place-gui: $(JSON)
	$(NEXTPNR) $(NEXTPNR_FLAGS) --gui

# ---------- Bitstream ----------
bit: $(BIT)

$(BIT): $(CONFIG)
	$(ECPPACK) $< $@

# ---------- Programming ----------
prog: $(BIT)
	$(ICESPROG) $<

# ---------- Clean ----------
clean:
	rm -rf $(BUILD_DIR) $(SIM_BIN)
