// A virtual sequence is a container to start multiple sequences on different sequencers in the environment.
// The best way to start and control different sequences would be from a virtual sequence.
// It becomes virtual because it is not associated with any particular data type.
class tb_virtual_seq extends uvm_sequence;
    `uvm_object_utils(tb_virtual_seq)

    function new(string name="tb_virtual_seq");
        super.new(name);
    endfunction

    uvm_sequencer#(seq_item)    sequencer;
    count_sequence              count_seq;
    all_bits_sequence           all_bits_seq;
    moving_bit_sequence         moving_bit_seq;

    task body();
        count_seq       = count_sequence::type_id::create("count_seq");
        all_bits_seq    = all_bits_sequence::type_id::create("all_bits_seq");
        moving_bit_seq  = moving_bit_sequence::type_id::create("moving_bit_seq");
        
        `uvm_info(get_name(), $sformatf("Lauching all_bits_seq (low/high)..."), UVM_NONE)
        all_bits_seq.value  = 0;
        repeat (20) begin
            all_bits_seq.start(sequencer);
            all_bits_seq.value  = ~all_bits_seq.value;
        end
        `uvm_info(get_name(), $sformatf("Lauching moving_bit_sequence..."), UVM_NONE)
        repeat (2) moving_bit_seq.start(sequencer);
        `uvm_info(get_name(), $sformatf("Lauching count_sequence..."), UVM_NONE)
        repeat (2) count_seq.start(sequencer);
    endtask

endclass