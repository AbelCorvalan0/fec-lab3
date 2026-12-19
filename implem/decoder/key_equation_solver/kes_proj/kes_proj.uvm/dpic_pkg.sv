package dpic_pkg;

    // class Encapsulate raw DPI-C declarations inside the interface block
    import "DPI-C" function void _create();
    import "DPI-C" function void _get_syndromes(output byte unsigned syndromes[16]);
    import "DPI-C" function void _cleanup();

    class dut_model;

        // Public API methods exposed to the UVM Environment
        function new();
            _create();
        endfunction

        function void get_syndromes(output byte unsigned syndromes[16]);
            _get_syndromes(syndromes);
        endfunction

        function void destroy();
            _cleanup();
        endfunction
    endclass

endpackage
