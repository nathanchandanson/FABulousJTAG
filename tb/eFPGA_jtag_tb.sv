`timescale 1ps/1ps
/* verilator lint_off PINCONNECTEMPTY */
/* verilator lint_off UNUSEDSIGNAL */
module eFPGA_jtag_tb;

    logic tck, tms, tdi, tdo, trst;
    localparam FrameBitsPerRow = 32;
    localparam NumberPin = 28;
    localparam IdentificationCode = 32'b0101_1010101010101010_11111111000_1;
    logic [NumberPin-1:0] O_fab_o;
    logic [NumberPin-1:0] O_top_i;
    logic [NumberPin-1:0] I_fab_i;
    logic [NumberPin-1:0] I_top_o;
    logic [NumberPin-1:0] T_fab_i;
    logic [NumberPin-1:0] T_top_o;
    logic [FrameBitsPerRow-1:0] bitstream_packet;
    logic bitstream_strobe;

    localparam NBR_TESTPOINTS = 1000;
    logic [MAX_SHIFT_NBR-1:0] values_shift_tdi;
    logic [MAX_SHIFT_NBR-1:0] values_shift_tdo;
    integer pause_bit;

    always #5000 tck = (tck === 1'b0);

    eFPGA_jtag #(
        .FrameBitsPerRow(FrameBitsPerRow),
        .IOBPins(NumberPin),
        .IdentificationCode(IdentificationCode)
    ) eFPGA_jtag_i (
        .tck_i(tck),
        .tms_i(tms),
        .tdi_i(tdi),
        .tdo_o(tdo),
        .trst_ni(trst),

        .O_fab_o(O_fab_o),
        .O_top_i(O_top_i),
        .I_fab_i(I_fab_i),
        .I_top_o(I_top_o),
        .T_fab_i(T_fab_i),
        .T_top_o(T_top_o),

        .bitstream_packet(bitstream_packet),
        .bitstream_strobe(bitstream_strobe)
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
        @(negedge tck);

        //////////////////////////
        // Test SAMPLE_PRELOAD  //
        // Only SAMPLE part     //
        // Full shift, no pause //
        //////////////////////////
        $display("//////////////////////////");
        $display("// Test SAMPLE_PRELOAD  //");
        $display("// Only SAMPLE part     //");
        $display("// Full shift, no pause //");
        $display("//////////////////////////");
        jtag_goto_tlr();
        // Go to Shift IR
        tms = 1'b0;
        @(negedge tck);
        jtag_rti_goto_shiftIR();

        // Shifting IR
        jtag_shift_goto_selectDR (
            .values_tdi(jtag_pkg::INSTR_SAMPLE_PRELOAD),
            .values_tdo(values_shift_tdo),
            .nbr_values(jtag_pkg::IR_SIZE)
        );

        // Testing loop
        for (int i = 0; i < NBR_TESTPOINTS; i++) begin
            /* verilator lint_off WIDTHTRUNC */
            O_top_i = $urandom;
            T_fab_i = $urandom;
            I_fab_i = $urandom;
            /* verilator lint_on WIDTHTRUNC */

            // Go from selectDR to shiftDR
            tms = 1'b0;
            repeat (2) @(negedge tck);

            // Shift random bits at the tdi
            jtag_shift_goto_selectDR (
                .values_tdi({NumberPin*3{1'b0}}),
                .values_tdo(values_shift_tdo),
                .nbr_values(NumberPin*3)
            );

            // $display ("TDO: %B", tdo_out_pins);
            // $display ("T: %B", T_fab_i);
            // $display ("I: %B", I_fab_i);
            // $display ("O: %B", O_top_i);
            for (int j = 0; j < NumberPin*3; j++) begin
                case (j%3)
                    0: if (values_shift_tdo[j] != T_fab_i[j/3]) $display("Error at bit n° %d of T pin", j/3);
                    1: if (values_shift_tdo[j] != I_fab_i[(j-1)/3]) $display("Error at bit n° %d of I pin", (j-1)/3);
                    2: if (values_shift_tdo[j] != O_top_i[(j-2)/3]) $display("Error at bit n° %d of O pin", (j-2)/3);
                    default: ;
                endcase
            end
        end
        $display("DONE\n");

        /////////////////////////
        // Test SAMPLE_PRELOAD //
        // Only SAMPLE part    //
        // Pause in the middle //
        /////////////////////////
        $display("/////////////////////////");
        $display("// Test SAMPLE_PRELOAD //");
        $display("// Only SAMPLE part    //");
        $display("// Pause in the middle //");
        $display("/////////////////////////");
        jtag_goto_tlr();
        // Go to Shift IR
        tms = 1'b0;
        @(negedge tck);
        jtag_rti_goto_shiftIR();

        // Shifting IR
        jtag_shift_goto_selectDR (
            .values_tdi(jtag_pkg::INSTR_SAMPLE_PRELOAD),
            .values_tdo(values_shift_tdo),
            .nbr_values(jtag_pkg::IR_SIZE)
        );

        // Testing loop
        for (int i = 0; i < NBR_TESTPOINTS; i++) begin
            /* verilator lint_off WIDTHTRUNC */
            O_top_i = $urandom;
            T_fab_i = $urandom;
            I_fab_i = $urandom;
            /* verilator lint_on WIDTHTRUNC */
            pause_bit = $urandom % (NumberPin*3);
            pause_bit = (pause_bit == 0) ? pause_bit + 1 : pause_bit;
            // $display("Pause bit: %d", pause_bit);

            // Go from selectDR to shiftDR
            tms = 1'b0;
            repeat (2) @(negedge tck);

            // Before pause
            jtag_shift_goto_pause (
                .values_tdi({NumberPin*3{1'b0}}),
                .values_tdo(values_shift_tdo),
                .nbr_values(pause_bit)
            );
            for (int j = 0; j < pause_bit; j++) begin
                case (j%3)
                    0: if (values_shift_tdo[j] != T_fab_i[j/3]) $display("Error at bit n° %d of T pin", j/3);
                    1: if (values_shift_tdo[j] != I_fab_i[(j-1)/3]) $display("Error at bit n° %d of I pin", (j-1)/3);
                    2: if (values_shift_tdo[j] != O_top_i[(j-2)/3]) $display("Error at bit n° %d of O pin", (j-2)/3);
                    default: ;
                endcase
            end
            // After pause
            tms = 1'b0;
            repeat (20) @(negedge tck);
            tms = 1'b1;
            @(negedge tck);
            tms = 1'b0;
            @(negedge tck);
            jtag_shift_goto_selectDR (
                .values_tdi({NumberPin*3{1'b0}}),
                .values_tdo(values_shift_tdo),
                .nbr_values(NumberPin*3-pause_bit)
            );
            for (int j = 0; j < NumberPin*3 - pause_bit; j++) begin
                case ((j+pause_bit)%3)
                    0: if (values_shift_tdo[j] != T_fab_i[(j+pause_bit)/3]) $display("Error at bit n° %d of T pin", j/3);
                    1: if (values_shift_tdo[j] != I_fab_i[(j+pause_bit-1)/3]) $display("Error at bit n° %d of I pin", (j-1)/3);
                    2: if (values_shift_tdo[j] != O_top_i[(j+pause_bit-2)/3]) $display("Error at bit n° %d of O pin", (j-2)/3);
                    default: ;
                endcase
            end
        end
        $display("DONE\n");

        //////////////////////////
        // Test EXTEST          //
        // PRELOAD then EXTEST  //
        // Full shift, no pause //
        //////////////////////////
        $display("//////////////////////////");
        $display("// Test EXTEST          //");
        $display("// PRELOAD then EXTEST  //");
        $display("// Full shift, no pause //");
        $display("//////////////////////////");
        jtag_goto_tlr();
        // Go to RTI
        tms = 1'b0;
        @(negedge tck);

        // Setup random values to the pins
        /* verilator lint_off WIDTHTRUNC */
        O_top_i = $urandom;
        T_fab_i = $urandom;
        I_fab_i = $urandom;
        /* verilator lint_on WIDTHTRUNC */

        // Testing loop
        for (int i = 0; i < NBR_TESTPOINTS; i++) begin
            jtag_rti_goto_shiftIR();

            // Shifting IR
            jtag_shift_goto_selectDR (
                .values_tdi(jtag_pkg::INSTR_SAMPLE_PRELOAD),
                .values_tdo(values_shift_tdo),
                .nbr_values(jtag_pkg::IR_SIZE)
            );

            // Go from selectDR to shiftDR
            tms = 1'b0;
            repeat (2) @(negedge tck);

            /* verilator lint_off WIDTHTRUNC */
            values_shift_tdi = {(MAX_SHIFT_NBR/31+1){$urandom}};
            /* verilator lint_on WIDTHTRUNC */

            // Shift random bits at the tdi
            jtag_shift_goto_selectDR (
                .values_tdi(values_shift_tdi),
                .values_tdo(values_shift_tdo),
                .nbr_values(NumberPin*3)
            );

            // Go from selectDR to shiftIR
            tms = 1'b1;
            @(negedge tck);
            tms = 1'b0;
            repeat (2) @(negedge tck);

            // Shifting IR
            jtag_shift_goto_runTestIdle (
                .values_tdi(jtag_pkg::INSTR_EXTEST),
                .values_tdo(values_shift_tdo),
                .nbr_values(jtag_pkg::IR_SIZE)
            );

            // Verifying values of the output pins
            for (int j = 0; j < NumberPin*3; j++) begin
                case (j%3)
                    0: if (values_shift_tdi[j] != T_top_o[j/3]) $display("Error at bit n° %d of T pin", j/3);
                    1: if (values_shift_tdi[j] != I_top_o[(j-1)/3]) $display("Error at bit n° %d of I pin", (j-1)/3);
                    2: if (values_shift_tdi[j] != O_fab_o[(j-2)/3]) $display("Error at bit n° %d of O pin", (j-2)/3);
                    default: ;
                endcase
            end
        end
        $display("DONE\n");

        ////////////////////////////
        // Test IDCODE            //
        // 2 pauses in the middle //
        ////////////////////////////
        $display("////////////////////////////");
        $display("// Test IDCODE            //");
        $display("// 2 pauses in the middle //");
        $display("////////////////////////////");
        jtag_goto_tlr();
        // Go to Shift IR
        tms = 1'b0;
        @(negedge tck);
        jtag_rti_goto_shiftIR();
        // Shifting IR
        jtag_shift_goto_selectDR (
            .values_tdi(jtag_pkg::INSTR_IDCODE),
            .values_tdo(values_shift_tdo),
            .nbr_values(jtag_pkg::IR_SIZE)
        );
        // Go from selectDR to shiftDR
        tms = 1'b0;
        repeat (2) @(negedge tck);
        // Start Shifting
        jtag_shift_goto_pause (
            .values_tdi({11{1'b0}}),
            .values_tdo(values_shift_tdo),
            .nbr_values(11)
        );
        if (values_shift_tdo[10:0] != IdentificationCode[10:0]) $display("Error in IDCODE[10:0]: got %B", values_shift_tdo[10:0]);
        tms = 1'b0;
        repeat (14) @(negedge tck);
        tms = 1'b1;
        @(negedge tck);
        tms = 1'b0;
        @(negedge tck);
        jtag_shift_goto_pause (
            .values_tdi({13{1'b0}}),
            .values_tdo(values_shift_tdo),
            .nbr_values(13)
        );
        if (values_shift_tdo[12:0] != IdentificationCode[23:11]) $display("Error in IDCODE[23:11]: got %B", values_shift_tdo[12:0]);
        tms = 1'b0;
        repeat (17) @(negedge tck);
        tms = 1'b1;
        @(negedge tck);
        tms = 1'b0;
        @(negedge tck);
        jtag_shift_goto_selectDR(
            .values_tdi({8{1'b0}}),
            .values_tdo(values_shift_tdo),
            .nbr_values(8)
        );
        if (values_shift_tdo[7:0] != IdentificationCode[31:24]) $display("Error in IDCODE[31:24]: got %B", values_shift_tdo[7:0]);
        $display("DONE\n");

        ///////////////////////////////////
        // Test CONFIG                   //
        // Continuous shifting, no pause //
        ///////////////////////////////////
        $display("///////////////////////////////////");
        $display("// Test CONFIG                   //");
        $display("// Continuous shifting, no pause //");
        $display("///////////////////////////////////");
        $display("WARNING: This test only make sure that the strobe signal is high after shifting a word. It does not verify that the circuit outputs a pulse.");
        jtag_goto_tlr();
        // Go to Shift IR
        tms = 1'b0;
        @(negedge tck);
        jtag_rti_goto_shiftIR();
        // Shifting IR
        jtag_shift_goto_selectDR (
            .values_tdi(jtag_pkg::INSTR_CONFIG),
            .values_tdo(values_shift_tdo),
            .nbr_values(jtag_pkg::IR_SIZE)
        );
        // Go from selectDR to shiftDR
        tms = 1'b0;
        repeat (2) @(negedge tck);

        // Testing loop
        for (int i = 0; i < NBR_TESTPOINTS; i++) begin
            /* verilator lint_off WIDTHTRUNC */
            values_shift_tdi = {(FrameBitsPerRow/31+1){$urandom}};
            /* verilator lint_on WIDTHTRUNC */

            jtag_shift (
                .values_tdi(values_shift_tdi),
                .values_tdo(values_shift_tdo),
                .nbr_values(FrameBitsPerRow)
            );
            if (bitstream_packet != values_shift_tdi[FrameBitsPerRow-1:0]) $display("Error in bitstream_packet:\nsent %B\ngot %B", values_shift_tdi[FrameBitsPerRow-1:0], bitstream_packet);
            if (bitstream_strobe != 1'b1) $display("Error in bitstream_strobe: got 0");
        end
        $display("DONE\n");

        /////////////////////////
        // Test CONFIG         //
        // Pause in the middle //
        /////////////////////////
        $display("/////////////////////////");
        $display("// Test CONFIG         //");
        $display("// Pause in the middle //");
        $display("/////////////////////////");
        $display("WARNING: This test only make sure that the strobe signal is high after shifting a word. It does not verify that the circuit outputs a pulse.");
        jtag_goto_tlr();
        // Go to Shift IR
        tms = 1'b0;
        @(negedge tck);
        jtag_rti_goto_shiftIR();
        // Shifting IR
        jtag_shift_goto_selectDR (
            .values_tdi(jtag_pkg::INSTR_CONFIG),
            .values_tdo(values_shift_tdo),
            .nbr_values(jtag_pkg::IR_SIZE)
        );
        // Go from selectDR to shiftDR
        tms = 1'b0;
        repeat (2) @(negedge tck);

        // Testing loop
        for (int i = 0; i < NBR_TESTPOINTS; i++) begin
            /* verilator lint_off WIDTHTRUNC */
            values_shift_tdi = {(FrameBitsPerRow/31+1){$urandom}};
            /* verilator lint_on WIDTHTRUNC */

            pause_bit = $urandom % (FrameBitsPerRow);
            pause_bit = (pause_bit == 0) ? pause_bit + 1 : pause_bit;

            // Before pause
            jtag_shift_goto_pause (
                .values_tdi(values_shift_tdi),
                .values_tdo(values_shift_tdo),
                .nbr_values(pause_bit)          // Only pause_bit bits
            );
            // After pause
            tms = 1'b0;
            repeat (20) @(negedge tck);
            tms = 1'b1;
            @(negedge tck);
            tms = 1'b0;
            @(negedge tck);
            jtag_shift (
                .values_tdi(values_shift_tdi >> pause_bit),
                .values_tdo(values_shift_tdo),
                .nbr_values(FrameBitsPerRow-pause_bit)
            );

            if (bitstream_packet != values_shift_tdi[FrameBitsPerRow-1:0]) $display("Error in bitstream_packet:\nsent %H\ngot %H", values_shift_tdi[FrameBitsPerRow-1:0], bitstream_packet);
            if (bitstream_strobe != 1'b1) $display("Error in bitstream_strobe: got 0");
        end
        $display("DONE\n");

        /////////////////
        // Test BYPASS //
        /////////////////
        $display("/////////////////");
        $display("// Test BYPASS //");
        $display("/////////////////");
        jtag_goto_tlr();
        // Go to Shift IR
        tms = 1'b0;
        @(negedge tck);
        jtag_rti_goto_shiftIR();

        // Shifting IR
        jtag_shift_goto_selectDR (
            .values_tdi(jtag_pkg::INSTR_BYPASS),
            .values_tdo(values_shift_tdo),
            .nbr_values(jtag_pkg::IR_SIZE)
        );

        // Go from selectDR to shiftDR
        tms = 1'b0;
        repeat (2) @(negedge tck);

        /* verilator lint_off WIDTHTRUNC */
        values_shift_tdi = {(MAX_SHIFT_NBR/31+1){$urandom}};
        pause_bit = $urandom % MAX_SHIFT_NBR;
        pause_bit = (pause_bit == 0) ? pause_bit + 1 : pause_bit;
        /* verilator lint_on WIDTHTRUNC */

        // Shift random bits at the tdi
        jtag_shift_goto_selectDR (
            .values_tdi(values_shift_tdi),
            .values_tdo(values_shift_tdo),
            .nbr_values(pause_bit)
        );

        // Verifying output
        if (values_shift_tdo[0] != 1'b0) $display("Error in first bit of tdo: Should be 1'b0");
        for (int i = 0; i < pause_bit-1; i++) begin
            if (values_shift_tdo[i+1] != {values_shift_tdi[i]}) $display("Error in shifted output:\nnumber of bits shifted: %d\ntdi vector: %B\ntdo vector: %B", pause_bit, values_shift_tdi, values_shift_tdo);
        end

        $display("DONE\n");

        ///////////////////////
        // Test unrecognized //
        ///////////////////////
        $display("///////////////////////");
        $display("// Test unrecognized //");
        $display("///////////////////////");
        jtag_goto_tlr();
        // Go to RTI
        tms = 1'b0;
        @(negedge tck);

        // Testing loop
        for (int i = 0; i < NBR_TESTPOINTS; i++) begin
            jtag_rti_goto_shiftIR();

            // Shifting IR
            jtag_shift_goto_selectDR (
                .values_tdi(
                    (  values_shift_tdi[jtag_pkg::IR_SIZE-1:0] == jtag_pkg::INSTR_SAMPLE
                    || values_shift_tdi[jtag_pkg::IR_SIZE-1:0] == jtag_pkg::INSTR_SAMPLE_PRELOAD
                    || values_shift_tdi[jtag_pkg::IR_SIZE-1:0] == jtag_pkg::INSTR_EXTEST
                    || values_shift_tdi[jtag_pkg::IR_SIZE-1:0] == jtag_pkg::INSTR_IDCODE
                    || values_shift_tdi[jtag_pkg::IR_SIZE-1:0] == jtag_pkg::INSTR_CONFIG
                    || values_shift_tdi[jtag_pkg::IR_SIZE-1:0] == jtag_pkg::INSTR_BYPASS)
                    ? 4'b1110
                    : values_shift_tdi[jtag_pkg::IR_SIZE-1:0]
                ),
                .values_tdo(values_shift_tdo),
                .nbr_values(jtag_pkg::IR_SIZE)
            );

            // Go from selectDR to shiftDR
            tms = 1'b0;
            repeat (2) @(negedge tck);

            /* verilator lint_off WIDTHTRUNC */
            values_shift_tdi = {(MAX_SHIFT_NBR/31+1){$urandom}};
            pause_bit = $urandom % MAX_SHIFT_NBR;
            pause_bit = (pause_bit == 0) ? pause_bit + 1 : pause_bit;
            /* verilator lint_on WIDTHTRUNC */

            // Shift random bits at the tdi
            jtag_shift_goto_runTestIdle (
                .values_tdi(values_shift_tdi),
                .values_tdo(values_shift_tdo),
                .nbr_values(pause_bit)
            );

            // Verifying output
            if (values_shift_tdo[0] != 1'b0) $display("Error in first bit of tdo: Should be 1'b0");
            for (int j = 0; j < pause_bit-1; j++) begin
                if (values_shift_tdo[j+1] != {values_shift_tdi[j]}) begin
                    $display("Error in shifted output:\nnumber of bits shifted: %d\ntdi vector: %B\ntdo vector: %B", pause_bit, values_shift_tdi, values_shift_tdo);
                    $fatal;
                end
            end
        end
        $display("DONE\n");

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
    localparam MAX_SHIFT_NBR = (NumberPin*3 > FrameBitsPerRow)
                               ? NumberPin*3
                               : FrameBitsPerRow;
    task automatic jtag_shift (
        input logic[MAX_SHIFT_NBR-1:0] values_tdi,
        output logic[MAX_SHIFT_NBR-1:0] values_tdo,
        input int nbr_values
    );
        for (int i = 0; i < nbr_values; i++) begin
            @(posedge tck);
            tdi = values_tdi[i];
            @(negedge tck);
            values_tdo[i] = tdo;
        end
    endtask

    // Shift up to 32 bits word -> Exit1DR/IR
    task automatic jtag_shift_goto_update (
        input logic[MAX_SHIFT_NBR-1:0] values_tdi,
        output logic[MAX_SHIFT_NBR-1:0] values_tdo,
        input int nbr_values
    );
        for (int i = 0; i < nbr_values; i++) begin
            @(posedge tck);
            tdi = values_tdi[i];
            if (i == nbr_values - 1) tms = 1'b1;
            @(negedge tck);
            values_tdo[i] = tdo;
        end
        @(negedge tck);
    endtask

    // Shift up to 32 bits word -> PauseDR/IR
    task automatic jtag_shift_goto_pause (
        input logic[MAX_SHIFT_NBR-1:0] values_tdi,
        output logic[MAX_SHIFT_NBR-1:0] values_tdo,
        input int nbr_values
    );
        for (int i = 0; i < nbr_values; i++) begin
            @(posedge tck);
            tdi = values_tdi[i];
            if (i == nbr_values - 1) tms = 1'b1;
            @(negedge tck);
            values_tdo[i] = tdo;
        end
        tms = 1'b0;
        @(negedge tck);
    endtask

    // Shift up to 32 bits word -> RunTestIdle
    task automatic jtag_shift_goto_runTestIdle (
        input logic[MAX_SHIFT_NBR-1:0] values_tdi,
        output logic[MAX_SHIFT_NBR-1:0] values_tdo,
        input int nbr_values
    );
        jtag_shift_goto_update (
            .values_tdi(values_tdi),
            .values_tdo(values_tdo),
            .nbr_values(nbr_values)
        );
        tms = 1'b0;
        @(negedge tck);
    endtask

    // Shift up to 32 bits word -> SelectDR
    task automatic jtag_shift_goto_selectDR (
        input logic[MAX_SHIFT_NBR-1:0] values_tdi,
        output logic[MAX_SHIFT_NBR-1:0] values_tdo,
        input int nbr_values
    );
        jtag_shift_goto_update (
            .values_tdi(values_tdi),
            .values_tdo(values_tdo),
            .nbr_values(nbr_values)
        );
        tms = 1'b1;
        @(negedge tck);
    endtask
    /* verilator lint_on UNDRIVEN */
endmodule;
