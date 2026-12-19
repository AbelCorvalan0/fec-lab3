`include "dut_if.sv"

module tb_top;
    // Used classes must be imported inside a package
    import uvm_pkg::*;
    import tb_pkg::*;
    
    // Complex testbenches will have multiple clocks and hence multiple clock
    // generator modules that will be instantiated elsewhere
    // For simple designs, it can be put into testbench top
    logic i_clock = 0;

    always #10 i_clock <= ~i_clock;

    // Instantiate the Interface and pass it to Design
    dut_if #()
    vif (
        .i_clock( i_clock )
    );

    key_equation_solver
    key_equation_solver_inst (
        .i_clk      ( vif.i_clock   ),
        .i_rst      ( vif.i_reset   ),
        .i_valid    ( vif.i_valid   ),
        .i_syn      ( vif.i_syn     ),
        .o_valid    ( vif.o_valid   ),
        .o_lambda   ( vif.o_lambda  ),
        .o_omega    ( vif.o_omega   )
    );

    initial begin
        uvm_config_db#(virtual dut_if)::set(null, "*", "vif", vif);
        run_test ("tb_test");
    end

    initial begin
        $dumpvars;
        $dumpfile("dump.vcd");
    end

endmodule