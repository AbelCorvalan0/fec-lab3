// A class called seq_item is defined to hold random input stimul.
// It also has variables to hold output status so that they can be compared easily in a scoreboard.
class seq_item extends uvm_sequence_item;

    bit                                                 input_valid                     ;
    byte unsigned                                       syndromes   [2*tb_pkg::CODE_T]  ;
    bit                                                 output_valid                    ;
    bit [(tb_pkg::CODE_T+1)*tb_pkg::NB_SYMBOL   -1:0]   lambda                          ;
    bit [tb_pkg::CODE_T*tb_pkg::NB_SYMBOL       -1:0]   omega                           ;

    // Use utility macros to implement standard functions
    // like print, copy, clone, etc
    `uvm_object_utils_begin(seq_item)
        `uvm_field_int          (input_valid    , UVM_DEFAULT | UVM_BIN )
        `uvm_field_sarray_int   (syndromes      , UVM_DEFAULT | UVM_HEX )
        `uvm_field_int          (output_valid   , UVM_DEFAULT | UVM_BIN )
        `uvm_field_int          (lambda         , UVM_DEFAULT | UVM_DEC )
        `uvm_field_int          (omega          , UVM_DEFAULT | UVM_DEC )
    `uvm_object_utils_end

    function new(string name = "seq_item");
        super.new(name);
    endfunction

endclass