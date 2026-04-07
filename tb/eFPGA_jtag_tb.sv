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
        // Start bitstream
        // 1
        tdi = 1'b1;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        // 0
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        // F
        tdi = 1'b1;
        @(negedge tck);
        tdi = 1'b1;
        @(negedge tck);
        tdi = 1'b1;
        @(negedge tck);
        tdi = 1'b1;
        @(negedge tck);
        // F
        tdi = 1'b1;
        @(negedge tck);
        tdi = 1'b1;
        @(negedge tck);
        tdi = 1'b1;
        @(negedge tck);
        tdi = 1'b1;
        @(negedge tck);
        // A
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b1;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b1;
        @(negedge tck);
        // A
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b1;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b1;
        @(negedge tck);
        // 0
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        // 0
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);


        // 1
        tdi = 1'b1;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        // 0
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        // 0
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        // 0
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        // 0
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        // 0
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        // 0
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        // 0
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);

        // 0
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        // 0
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        // 0
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        // 0
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        // 0
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        // 0
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        // 0
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        // 0
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);

        // 0
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        // 0
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        // 0
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        // 0
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        // 0
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        // 0
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        // 0
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        // 0
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);
        tdi = 1'b0;
        @(negedge tck);

        // Start Shift DR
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

        // Start Shift DR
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
        tms = 1'b1;

        repeat (100) @(negedge tck);
        $finish;
    end
endmodule;
