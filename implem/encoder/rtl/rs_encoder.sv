`timescale 1ns/1ps

module rs_encoder (
	input  wire         i_clk,
	input  wire         i_rst,
	input  wire [223:0] i_msg,
	output wire [351:0] o_cw  	
);

logic [223:0] msg_d;

always_ff @(posedge i_clk) begin
	if (i_rst) begin
		msg_d <= '0;
	end
	else begin
		msg_d <= i_msg;
	end
end

`include "encoder_matrix.svh"

logic [223:0] row;
logic [127:0] parity;
logic [351:0] cw;
logic [351:0] cw_d;

always_comb begin
	parity = '0;
	
	for (int i = 0; i < 224; i++) begin
	
		row = {
			MATRIX[i][0] ,  MATRIX[i][1],
        	MATRIX[i][2] ,  MATRIX[i][3],
        	MATRIX[i][4] ,  MATRIX[i][5],
        	MATRIX[i][6] ,  MATRIX[i][7],
        	MATRIX[i][8] ,  MATRIX[i][9],
        	MATRIX[i][10], MATRIX[i][11],
        	MATRIX[i][12], MATRIX[i][13],
        	MATRIX[i][14], MATRIX[i][15]	
		};

		parity[i] = ^(row & msg_d);
	end
end

assign cw = {msg_d, parity};

always_ff @(posedge i_clk) begin
	if(i_rst) begin
		cw_d <= '0;
	end
	else begin
		cw_d <= cw;
	end
end

assign o_cw = cw_d;

endmodule
