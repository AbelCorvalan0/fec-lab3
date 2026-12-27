`timescale 1ns/1ps

module tb_gf256_mul;

    // Señales
    logic [7:0] i_a;
    logic [7:0] i_b;
    wire  [7:0] o_p;

    // DUT
    gf256_mul dut (
        .i_a(i_a),
        .i_b(i_b),
        .o_p(o_p)
    );

    // Polinomio primitivo completo: x^8 + x^4 + x^3 + x^2 + 1
    localparam logic [8:0] PRIM_POLY = 9'h11D;

    // Modelo de referencia: producto polinomial sin carry (15 bits)
    // seguido de reducción módulo PRIM_POLY. Usa un algoritmo distinto
    // al del DUT para que la comparación sea independiente.
    function automatic logic [7:0] gf256_mult_ref(
        input logic [7:0] a,
        input logic [7:0] b
    );
        logic [14:0] prod;
        prod = '0;

        for (int i = 0; i < 8; i++)
            if (b[i])
                prod ^= 15'(a) << i;

        for (int i = 14; i >= 8; i--)
            if (prod[i])
                prod ^= 15'(PRIM_POLY) << (i - 8);

        return prod[7:0];
    endfunction

    logic [7:0] expected;
    int         errors;

    // Estímulos: barrido exhaustivo de las 65536 combinaciones
    initial begin

        errors = 0;

        $display("--------------------------------------");
        $display(" Testbench GF256 Multiplicacion (a*b)");
        $display("--------------------------------------");

        for (int a = 0; a < 256; a++) begin
            for (int b = 0; b < 256; b++) begin

                i_a = a;
                i_b = b;

                #1;

                expected = gf256_mult_ref(i_a, i_b);

                if (o_p !== expected) begin
                    errors++;
                    if (errors <= 20)
                        $display("[ERROR] A=%h | B=%h | DUT=%h | REF=%h",
                                  i_a, i_b, o_p, expected);
                end

            end
        end

        // Chequeos puntuales conocidos (alpha = 02)
        i_a = 8'h80; i_b = 8'h02; #1;
        if (o_p !== 8'h1D) begin
            errors++;
            $display("[ERROR] 80*02 = %h, esperado 1D", o_p);
        end

        i_a = 8'h8E; i_b = 8'h02; #1;   // alpha^254 * alpha = alpha^255 = 1
        if (o_p !== 8'h01) begin
            errors++;
            $display("[ERROR] 8E*02 = %h, esperado 01", o_p);
        end

        $display("--------------------------------------");
        if (errors == 0)
            $display(" PASS: 65536 combinaciones correctas");
        else
            $display(" FAIL: %0d errores", errors);
        $display("--------------------------------------");

        $finish;

    end

endmodule
