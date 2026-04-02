`timescale 1ps/1ps
/* verilator lint_off PINCONNECTEMPTY */
/* verilator lint_off UNUSEDSIGNAL */
module eFPGA_jtag_tb;

    logic tck, tms, tdi, tdo, trst;

    always #5000 tck = (tck === 1'b0);

    eFPGA_jtag #(
        .FrameBitsPerRow(32),
        .IOBPins(28),
        .IdentificationCode(32'b0101_1010101010101010_11111111000_1)
    ) eFPGA_jtag_i (
        .tck_i(tck),
        .tms_i(tms),
        .tdi_i(tdi),
        .tdo_o(tdo),
        .trst_ni(trst),

        .O_fab_o(),
        .O_top_i(),
        .I_fab_i(),
        .I_top_o(),
        .T_fab_i(),
        .T_top_o(),

        .bitstream_packet(),
        .bitstream_strobe()
    );

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, eFPGA_jtag_tb);  // 0 = all hierarchy levels

        #100;
        trst = 1'b0;
        #100;
        trst = 1'b1;
        #100;
        repeat (20) @(negedge tck);
        #2500;
        // Go to Shift IR
        @(negedge tck);
        tms = 1'b0;
        @(negedge tck);
        tms = 1'b1;
        repeat (2) @(negedge tck);
        tms = 1'b0;
        @(negedge tck);
        // Start shifting IR
        @(negedge tck)
        tdi = 1'b1;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b1;
        @(negedge tck);
        tdi = 1'b0;
        tms = 1'b1;
        // Update and go to Shift DR
        repeat (3) @(negedge tck);
        tms = 1'b0;
        repeat (2) @(negedge tck);
        // Start Shift DR
        tdi = 1'b1;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);

        tdi = 1'b1;
        @(negedge tck);
        tdi = 1'b1;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b1;
        @(negedge tck);

        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b1;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b1;
        @(negedge tck);

        tdi = 1'b1;
        @(negedge tck);
        tdi = 1'b1;
        @(negedge tck);
        tdi = 1'b1;
        @(negedge tck);
        tdi = 1'b1;
        @(negedge tck);

        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);

        tdi = 1'b1;
        @(negedge tck);
        tdi = 1'b1;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b1;
        @(negedge tck);

        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b1;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b1;
        @(negedge tck);

        tdi = 1'b1;
        @(negedge tck);
        tdi = 1'b1;
        @(negedge tck);
        tdi = 1'b1;
        @(negedge tck);
        tdi = 1'b1;
        @(negedge tck);


        #20000;
        $finish;
    end

    // initial begin
    //     $dumpfile("dump.vcd");
    //     $dumpvars(0, tap_controller_tb);  // 0 = all hierarchy levels

    //     // Got to reset
    //     repeat (20) @(posedge tck) tms = 1'b1;

    //     for (int i = 0; i < $size(tms_stimulus); i++) begin
    //         assert (op == op_expected[i]) else
    //             $display("i: %d, op: %s, op_expected[i-1]: %s, op_expected[i]: %s", i, op.name(), op_expected[i-1].name(), op_expected[i].name());
    //         assert (register == reg_expected[i]) else
    //             $display("i: %d, reg: %s, reg_expected[i-1]: %s, reg_expected[i]: %s", i, register.name(), reg_expected[i-1].name(), reg_expected[i].name());
    //         repeat (1) @(posedge tck);
    //         repeat (1) @(negedge tck);
    //     end

    //     repeat (20) @(posedge tck);
    //     $finish;
    // end
endmodule;
