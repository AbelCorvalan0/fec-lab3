`timescale 1ns/1ps

module rs_encoder #(
	input  wire         i_clk,
	input  wire         i_rst,
	input  wire [223:0] i_msg,
	output wire [351:0] o_cw	
)(

logic [223:0] msg_d;

always_ff @(posedge i_clk) begin
	if (i_rst) begin
		msg_d <= '0;
	end
	else begin
		msg_d <= i_msg;
	end
end



);
endmodule
