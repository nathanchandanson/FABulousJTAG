DESIGN_FILE = ./defines/jtag_pkg.sv       \
			  ./rtl/tap_controller.sv     \
			  ./rtl/instr_reg_dec.sv      \
			  ./rtl/boundary_scan_reg.sv  \
			  ./rtl/data_regs.sv		  \
			  ./rtl/eFPGA_jtag.sv

TB_FILES = ./tb/jtag_inputs.sv 		 \
		   ./tb/tap_controller_tb.sv \
		   ./tb/instr_reg_dec_tb.sv  \
		   ./tb/eFPGA_jtag_tb.sv

lint:
	verilator --lint-only -Wall ${DESIGN_FILE} ${TB_FILES}

run_tb:
	verilator --binary -j 0 -Wall --trace ${DESIGN_FILE} ${TB_FILES} --top-module ${TARGET} && clear && ./obj_dir/V${TARGET}

clean:
	rm -r ./obj_dir
