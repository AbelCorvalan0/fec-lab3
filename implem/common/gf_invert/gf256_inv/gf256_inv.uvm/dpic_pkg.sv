package dpic_pkg;

    // class Encapsulate raw DPI-C declarations inside the interface block
    import "DPI-C" function void _create();
    import "DPI-C" function int _get_output(int element);
    import "DPI-C" function void _cleanup();

    class dut_model;

        // Public API methods exposed to the UVM Environment
        function new();
            _create();
        endfunction

        function int get_output(int element);
            return _get_output(element);
        endfunction

        function void destroy();
            _cleanup();
        endfunction
    endclass

endpackage
