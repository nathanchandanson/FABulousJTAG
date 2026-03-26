`timescale 1ps/1ps
module tap_controller_tb;

    logic tck, tms, trst;
    jtag_pkg::operation_t op;
    jtag_pkg::register_t register;
    assign trst = 1'b1;

    always #5000 tck = (tck === 1'b0);

    tap_controller tap_controller_i (
        // JTAG Control inputs
        .tck_i(tck),
        .trst_ni(trst),
        .tms_i(tms),
        // Output control signals
        .op_o(op),
        .reg_o(register)
    );

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tap_controller_tb);  // 0 = all hierarchy levels

        // Got to reset
        repeat (20) @(posedge tck) tms = 1'b1;

        for (int i = 0; i < $size(tms_stimulus); i++) begin
            tms = tms_stimulus[i];
            repeat (1) @(negedge tck);
        end

        repeat (20) @(posedge tck);
        $finish;
    end

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tap_controller_tb);  // 0 = all hierarchy levels

        // Got to reset
        repeat (20) @(posedge tck) tms = 1'b1;

        for (int i = 0; i < $size(tms_stimulus); i++) begin
            assert (op == op_expected[i]) else
                $display("i: %d, op: %s, op_expected[i-1]: %s, op_expected[i]: %s", i, op.name(), op_expected[i-1].name(), op_expected[i].name());
            assert (register == reg_expected[i]) else
                $display("i: %d, reg: %s, reg_expected[i-1]: %s, reg_expected[i]: %s", i, register.name(), reg_expected[i-1].name(), reg_expected[i].name());
            repeat (1) @(posedge tck);
            repeat (1) @(negedge tck);
        end

        repeat (20) @(posedge tck);
        $finish;
    end
endmodule;
