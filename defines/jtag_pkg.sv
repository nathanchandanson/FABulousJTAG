package jtag_pkg;
    typedef enum logic [1:0] {
        OP_NONE,
        //TEST_LOGIC_RESET,
        //RUN_TEST_IDLE,
        OP_CAPTURE,
        OP_SHIFT,
        OP_UPDATE
    } operation_t;

    typedef enum logic [1:0] {
        REG_NONE,
        REG_IR,
        REG_DR
    } register_t;
endpackage
