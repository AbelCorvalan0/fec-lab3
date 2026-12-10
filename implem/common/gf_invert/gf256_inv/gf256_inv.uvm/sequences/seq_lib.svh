class count_sequence extends uvm_sequence;
    `uvm_object_utils(count_sequence)

    function new(string name="count_sequence");
        super.new(name);
    endfunction

    virtual task body();
        for (int i = 0; i < 2**NB_SYMBOL; i++) begin
            seq_item item = seq_item::type_id::create("item");

            start_item(item);
            item.element = i;
            finish_item(item);
        end
    endtask
endclass

class all_bits_sequence extends uvm_sequence;
    `uvm_object_utils(all_bits_sequence)

    function new(string name="all_bits_sequence");
        super.new(name);
    endfunction

    bit value = 0;

    virtual task body();
        seq_item item = seq_item::type_id::create("item");

        start_item(item);
        item.element = {NB_SYMBOL{value}};
        finish_item(item);
    endtask
endclass

class moving_bit_sequence extends uvm_sequence;
    `uvm_object_utils(moving_bit_sequence)

    function new(string name="moving_bit_sequence");
        super.new(name);
    endfunction

    virtual task body();
        for (int i = 0; i < NB_SYMBOL; i++) begin
            seq_item item = seq_item::type_id::create("item");

            start_item(item);
            item.element = 1;
            item.element <<= i;
            finish_item(item);
        end
    endtask
endclass
