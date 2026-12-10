// A class called seq_item is defined to hold random input stimul.
// It also has variables to hold output status so that they can be compared easily in a scoreboard.
class seq_item extends uvm_sequence_item;

    rand bit    [NB_SYMBOL  -1:0]   element         ;
    bit         [NB_SYMBOL  -1:0]   inverse = '0    ;

    // Use utility macros to implement standard functions
    // like print, copy, clone, etc
    `uvm_object_utils_begin(seq_item)
        `uvm_field_int(element  , UVM_DEFAULT | UVM_HEX )
        `uvm_field_int(inverse  , UVM_DEFAULT | UVM_HEX )
    `uvm_object_utils_end

    function new(string name = "seq_item");
        super.new(name);
    endfunction

endclass