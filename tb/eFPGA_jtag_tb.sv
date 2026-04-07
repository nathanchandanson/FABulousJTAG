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

    /* verilator lint_off WIDTHEXPAND */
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

        jtag_rti_goto_shiftIR();
        // Shifting IR
        jtag_shift_goto_selectDR (
            .values(4'b0101),
            .nbr_values(4)
        );

        // Go from selectDR to shiftDR
        tms = 1'b0;
        repeat (2) @(negedge tck);
        // Start bitstream

        jtag_shift (
            .values(32'h00aaff01),
            .nbr_values(32)
        );
        jtag_shift (
            .values(32'h00000001),
            .nbr_values(32)
        );
        jtag_shift (
            .values(32'hffffffff),
            .nbr_values(32)
        );
        jtag_shift (
            .values(32'hdeadbeef),
            .nbr_values(32)
        );
        jtag_shift (
            .values(32'hfab0fab1),
            .nbr_values(32)
        );
        tms = 1'b1;

        repeat (100) @(negedge tck);
        $finish;
    end


    ///////////////////////////
    // Tasks to control JTAG //
    ///////////////////////////
    // Going to tlr from any state
    task jtag_goto_tlr;
        tms = 1'b1;
        repeat (5) @(negedge tck);
    endtask

    // RTI -> ShiftIR
    task jtag_rti_goto_shiftIR;
        tms = 1'b1;
        repeat (2) @(negedge tck);
        tms = 1'b0;
        repeat (2) @(negedge tck);
    endtask

    /* verilator lint_off UNDRIVEN */
    // Shift up to 32 bits word
    localparam MAX_SHIFT_NBR = 32;
    task jtag_shift (
        input logic[MAX_SHIFT_NBR-1:0] values,
        input int nbr_values
    );
        for (int i = 0; i < nbr_values; i++) begin
            tdi = values[i];
            @(negedge tck);
        end
    endtask

    // Shift up to 32 bits word -> SelectDR
    task jtag_shift_goto_selectDR (
        input logic[MAX_SHIFT_NBR-1:0] values,
        input int nbr_values
    );
        for (int i = 0; i < nbr_values; i++) begin
            tdi = values[i];
            if (i == nbr_values - 1) tms = 1'b1;
            @(negedge tck);
        end
        repeat (2) @(negedge tck);
    endtask
    /* verilator lint_on UNDRIVEN */
endmodule;
