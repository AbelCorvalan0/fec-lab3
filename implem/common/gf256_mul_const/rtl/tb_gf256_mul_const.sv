`timescale 1ns/1ps

module tb_gf256_mul_const;

    // Parámetro de multiplicación
    localparam [7:0] C = 8'h02;

    // Señales
    logic [7:0] i_a;
    wire  [7:0] o_p;

    // DUT
    gf256_mul_const #(
        .C(C)
    ) dut (
        .i_a(i_a),
        .o_p(o_p)
    );

    // Variables para el modelo de referencia
    logic [7:0] expected;
    logic [7:0] shifted_a;

    // Modelo de referencia GF(256)
    localparam [7:0] PRIM = 8'h1D;

    function automatic [7:0] gf256_mult(
        input [7:0] a,
        input [7:0] c
    );
        reg [7:0] temp;
        reg [7:0] result;
        integer i;
        begin
            temp   = a;
            result = 8'h00;

            for (i = 0; i < 8; i = i + 1) begin

                if (c[i])
                    result = result ^ temp;

                if (temp[7])
                    temp = (temp << 1) ^ PRIM;
                else
                    temp = temp << 1;

            end

            gf256_mult = result;
        end
    endfunction

    // Estímulos
    initial begin

        $display("--------------------------------------");
        $display(" Testbench GF256 Multiplicacion");
        $display(" C = %h", C);
        $display("--------------------------------------");

        for (int i = 0; i < 256; i++) begin

            i_a = i;

            #10;

            expected = gf256_mult(i_a, C);

            if (o_p !== expected) begin
                $display("[ERROR] A=%h | DUT=%h | REF=%h",
                          i_a, o_p, expected);
            end
            else begin
                $display("[OK] A=%h | P=%h",
                          i_a, o_p);
            end

        end

        $display("--------------------------------------");
        $display(" Simulacion finalizada");
        $display("--------------------------------------");

        $finish;

    end

endmodule
