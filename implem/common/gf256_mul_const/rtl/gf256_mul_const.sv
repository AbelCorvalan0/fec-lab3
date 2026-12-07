`timescale 1ns/1ps

module gf256_mul_const #(
	parameter   [7 : 0] C = 8'h02	
)(
	input  wire [7 : 0] i_a,
	output wire [7 : 0] o_p	
);

localparam PRIM = 8'h1D;

logic [7 : 0] shifted_a; 
logic [7 : 0] p_prev;

always_comb begin

        shifted_a = i_a  ; 	
 	p_prev    = 8'h00;

	for (int i = 0; i < 8; i++) begin
	
		if (C[i]) begin
			p_prev = p_prev ^ shifted_a;	
		end
		else begin 
			p_prev = p_prev;
		end
	
		if (shifted_a[7]) begin
			shifted_a = (shifted_a << 1) ^ PRIM;	
		end
		else begin
			shifted_a = (shifted_a << 1);
		end

	end

end	

assign o_p = p_prev;

endmodule
