interface dut_if#()
(
    input   logic   i_clock
);
    logic                                                   i_reset     ;
    logic                                                   i_valid     ;
    logic   [2*tb_pkg::CODE_T*tb_pkg::NB_SYMBOL     -1:0]   i_syn       ;
    logic                                                   o_valid     ;
    logic   [(tb_pkg::CODE_T+1)*tb_pkg::NB_SYMBOL   -1:0]   o_lambda    ;
    logic   [tb_pkg::CODE_T*tb_pkg::NB_SYMBOL       -1:0]   o_omega     ;

endinterface