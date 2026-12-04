`timescale 1ns / 1ps

`define NB_SYMBOL   8
`define N_ELEMENTS  256

module gf256_inv#()
(
    output  logic   [`NB_SYMBOL -1:0]   o_inv   ,
    input   logic   [`NB_SYMBOL -1:0]   i_a     
);
    // LOCALPARAM/VARIABLES
    logic   [`NB_SYMBOL -1:0]   inverse_rom [0:`N_ELEMENTS-1]   ;

    `include "./inverse_rom.sv"

    // OUTPUT ASSIGNATION
    assign o_inv    = inverse_rom[i_a]  ;

endmodule
