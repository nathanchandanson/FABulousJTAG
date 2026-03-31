`timescale 1ps/1ps
module instr_reg_dec_tb;

/* verilator lint_off UNDRIVEN */
/* verilator lint_off UNUSED */
    logic tck, tdi, tdo, trst;
    jtag_pkg::operation_t op;
    jtag_pkg::register_t register;
    jtag_pkg::dr_t dr;
    jtag_pkg::instr_t instr;

    always #5000 tck = (tck === 1'b0);

    instr_reg_dec instr_reg_dec_i (
        .tck_i(tck),
        .tdi_i(tdi),
        .tdo_o(tdo),
        .trst_ni(trst),

        .op_i(op),
        .reg_i(register),

        .dr_o(dr),
        .instr_o(instr)
    );

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, instr_reg_dec_tb);

        trst = 1'b0;
        op = jtag_pkg::OP_TEST_LOGIC_RESET;
        register = jtag_pkg::REG_NONE;
        tdi = 1'b0;
        repeat (10) @(posedge tck);
        trst = 1'b1;
        repeat (10) @(posedge tck);

        // $display("%d, %d, %d, %d, %d", $size(tms_stimulus), $size(tdi_stimulus), $size(op_expected), $size(reg_expected), $size(dr_expected));
        for (int i = 0; i < $size(tms_stimulus); i++) begin
            tdi = tdi_stimulus[i];
            op = op_expected[i];
            register = reg_expected[i];
            repeat (1) @(negedge tck);
        end

        repeat (20) @(posedge tck);
        $finish;
    end

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tap_controller_tb);  // 0 = all hierarchy levels

        repeat (20) @(posedge tck);

        for (int i = 0; i < $size(tms_stimulus); i++) begin
            assert (dr == dr_expected[i]) else
                $display("i: %d, dr: %s, dr_expected[i-1]: %s, dr_expected[i]: %s", i, dr.name(), dr_expected[i-1].name(), dr_expected[i].name());
            assert (instr == instr_expected[i]) else
                $display("i: %d, instr: %s, instr_expected[i-1]: %s, instr_expected[i]: %s", i, instr.name(), instr_expected[i-1].name(), instr_expected[i].name());
            repeat (1) @(posedge tck);
            repeat (1) @(negedge tck);
        end

        repeat (20) @(posedge tck);
        $finish;
    end
endmodule;
