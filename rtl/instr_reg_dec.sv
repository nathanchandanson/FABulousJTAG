`timescale 1ps/1ps

module instr_reg_dec (
    input logic tck_i,
    input logic tdi_i,
    output logic tdo_o,
    input logic trst_ni,

    input jtag_pkg::operation_t op_i,
    input jtag_pkg::register_t reg_i,

    output jtag_pkg::dr_t dr_o
);

    /////////////////
    // IR Register //
    /////////////////
    logic [jtag_pkg::IR_SIZE-1:0] ir_shift;
    logic [jtag_pkg::IR_SIZE-1:0] ir_parallel_clocked;
    logic [jtag_pkg::IR_SIZE-1:0] ir_parallel;

    // Updating Shift register stage
    always_ff @(posedge tck_i) begin
        if (reg_i == jtag_pkg::REG_IR) begin
            case (op_i)
                jtag_pkg::OP_CAPTURE: ir_shift <= {{(jtag_pkg::IR_SIZE-2){1'b0}}, 2'b01};
                jtag_pkg::OP_SHIFT: begin
                    ir_shift[jtag_pkg::IR_SIZE-1]   <= tdi_i;
                    ir_shift[jtag_pkg::IR_SIZE-2:0] <= ir_shift[jtag_pkg::IR_SIZE-1:1];
                    tdo_o <= ir_shift[0];
                end

                default: ir_shift <= ir_shift;
            endcase
        end else ir_shift <= ir_shift;
    end

    // Latching until UpdateIR or TestLogicReset states
    // Latched at falling edge of tck
    always_ff @(negedge tck_i) begin
        if (op_i == jtag_pkg::OP_UPDATE && reg_i == jtag_pkg::REG_IR) ir_parallel_clocked <= ir_shift;
        else if (op_i == jtag_pkg::OP_TEST_LOGIC_RESET) ir_parallel_clocked <= jtag_pkg::INSTR_IDCODE;
        else ir_parallel_clocked <= ir_parallel_clocked;
    end
    // Update latched output asynchronously when trst low
    assign ir_parallel = (!trst_ni) ? jtag_pkg::INSTR_IDCODE : ir_parallel_clocked;


    /////////////
    // Decoder //
    /////////////
    always_comb begin
        case (ir_parallel)
            jtag_pkg::INSTR_BYPASS:         dr_o = jtag_pkg::DR_BYPASS;
            jtag_pkg::INSTR_SAMPLE:         dr_o = jtag_pkg::DR_BSR;
            jtag_pkg::INSTR_SAMPLE_PRELOAD: dr_o = jtag_pkg::DR_BSR;
            jtag_pkg::INSTR_EXTEST:         dr_o = jtag_pkg::DR_BSR;
            jtag_pkg::INSTR_IDCODE:         dr_o = jtag_pkg::DR_ID;
            //jtag_pkg::INSTR_INTEST:
            //jtag_pkg::INSTR_RUNBIST:
            jtag_pkg::INSTR_CONFIG:         dr_o = jtag_pkg::DR_CONFIG;

            default: dr_o = jtag_pkg::DR_BYPASS;    // If instruction not recognised : bypass
        endcase
    end

endmodule
