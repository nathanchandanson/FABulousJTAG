`timescale 1ps/1ps
/* verilator lint_off IMPORTSTAR */
import jtag_pkg::*;

logic tms_stimulus [] = '{
    // TC-01 : Five TMS=1 from TLR stays in TLR
    1, 1, 1, 1, 1,
    // TC-02 : TLR -> RTI
    0, 0, 0, 0,
    // TC-04 : Full DR scan, no pause  (TLR -> RTI -> ... -> RTI)
    // Shift 4 bits through DR
    0, 1, 0, 0, 0, 0, 0, 1, 1, 0,
    // TC-05 : Full IR scan, no pause  (TLR -> RTI -> ... -> RTI)
    // Shift 5 bits through IR
    0, 1, 1, 0, 0, 0, 0, 0, 0, 1, 1, 0,
    // TC-06 : DR scan with Pause-DR, then resume and complete
    0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 1, 1, 0,
    // TC-07 : IR scan with Pause-IR, then resume and complete
    0, 1, 1, 0, 0, 0, 1, 0, 0, 1, 0, 0, 1, 1, 0,
    // TC-08 : UpdateDR -> SelectDRScan re-entry (TMS=1 after Update)
    // Then go into IR path from there
    0, 1, 0, 0, 1, 1, 1, 1, 0, 1, 1, 0,
    // TC-09 : UpdateIR -> SelectDRScan re-entry (TMS=1 after UpdateIR)
    0, 1, 1, 0, 0, 1, 1, 1, 0, 0, 1, 1, 0,
    // TC-10 : SelectIRScan -> TLR via TMS=1 (the only path back to TLR without
    //         5x TMS=1 — SelectIR with TMS=1 goes directly to TLR)
    0, 1, 1, 1,
    // TC-11 : CaptureDR -> Exit1DR (skip shift via TMS=1 in Capture)
    0, 1, 0, 1, 1, 0,
    // TC-12 : CaptureIR -> Exit1IR (skip shift via TMS=1 in Capture)
    0, 1, 1, 0, 1, 1, 0,
    // TC-13 : Five TMS=1 from RTI returns to TLR
    0, 1, 1, 1, 1, 1,
    // TC-14 : Five TMS=1 from mid-ShiftDR returns to TLR
    0, 1, 0, 0, 1, 1, 1, 1, 1,
    // TC-15 : Five TMS=1 from PauseIR returns to TLR
    0, 1, 1, 0, 0, 1, 0, 1, 1, 1, 1, 1,
    // TC-16 : Back-to-back DR then IR scan without returning to RTI between them
    //         UpdateDR -> SelectDR -> SelectIR -> ... -> UpdateIR -> RTI
    0, 1, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 1, 1, 0,
    // TC-17 : Five TMS=1 to go to TLR and stay in TLR
    1, 1, 1, 1, 1,

    /////////////////////////////////////////////////
    // Testing of instruction register and decoder //
    /////////////////////////////////////////////////
    // SAMPLE
    0, 1, 1, 0,
    0, 0, 0, 0,
    1, 1,
    // IDCODE
    1, 1, 0,
    0, 0, 0, 0,
    1, 1,
    // SAMPLE_PRELOAD
    1, 1, 0,
    0, 0, 0, 0,
    1, 1,
    // CONFIG
    1, 1, 0,
    0, 0, 0, 0,
    1, 1,
    // EXTEST
    1, 1, 0,
    0, 0, 0, 0,
    1, 1,
    // BYPASS
    1, 1, 0,
    0, 0, 0, 0,
    1, 1,
    1, 1, 1, 1, 1
};

logic tdi_stimulus [] = '{
    // TC-01: Five TMS=1 in TLR — no shift activity
    0, 0, 0, 0, 0,
    // TC-02: TLR->RTI, hold RTI — no shift activity
    0, 0, 0, 0,
    // TC-04: Full DR scan
    0, 0, 0,
    0,          // ShiftDR bit0: TDI=TODO:
    1,          // ShiftDR bit1: TDI=
    0,          // ShiftDR bit2: TDI=
    1,          // ShiftDR bit3: TDI=
    0, 0, 0,
    // TC-05: Full IR scan
    //        IR captures '1 => BYPASS
    0, 0, 0, 0,
    1,          // ShiftIR bit0: TDI=1
    1,          // ShiftIR bit1: TDI=1
    1,          // ShiftIR bit2: TDI=1
    1,          // ShiftIR bit3: TDI=1
    1,          // ShiftIR bit4: TDI=1
    0, 0, 0,
    // TC-06: DR scan with Pause-DR
    0, 0, 0,
    1,          // ShiftDR bit0: TDI=TODO:
    0,          // ShiftDR bit1: TDI=
    0, 0, 0, 0, 0,
    1,          // ShiftDR bit2: TDI=
    0,          // ShiftDR bit3: TDI=
    0, 0, 0,
    // TC-07: IR scan with Pause-IR
    //        IR captures 4'b0000 => CONFIG
    0, 0, 0, 0,
    1,          // ShiftIR bit0: TDI=1
    0,          // ShiftIR bit1: TDI=0
    0, 0, 0, 0,
    1,          // ShiftIR bit2: TDI=1
    0,          // ShiftIR bit3: TDI=0
    0, 0, 0,
    // TC-08: UpdateDR re-entry, CaptureIR skip — 1-bit DR then 0-bit IR shift
    //        IR captures 4'b0001 => SAMPLE_PRELOAD
    0, 0, 0,
    1,          // ShiftDR bit0: TDI=TODO:
    0, 0, 0, 0, 0, 0, 0, 0,
    // TC-09: UpdateIR re-entry, 1-bit IR then 1-bit DR
    //        IR captures 4'b1000 => Not recognised : BYPASS
    0, 0, 0, 0,
    1,          // ShiftIR bit0: TDI=1
    0, 0, 0, 0,
    0,          // ShiftDR bit0: TDI=TODO:
    0, 0, 0,
    // TC-10: SelectIR->TLR direct path — no shift
    0, 0, 0, 0,
    // TC-11: CaptureDR skip shift — no shift
    0, 0, 0, 0, 0, 0,
    // TC-12: CaptureIR skip shift — no shift
    0, 0, 0, 0, 0, 0, 0,
    // TC-13: Five TMS=1 from RTI -> TLR — no shift
    0, 0, 0, 0, 0, 0,
    // TC-14: Five TMS=1 from mid-ShiftDR — 1 bit shifted then escape
    0, 0, 0, 0,
    1,          // ShiftDR bit0: TDI=TODO:
    0, 0, 0, 0,
    // TC-15: Five TMS=1 from PauseIR — 1-bit IR (BYPASS[0]=1) then escape
    //        IR captures 4'b0000 => SAMPLE
    0, 0, 0, 0, 0,
    0,          // ShiftIR bit0: TDI=0
    0, 0, 0, 0, 0, 0,
    // TC-16: Back-to-back DR+IR — NIBBLE_F (2 bits) then IDCODE (2 bits)
    //        IR captures 4'b0000 => SAMPLE
    0, 0, 0, 0,
    1,          // ShiftDR bit0: TDI=TODO:
    1,          // ShiftDR bit1: TDI=
    0, 0, 0, 0, 0,
    0,          // ShiftIR bit0: TDI=0
    0,          // ShiftIR bit1: TDI=0
    0, 0,
    // TC-17: Five TMS=1 -> TLR — no shift
    0, 0, 0, 0, 0,

    // Testing of instruction register and decoder
    // SAMPLE
    0, 0, 0, 0,
    0, 0, 0, 0,
    0, 0,
    // IDCODE
    0, 0, 0,
    1, 0, 0, 1,
    0, 0,
    // SAMPLE_PRELOAD
    0, 0, 0,
    1, 0, 0, 0,
    0, 0,
    // CONFIG
    0, 0, 0,
    1, 0, 1, 0,
    0, 0,
    // EXTEST
    0, 0, 0,
    0, 1, 1, 0,
    0, 0,
    // BYPASS
    0, 0, 0,
    1, 1, 1, 1,
    0, 0,
    0, 0, 0, 0, 0
};

jtag_pkg::operation_t op_expected [] = '{
    // TC-01 : Five TMS=1 from TLR stays in TLR
    OP_TEST_LOGIC_RESET, OP_TEST_LOGIC_RESET, OP_TEST_LOGIC_RESET, OP_TEST_LOGIC_RESET, OP_TEST_LOGIC_RESET,
    // TC-02 : TLR -> RTI
    OP_NONE, OP_NONE, OP_NONE, OP_NONE,
    // TC-04 : Full DR scan, no pause  (TLR -> RTI -> ... -> RTI)
    // Shift 4 bits through DR
    OP_NONE, OP_NONE, OP_CAPTURE, OP_SHIFT, OP_SHIFT, OP_SHIFT, OP_SHIFT, OP_NONE, OP_UPDATE, OP_NONE,
    // TC-05 : Full IR scan, no pause  (TLR -> RTI -> ... -> RTI)
    // Shift 5 bits through IR
    OP_NONE, OP_NONE, OP_NONE, OP_CAPTURE, OP_SHIFT, OP_SHIFT, OP_SHIFT, OP_SHIFT, OP_SHIFT, OP_NONE, OP_UPDATE, OP_NONE,
    // TC-06 : DR scan with Pause-DR, then resume and complete
    OP_NONE, OP_NONE, OP_CAPTURE, OP_SHIFT, OP_SHIFT, OP_NONE, OP_NONE, OP_NONE, OP_NONE, OP_NONE, OP_SHIFT, OP_SHIFT, OP_NONE, OP_UPDATE, OP_NONE,
    // TC-07 : IR scan with Pause-IR, then resume and complete
    OP_NONE, OP_NONE, OP_NONE, OP_CAPTURE, OP_SHIFT, OP_SHIFT, OP_NONE, OP_NONE, OP_NONE, OP_NONE, OP_SHIFT, OP_SHIFT, OP_NONE, OP_UPDATE, OP_NONE,
    // TC-08 : OP_UPDATE -> OP_NONE re-entry (TMS=1 after Update)
    // Then go into IR path from there
    OP_NONE, OP_NONE, OP_CAPTURE, OP_SHIFT, OP_NONE, OP_UPDATE, OP_NONE, OP_NONE, OP_CAPTURE, OP_NONE, OP_UPDATE, OP_NONE,
    // TC-09 : OP_UPDATE -> OP_NONE re-entry (TMS=1 after OP_UPDATE)
    OP_NONE, OP_NONE, OP_NONE, OP_CAPTURE, OP_SHIFT, OP_NONE, OP_UPDATE, OP_NONE, OP_CAPTURE, OP_SHIFT, OP_NONE, OP_UPDATE, OP_NONE,
    // TC-10 : OP_NONE -> TLR via TMS=1 (the only path back to TLR without
    //         5x TMS=1 — SelectIR with TMS=1 goes directly to TLR)
    OP_NONE, OP_NONE, OP_NONE, OP_TEST_LOGIC_RESET,
    // TC-11 : OP_CAPTURE -> OP_NONE (skip shift via TMS=1 in Capture)
    OP_NONE, OP_NONE, OP_CAPTURE, OP_NONE, OP_UPDATE, OP_NONE,
    // TC-12 : OP_CAPTURE -> OP_NONE (skip shift via TMS=1 in Capture)
    OP_NONE, OP_NONE, OP_NONE, OP_CAPTURE, OP_NONE, OP_UPDATE, OP_NONE,
    // TC-13 : Five TMS=1 from RTI returns to TLR
    OP_NONE, OP_NONE, OP_NONE, OP_TEST_LOGIC_RESET, OP_TEST_LOGIC_RESET, OP_TEST_LOGIC_RESET,
    // TC-14 : Five TMS=1 from mid-OP_SHIFT returns to TLR
    OP_NONE, OP_NONE, OP_CAPTURE, OP_SHIFT, OP_NONE, OP_UPDATE, OP_NONE, OP_NONE, OP_TEST_LOGIC_RESET,
    // TC-15 : Five TMS=1 from OP_NONE returns to TLR
    OP_NONE, OP_NONE, OP_NONE, OP_CAPTURE, OP_SHIFT, OP_NONE, OP_NONE, OP_NONE, OP_UPDATE, OP_NONE, OP_NONE, OP_TEST_LOGIC_RESET,
    // TC-16 : Back-to-back DR then IR scan without returning to RTI between them
    //         OP_UPDATE -> SelectDR -> SelectIR -> ... -> OP_UPDATE -> RTI
    OP_NONE, OP_NONE, OP_CAPTURE, OP_SHIFT, OP_SHIFT, OP_NONE, OP_UPDATE, OP_NONE, OP_NONE, OP_CAPTURE, OP_SHIFT, OP_SHIFT, OP_NONE, OP_UPDATE, OP_NONE,
    // TC-17 : Five TMS=1 to go to TLR and stay in TLR
    OP_NONE, OP_NONE, OP_TEST_LOGIC_RESET, OP_TEST_LOGIC_RESET, OP_TEST_LOGIC_RESET,

    /////////////////////////////////////////////////
    // Testing of instruction register and decoder //
    /////////////////////////////////////////////////
    // SAMPLE
    OP_NONE, OP_NONE, OP_NONE, OP_CAPTURE,
    OP_SHIFT, OP_SHIFT, OP_SHIFT, OP_SHIFT,
    OP_NONE, OP_UPDATE,
    // IDCODE
    OP_NONE, OP_NONE, OP_CAPTURE,
    OP_SHIFT, OP_SHIFT, OP_SHIFT, OP_SHIFT,
    OP_NONE, OP_UPDATE,
    // SAMPLE_PRELOAD
    OP_NONE, OP_NONE, OP_CAPTURE,
    OP_SHIFT, OP_SHIFT, OP_SHIFT, OP_SHIFT,
    OP_NONE, OP_UPDATE,
    // CONFIG
    OP_NONE, OP_NONE, OP_CAPTURE,
    OP_SHIFT, OP_SHIFT, OP_SHIFT, OP_SHIFT,
    OP_NONE, OP_UPDATE,
    // EXTEST
    OP_NONE, OP_NONE, OP_CAPTURE,
    OP_SHIFT, OP_SHIFT, OP_SHIFT, OP_SHIFT,
    OP_NONE, OP_UPDATE,
    // BYPASS
    OP_NONE, OP_NONE, OP_CAPTURE,
    OP_SHIFT, OP_SHIFT, OP_SHIFT, OP_SHIFT,
    OP_NONE, OP_UPDATE,
    OP_NONE, OP_NONE, OP_TEST_LOGIC_RESET, OP_TEST_LOGIC_RESET, OP_TEST_LOGIC_RESET

};

jtag_pkg::register_t reg_expected [] = '{
    // TC-01 : Five TMS=1 from TLR stays in TLR
    REG_NONE, REG_NONE, REG_NONE, REG_NONE, REG_NONE,
    // TC-02 : TLR -> RTI
    REG_NONE, REG_NONE, REG_NONE, REG_NONE,
    // TC-04 : Full DR scan, no pause  (TLR -> RTI -> ... -> RTI)
    // Shift 4 bits through DR
    REG_NONE, REG_DR, REG_DR, REG_DR, REG_DR, REG_DR, REG_DR, REG_DR, REG_DR, REG_NONE,
    // TC-05 : Full IR scan, no pause  (TLR -> RTI -> ... -> RTI)
    // Shift 5 bits through IR
    REG_NONE, REG_DR, REG_IR, REG_IR, REG_IR, REG_IR, REG_IR, REG_IR, REG_IR, REG_IR, REG_IR, REG_NONE,
    // TC-06 : DR scan with Pause-DR, then resume and complete
    REG_NONE, REG_DR, REG_DR, REG_DR, REG_DR, REG_DR, REG_DR, REG_DR, REG_DR, REG_DR, REG_DR, REG_DR, REG_DR, REG_DR, REG_NONE,
    // TC-07 : IR scan with Pause-IR, then resume and complete
    REG_NONE, REG_DR, REG_IR, REG_IR, REG_IR, REG_IR, REG_IR, REG_IR, REG_IR, REG_IR, REG_IR, REG_IR, REG_IR, REG_IR, REG_NONE,
    // TC-08 : REG_DR -> REG_DR re-entry (TMS=1 after Update)
    // Then go into IR path from there
    REG_NONE, REG_DR, REG_DR, REG_DR, REG_DR, REG_DR, REG_DR, REG_IR, REG_IR, REG_IR, REG_IR, REG_NONE,
    // TC-09 : REG_IR -> REG_DR re-entry (TMS=1 after REG_IR)
    REG_NONE, REG_DR, REG_IR, REG_IR, REG_IR, REG_IR, REG_IR, REG_DR, REG_DR, REG_DR, REG_DR, REG_DR, REG_NONE,
    // TC-10 : REG_IR -> TLR via TMS=1 (the only path back to TLR without
    //         5x TMS=1 — SelectIR with TMS=1 goes directly to TLR)
    REG_NONE, REG_DR, REG_IR, REG_NONE,
    // TC-11 : REG_DR -> REG_DR (skip shift via TMS=1 in Capture)
    REG_NONE, REG_DR, REG_DR, REG_DR, REG_DR, REG_NONE,
    // TC-12 : REG_IR -> REG_IR (skip shift via TMS=1 in Capture)
    REG_NONE, REG_DR, REG_IR, REG_IR, REG_IR, REG_IR, REG_NONE,
    // TC-13 : Five TMS=1 from RTI returns to TLR
    REG_NONE, REG_DR, REG_IR, REG_NONE, REG_NONE, REG_NONE,
    // TC-14 : Five TMS=1 from mid-REG_DR returns to TLR
    REG_NONE, REG_DR, REG_DR, REG_DR, REG_DR, REG_DR, REG_DR, REG_IR, REG_NONE,
    // TC-15 : Five TMS=1 from REG_IR returns to TLR
    REG_NONE, REG_DR, REG_IR, REG_IR, REG_IR, REG_IR, REG_IR, REG_IR, REG_IR, REG_DR, REG_IR, REG_NONE,
    // TC-16 : Back-to-back DR then IR scan without returning to RTI between them
    //         REG_DR -> SelectDR -> SelectIR -> ... -> REG_IR -> RTI
    REG_NONE, REG_DR, REG_DR, REG_DR, REG_DR, REG_DR, REG_DR, REG_DR, REG_IR, REG_IR, REG_IR, REG_IR, REG_IR, REG_IR, REG_NONE,
    // TC-17 : Five TMS=1 to go to TLR and stay in TLR
    REG_DR, REG_IR, REG_NONE, REG_NONE, REG_NONE,

    /////////////////////////////////////////////////
    // Testing of instruction register and decoder //
    /////////////////////////////////////////////////
    // SAMPLE
    REG_NONE, REG_DR, REG_IR, REG_IR,
    REG_IR, REG_IR, REG_IR, REG_IR,
    REG_IR, REG_IR,
    // IDCODE
    REG_DR, REG_IR, REG_IR,
    REG_IR, REG_IR, REG_IR, REG_IR,
    REG_IR, REG_IR,
    // SAMPLE_PRELOAD
    REG_DR, REG_IR, REG_IR,
    REG_IR, REG_IR, REG_IR, REG_IR,
    REG_IR, REG_IR,
    // CONFIG
    REG_DR, REG_IR, REG_IR,
    REG_IR, REG_IR, REG_IR, REG_IR,
    REG_IR, REG_IR,
    // EXTEST
    REG_DR, REG_IR, REG_IR,
    REG_IR, REG_IR, REG_IR, REG_IR,
    REG_IR, REG_IR,
    // BYPASS
    REG_DR, REG_IR, REG_IR,
    REG_IR, REG_IR, REG_IR, REG_IR,
    REG_IR, REG_IR,
    REG_DR, REG_IR, REG_NONE, REG_NONE, REG_NONE
};

// Test of the IR register and decoder
jtag_pkg::dr_t dr_expected [] = '{
    // TC-01 : Five TMS=1 from TLR stays in TLR
    DR_ID, DR_ID, DR_ID, DR_ID, DR_ID,
    // TC-02 : TLR -> RTI
    DR_ID, DR_ID, DR_ID, DR_ID,
    // TC-04 : Full DR scan, no pause  (TLR -> RTI -> ... -> RTI)
    // Shift 4 bits through DR
    DR_ID, DR_ID, DR_ID, DR_ID, DR_ID, DR_ID, DR_ID, DR_ID, DR_ID, DR_ID,
    // TC-05 : Full IR scan, no pause  (TLR -> RTI -> ... -> RTI)
    // Shift 5 bits through IR
    DR_ID, DR_ID, DR_ID, DR_ID, DR_ID, DR_ID, DR_ID, DR_ID, DR_ID, DR_ID, DR_BYPASS, DR_BYPASS,
    // TC-06 : DR scan with Pause-DR, then resume and complete
    DR_BYPASS, DR_BYPASS, DR_BYPASS, DR_BYPASS, DR_BYPASS, DR_BYPASS, DR_BYPASS, DR_BYPASS, DR_BYPASS, DR_BYPASS, DR_BYPASS, DR_BYPASS, DR_BYPASS, DR_BYPASS, DR_BYPASS,
    // TC-07 : IR scan with Pause-IR, then resume and complete
    DR_BYPASS, DR_BYPASS, DR_BYPASS, DR_BYPASS, DR_BYPASS, DR_BYPASS, DR_BYPASS, DR_BYPASS, DR_BYPASS, DR_BYPASS, DR_BYPASS, DR_BYPASS, DR_BYPASS, DR_CONFIG, DR_CONFIG,
    // TC-08 : OP_UPDATE -> OP_NONE re-entry (TMS=1 after Update)
    // Then go into IR path from there
    DR_CONFIG, DR_CONFIG, DR_CONFIG, DR_CONFIG, DR_CONFIG, DR_CONFIG, DR_CONFIG, DR_CONFIG, DR_CONFIG, DR_CONFIG, DR_BSR, DR_BSR,
    // TC-09 : OP_UPDATE -> OP_NONE re-entry (TMS=1 after OP_UPDATE)
    DR_BSR, DR_BSR, DR_BSR, DR_BSR, DR_BSR, DR_BSR, DR_BYPASS, DR_BYPASS, DR_BYPASS, DR_BYPASS, DR_BYPASS, DR_BYPASS, DR_BYPASS,
    // TC-10 : OP_NONE -> TLR via TMS=1 (the only path back to TLR without
    //         5x TMS=1 — SelectIR with TMS=1 goes directly to TLR)
    DR_BYPASS, DR_BYPASS, DR_BYPASS, DR_ID,
    // TC-11 : OP_CAPTURE -> OP_NONE (skip shift via TMS=1 in Capture)
    DR_ID, DR_ID, DR_ID, DR_ID, DR_ID, DR_ID,
    // TC-12 : OP_CAPTURE -> OP_NONE (skip shift via TMS=1 in Capture)
    DR_ID, DR_ID, DR_ID, DR_ID, DR_ID, DR_BSR, DR_BSR,
    // TC-13 : Five TMS=1 from RTI returns to TLR
    DR_BSR, DR_BSR, DR_BSR, DR_ID, DR_ID, DR_ID,
    // TC-14 : Five TMS=1 from mid-OP_SHIFT returns to TLR
    DR_ID, DR_ID, DR_ID, DR_ID, DR_ID, DR_ID, DR_ID, DR_ID, DR_ID,
    // TC-15 : Five TMS=1 from OP_NONE returns to TLR
    DR_ID, DR_ID, DR_ID, DR_ID, DR_ID, DR_ID, DR_ID, DR_ID,DR_BSR, DR_BSR, DR_BSR, DR_ID,
    // TC-16 : Back-to-back DR then IR scan without returning to RTI between them
    //         OP_UPDATE -> SelectDR -> SelectIR -> ... -> OP_UPDATE -> RTI
    DR_ID, DR_ID, DR_ID, DR_ID, DR_ID, DR_ID, DR_ID, DR_ID, DR_ID, DR_ID, DR_ID, DR_ID, DR_ID, DR_BSR, DR_BSR,
    // TC-17 : Five TMS=1 to go to TLR and stay in TLR
    DR_BSR, DR_BSR, DR_ID, DR_ID, DR_ID,

    /////////////////////////////////////////////////
    // Testing of instruction register and decoder //
    /////////////////////////////////////////////////
    // SAMPLE
    DR_ID, DR_ID, DR_ID, DR_ID,
    DR_ID, DR_ID, DR_ID, DR_ID,
    DR_ID, DR_BSR,
    // IDCODE
    DR_BSR, DR_BSR, DR_BSR,
    DR_BSR, DR_BSR, DR_BSR, DR_BSR,
    DR_BSR, DR_ID,
    // SAMPLE_PRELOAD
    DR_ID, DR_ID, DR_ID,
    DR_ID, DR_ID, DR_ID, DR_ID,
    DR_ID, DR_BSR,
    // CONFIG
    DR_BSR, DR_BSR, DR_BSR,
    DR_BSR, DR_BSR, DR_BSR, DR_BSR,
    DR_BSR, DR_CONFIG,
    // EXTEST
    DR_CONFIG, DR_CONFIG, DR_CONFIG,
    DR_CONFIG, DR_CONFIG, DR_CONFIG, DR_CONFIG,
    DR_CONFIG, DR_BSR,
    // BYPASS
    DR_BSR, DR_BSR, DR_BSR,
    DR_BSR, DR_BSR, DR_BSR, DR_BSR,
    DR_BSR, DR_BYPASS,
    DR_BYPASS, DR_BYPASS, DR_ID, DR_ID, DR_ID
};

// Test of the IR register and decoder
jtag_pkg::instr_t instr_expected [] = '{
    // TC-01 : Five TMS=1 from TLR stays in TLR
    INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE,
    // TC-02 : TLR -> RTI
    INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE,
    // TC-04 : Full DR scan, no pause  (TLR -> RTI -> ... -> RTI)
    // Shift 4 bits through DR
    INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE,
    // TC-05 : Full IR scan, no pause  (TLR -> RTI -> ... -> RTI)
    // Shift 5 bits through IR
    INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_BYPASS, INSTR_BYPASS,
    // TC-06 : DR scan with Pause-DR, then resume and complete
    INSTR_BYPASS, INSTR_BYPASS, INSTR_BYPASS, INSTR_BYPASS, INSTR_BYPASS, INSTR_BYPASS, INSTR_BYPASS, INSTR_BYPASS, INSTR_BYPASS, INSTR_BYPASS, INSTR_BYPASS, INSTR_BYPASS, INSTR_BYPASS, INSTR_BYPASS, INSTR_BYPASS,
    // TC-07 : IR scan with Pause-IR, then resume and complete
    INSTR_BYPASS, INSTR_BYPASS, INSTR_BYPASS, INSTR_BYPASS, INSTR_BYPASS, INSTR_BYPASS, INSTR_BYPASS, INSTR_BYPASS, INSTR_BYPASS, INSTR_BYPASS, INSTR_BYPASS, INSTR_BYPASS, INSTR_BYPASS, INSTR_CONFIG, INSTR_CONFIG,
    // TC-08 : OP_UPDATE -> OP_NONE re-entry (TMS=1 after Update)
    // Then go into IR path from there
    INSTR_CONFIG, INSTR_CONFIG, INSTR_CONFIG, INSTR_CONFIG, INSTR_CONFIG, INSTR_CONFIG, INSTR_CONFIG, INSTR_CONFIG, INSTR_CONFIG, INSTR_CONFIG, INSTR_SAMPLE_PRELOAD, INSTR_SAMPLE_PRELOAD,
    // TC-09 : OP_UPDATE -> OP_NONE re-entry (TMS=1 after OP_UPDATE)
    INSTR_SAMPLE_PRELOAD, INSTR_SAMPLE_PRELOAD, INSTR_SAMPLE_PRELOAD, INSTR_SAMPLE_PRELOAD, INSTR_SAMPLE_PRELOAD, INSTR_SAMPLE_PRELOAD, INSTR_BYPASS, INSTR_BYPASS, INSTR_BYPASS, INSTR_BYPASS, INSTR_BYPASS, INSTR_BYPASS, INSTR_BYPASS,
    // TC-10 : OP_NONE -> TLR via TMS=1 (the only path back to TLR without
    //         5x TMS=1 — SelectIR with TMS=1 goes directly to TLR)
    INSTR_BYPASS, INSTR_BYPASS, INSTR_BYPASS, INSTR_IDCODE,
    // TC-11 : OP_CAPTURE -> OP_NONE (skip shift via TMS=1 in Capture)
    INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE,
    // TC-12 : OP_CAPTURE -> OP_NONE (skip shift via TMS=1 in Capture)
    INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_SAMPLE_PRELOAD, INSTR_SAMPLE_PRELOAD,
    // TC-13 : Five TMS=1 from RTI returns to TLR
    INSTR_SAMPLE_PRELOAD, INSTR_SAMPLE_PRELOAD, INSTR_SAMPLE_PRELOAD, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE,
    // TC-14 : Five TMS=1 from mid-OP_SHIFT returns to TLR
    INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE,
    // TC-15 : Five TMS=1 from OP_NONE returns to TLR
    INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_SAMPLE, INSTR_SAMPLE, INSTR_SAMPLE, INSTR_IDCODE,
    // TC-16 : Back-to-back DR then IR scan without returning to RTI between them
    //         OP_UPDATE -> SelectDR -> SelectIR -> ... -> OP_UPDATE -> RTI
    INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_SAMPLE, INSTR_SAMPLE,
    // TC-17 : Five TMS=1 to go to TLR and stay in TLR
    INSTR_SAMPLE, INSTR_SAMPLE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE,

    /////////////////////////////////////////////////
    // Testing of instruction register and decoder //
    /////////////////////////////////////////////////
    // SAMPLE
    INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE,
    INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE,
    INSTR_IDCODE, INSTR_SAMPLE,
    // IDCODE
    INSTR_SAMPLE, INSTR_SAMPLE, INSTR_SAMPLE,
    INSTR_SAMPLE, INSTR_SAMPLE, INSTR_SAMPLE, INSTR_SAMPLE,
    INSTR_SAMPLE, INSTR_IDCODE,
    // SAMPLE_PRELOAD
    INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE,
    INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE,
    INSTR_IDCODE, INSTR_SAMPLE_PRELOAD,
    // CONFIG
    INSTR_SAMPLE_PRELOAD, INSTR_SAMPLE_PRELOAD, INSTR_SAMPLE_PRELOAD,
    INSTR_SAMPLE_PRELOAD, INSTR_SAMPLE_PRELOAD, INSTR_SAMPLE_PRELOAD, INSTR_SAMPLE_PRELOAD,
    INSTR_SAMPLE_PRELOAD, INSTR_CONFIG,
    // EXTEST
    INSTR_CONFIG, INSTR_CONFIG, INSTR_CONFIG,
    INSTR_CONFIG, INSTR_CONFIG, INSTR_CONFIG, INSTR_CONFIG,
    INSTR_CONFIG, INSTR_EXTEST,
    // BYPASS
    INSTR_EXTEST, INSTR_EXTEST, INSTR_EXTEST,
    INSTR_EXTEST, INSTR_EXTEST, INSTR_EXTEST, INSTR_EXTEST,
    INSTR_EXTEST, INSTR_BYPASS,
    INSTR_BYPASS, INSTR_BYPASS, INSTR_IDCODE, INSTR_IDCODE, INSTR_IDCODE
};
// // -----------------------------------------------------------------------------
// // Expected TDO
// // TDO is the LSB of the shift register, clocked out on each ShiftDR/ShiftIR.
// // During ShiftIR: TDO = ir_shift[0], which starts as the captured pattern
// //                 {3'b000, 2'b01} and shifts as TDI comes in.
// // During ShiftDR: TDO = dr_shift[0], bypass captures 0 so first bit is always 0.
// // All non-shift cycles: TDO = 0 (don't care — mask these in your checker).
// // -----------------------------------------------------------------------------
// logic tdo_expected [] = '{
//     // TC-01
//     0, 0, 0, 0, 0,
//     // TC-02
//     0, 0, 0, 0, 0,
//     // TC-04 DR: bypass captured 0, shifts out: 0,0,1,0 as NIBBLE_A shifts in
//     //   bit0: TDO=0 (captured 0)
//     //   bit1: TDO=0 (TDI=0 shifted in before)
//     //   bit2: TDO=1 (TDI=1 shifted in at bit1)
//     //   bit3: TDO=0 (TDI=0 shifted in at bit2)
//     0,
//     0,
//     0,
//     0,          // ShiftDR bit0 out = captured 0
//     0,          // ShiftDR bit1 out = TDI[bit0]=0
//     1,          // ShiftDR bit2 out = TDI[bit1]=1
//     0,          // ShiftDR bit3 out = TDI[bit2]=0
//     0,
//     0,
//     0,
//     // TC-05 IR: captured {000,01}, shifts out: 0,1,1,0,0 as IDCODE shifts in
//     //   bit0: TDO=cap[0]=0
//     //   bit1: TDO=cap[1]=1
//     //   bit2: TDO=TDI[bit0]=1  (IDCODE[0]=1 shifted in at bit0)
//     //   bit3: TDO=TDI[bit1]=1  (IDCODE[1]=1 shifted in at bit1)
//     //   bit4: TDO=TDI[bit2]=0  (IDCODE[2]=0 shifted in at bit2)
//     0,
//     0,
//     0,
//     0,
//     0,          // ShiftIR bit0 out = cap[0]=0
//     1,          // ShiftIR bit1 out = cap[1]=1
//     1,          // ShiftIR bit2 out = TDI[bit0]=1 (IDCODE[0])
//     0,          // ShiftIR bit3 out = TDI[bit1]=1 — wait, IDCODE[1]=1 shifted in
//     0,          // ShiftIR bit4 out = TDI[bit2]=0
//     0,
//     0,
//     0,
//     // TC-06 DR pause: NIBBLE_5 split, bypass captured 0
//     //   bit0: TDO=0 (captured)
//     //   bit1: TDO=TDI[bit0]=1
//     //   (pause)
//     //   bit2: TDO=TDI[bit1]=0
//     //   bit3: TDO=TDI[bit2]=1
//     0,
//     0,
//     0,
//     0,          // ShiftDR bit0 out = 0 (captured)
//     1,          // ShiftDR bit1 out = TDI[bit0]=1
//     0,
//     0,
//     0,
//     0,
//     0,
//     0,          // ShiftDR bit2 out = TDI[bit1]=0
//     1,          // ShiftDR bit3 out = TDI[bit2]=1
//     0,
//     0,
//     0,
//     // TC-07 IR pause: EXTEST (all zeros) split, captured {000,01}
//     //   bit0: TDO=cap[0]=0
//     //   bit1: TDO=cap[1]=1  — TMS=1 -> pause
//     //   bit2: TDO=TDI[bit0]=0 (EXTEST[0])
//     //   bit3: TDO=TDI[bit1]=0 (EXTEST[1])
//     0,
//     0,
//     0,
//     0,
//     0,          // ShiftIR bit0 out = cap[0]=0
//     0,          // ShiftIR bit1 out = cap[1]=1 — note: EXTEST shifts 0 in
//     0,
//     0,
//     0,
//     0,
//     0,          // ShiftIR bit2 out = TDI[bit0]=0
//     0,          // ShiftIR bit3 out = TDI[bit1]=0
//     0,
//     0,
//     0,
//     // TC-08: 1-bit DR then 0-bit IR — TDO=0 for the 1 DR bit (captured 0)
//     0, 0, 0,
//     0,          // ShiftDR bit0 out = 0 (captured)
//     0, 0, 0, 0, 0, 0, 0, 0,
//     // TC-09: 1-bit IR (cap[0]=0), 1-bit DR (captured 0)
//     0, 0, 0, 0,
//     0,          // ShiftIR bit0 out = cap[0]=0
//     0, 0, 0,
//     0,          // ShiftDR bit0 out = 0 (captured)
//     0, 0, 0,
//     // TC-10: no shift
//     0, 0, 0, 0,
//     // TC-11: no shift
//     0, 0, 0, 0, 0, 0,
//     // TC-12: no shift
//     0, 0, 0, 0, 0, 0, 0,
//     // TC-13: no shift
//     0, 0, 0, 0, 0, 0,
//     // TC-14: 1-bit DR out=0 (captured), then escape
//     0, 0, 0, 0,
//     0,          // ShiftDR bit0 out = 0 (captured)
//     0, 0, 0, 0,
//     // TC-15: 1-bit IR out=cap[0]=0, then escape
//     0, 0, 0, 0, 0,
//     0,          // ShiftIR bit0 out = cap[0]=0
//     0, 0, 0, 0, 0, 0,
//     // TC-16: 2-bit DR: out=0,1 (cap then TDI[0]=1)
//     //        2-bit IR: out=cap[0]=0, cap[1]=1
//     0, 0, 0, 0,
//     0,          // ShiftDR bit0 out = 0 (captured)
//     1,          // ShiftDR bit1 out = TDI[bit0]=1
//     0, 0, 0, 0, 0,
//     0,          // ShiftIR bit0 out = cap[0]=0
//     1,          // ShiftIR bit1 out = cap[1]=1
//     0, 0,
//     // TC-17: no shift
//     0, 0, 0, 0, 0
// };
// 
// 
// // -----------------------------------------------------------------------------
// // Checker mask — 1 means this cycle's TDO is meaningful and should be checked
// // Only assert during ShiftDR and ShiftIR states
// // -----------------------------------------------------------------------------
// logic tdo_valid [] = '{
//     // TC-01
//     0, 0, 0, 0, 0,
//     // TC-02
//     0, 0, 0, 0, 0,
//     // TC-04 DR: 4 shift bits
//     0, 0, 0,  1, 1, 1, 1,  0, 0, 0,
//     // TC-05 IR: 5 shift bits
//     0, 0, 0, 0,  1, 1, 1, 1, 1,  0, 0, 0,
//     // TC-06 DR: 4 shift bits split across pause
//     0, 0, 0,  1, 1,  0, 0, 0, 0, 0,  1, 1,  0, 0, 0,
//     // TC-07 IR: 4 shift bits split across pause
//     0, 0, 0, 0,  1, 1,  0, 0, 0, 0,  1, 1,  0, 0, 0,
//     // TC-08: 1 DR bit
//     0, 0, 0,  1,  0, 0, 0, 0, 0, 0, 0, 0,
//     // TC-09: 1 IR bit, 1 DR bit
//     0, 0, 0, 0,  1,  0, 0, 0,  1,  0, 0, 0,
//     // TC-10: no shift
//     0, 0, 0, 0,
//     // TC-11: no shift
//     0, 0, 0, 0, 0, 0,
//     // TC-12: no shift
//     0, 0, 0, 0, 0, 0, 0,
//     // TC-13: no shift
//     0, 0, 0, 0, 0, 0,
//     // TC-14: 1 DR bit
//     0, 0, 0, 0,  1,  0, 0, 0, 0,
//     // TC-15: 1 IR bit
//     0, 0, 0, 0, 0,  1,  0, 0, 0, 0, 0, 0,
//     // TC-16: 2 DR bits, 2 IR bits
//     0, 0, 0, 0,  1, 1,  0, 0, 0, 0, 0,  1, 1,  0, 0,
//     // TC-17: no shift
//     0, 0, 0, 0, 0
// };









///////////////////// BACKUP IN CASE SOME OPERATIONS GET THEIR OWN STATES
// jtag_pkg::operation_t op_expected [] = '{
//     // TC-01 : Five TMS=1 from TLR stays in TLR
//     OP_TEST_LOGIC_RESET, OP_TEST_LOGIC_RESET, OP_TEST_LOGIC_RESET, OP_TEST_LOGIC_RESET, OP_TEST_LOGIC_RESET,
//     // TC-02 : TLR -> RTI
//     {4{RunTestIdle}},
//     // TC-04 : Full DR scan, no pause  (TLR -> RTI -> ... -> RTI)
//     // Shift 4 bits through DR
//     RunTestIdle, SelectDRScan, OP_CAPTURE, OP_SHIFT, OP_SHIFT, OP_SHIFT, OP_SHIFT, Exit1DR, OP_UPDATE, RunTestIdle,
//     // TC-05 : Full IR scan, no pause  (TLR -> RTI -> ... -> RTI)
//     // Shift 5 bits through IR
//     RunTestIdle, SelectDRScan, SelectIRScan, OP_CAPTURE, OP_SHIFT, OP_SHIFT, OP_SHIFT, OP_SHIFT, OP_SHIFT, Exit1IR, OP_UPDATE, RunTestIdle,
//     // TC-06 : DR scan with Pause-DR, then resume and complete
//     RunTestIdle, SelectDRScan, OP_CAPTURE, OP_SHIFT, OP_SHIFT, Exit1DR, PauseDR, PauseDR, PauseDR, Exit2DR, OP_SHIFT, OP_SHIFT, Exit1DR, OP_UPDATE, RunTestIdle,
//     // TC-07 : IR scan with Pause-IR, then resume and complete
//     RunTestIdle, SelectDRScan, SelectIRScan, OP_CAPTURE, OP_SHIFT, OP_SHIFT, Exit1IR, PauseIR, PauseIR, Exit2IR, OP_SHIFT, OP_SHIFT, Exit1IR, OP_UPDATE, RunTestIdle,
//     // TC-08 : OP_UPDATE -> SelectDRScan re-entry (TMS=1 after Update)
//     // Then go into IR path from there
//     RunTestIdle, SelectDRScan, OP_CAPTURE, OP_SHIFT, Exit1DR, OP_UPDATE, SelectDRScan, SelectIRScan, OP_CAPTURE, Exit1IR, OP_UPDATE, RunTestIdle,
//     // TC-09 : OP_UPDATE -> SelectDRScan re-entry (TMS=1 after OP_UPDATE)
//     RunTestIdle, SelectDRScan, SelectIRScan, OP_CAPTURE, OP_SHIFT, Exit1IR, OP_UPDATE, SelectDRScan, OP_CAPTURE, OP_SHIFT, Exit1DR, OP_UPDATE, RunTestIdle,
//     // TC-10 : SelectIRScan -> TLR via TMS=1 (the only path back to TLR without
//     //         5x TMS=1 — SelectIR with TMS=1 goes directly to TLR)
//     RunTestIdle, SelectDRScan, SelectIRScan, OP_TEST_LOGIC_RESET,
//     // TC-11 : OP_CAPTURE -> Exit1DR (skip shift via TMS=1 in Capture)
//     RunTestIdle, SelectDRScan, OP_CAPTURE, Exit1DR, OP_UPDATE, RunTestIdle,
//     // TC-12 : OP_CAPTURE -> Exit1IR (skip shift via TMS=1 in Capture)
//     RunTestIdle, SelectDRScan, SelectIRScan, OP_CAPTURE, Exit1IR, OP_UPDATE, RunTestIdle,
//     // TC-13 : Five TMS=1 from RTI returns to TLR
//     RunTestIdle, SelectDRScan, SelectIRScan, OP_TEST_LOGIC_RESET, OP_TEST_LOGIC_RESET, OP_TEST_LOGIC_RESET,
//     // TC-14 : Five TMS=1 from mid-OP_SHIFT returns to TLR
//     RunTestIdle, SelectDRScan, OP_CAPTURE, OP_SHIFT, Exit1DR, OP_UPDATE, SelectDRScan, SelectIRScan, OP_TEST_LOGIC_RESET,
//     // TC-15 : Five TMS=1 from PauseIR returns to TLR
//     RunTestIdle, SelectDRScan, SelectIRScan, OP_CAPTURE, OP_SHIFT, Exit1IR, PauseIR, Exit2IR, OP_UPDATE, SelectDRScan, SelectIRScan, OP_TEST_LOGIC_RESET,
//     // TC-16 : Back-to-back DR then IR scan without returning to RTI between them
//     //         OP_UPDATE -> SelectDR -> SelectIR -> ... -> OP_UPDATE -> RTI
//     RunTestIdle, SelectDRScan, OP_CAPTURE, OP_SHIFT, OP_SHIFT, Exit1DR, OP_UPDATE, SelectDRScan, SelectIRScan, OP_CAPTURE, OP_SHIFT, OP_SHIFT, Exit1IR, OP_UPDATE, RunTestIdle
// };
