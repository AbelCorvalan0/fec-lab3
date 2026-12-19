import dpic_pkg::*;

class known_errors_sequence extends uvm_sequence;
    `uvm_object_utils(known_errors_sequence)

    function new(string name="known_errors_sequence");
        super.new(name);
        model   = new();
    endfunction

    dut_model model;

    virtual task body();
        seq_item item = seq_item::type_id::create("item");

        start_item(item);
        model.get_syndromes(item.syndromes);
        item.input_valid    = 1;
        item.print();
        finish_item(item);
    endtask

    virtual task post_body();
        // Terminate Python runtime context cleanly
        model.destroy();
    endtask
endclass
