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
    1, 1, 1, 1, 1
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
    REG_DR, REG_IR, REG_NONE, REG_NONE, REG_NONE
};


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
