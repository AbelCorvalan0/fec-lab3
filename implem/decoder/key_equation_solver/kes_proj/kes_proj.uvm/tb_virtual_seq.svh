// A virtual sequence is a container to start multiple sequences on different sequencers in the environment.
// The best way to start and control different sequences would be from a virtual sequence.
// It becomes virtual because it is not associated with any particular data type.
class tb_virtual_seq extends uvm_sequence;
    `uvm_object_utils(tb_virtual_seq)

    function new(string name="tb_virtual_seq");
        super.new(name);
    endfunction

    uvm_sequencer#(seq_item)    sequencer;
    known_errors_sequence       known_errors_seq;

    task body();
        known_errors_seq    = known_errors_sequence::type_id::create("known_errors_seq");
        
        `uvm_info(get_name(), $sformatf("Lauching known_errors_sequence..."), UVM_NONE)
        known_errors_seq.start(sequencer);
    endtask

endclass