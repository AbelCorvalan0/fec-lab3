`timescale 1ns/1ps

module tb_rs_encoder;

logic         i_clk;
logic         i_rst;
logic [223:0] i_msg;
logic [351:0] o_cw ;	

logic [351:0] expected_cw;

rs_encoder u_rs_encoder(
    .i_clk(i_clk),
    .i_rst(i_rst),
    .i_msg(i_msg),
    .o_cw (o_cw) 
);

initial begin
    i_clk = 0;
    forever #5 i_clk = ~i_clk;
end

initial begin

    i_msg = '0;
    i_rst =  1;

    // Reset
    repeat (2) @(negedge i_clk);
    i_rst = 0;

    @(negedge i_clk);

    //i_msg = 224'h00_01_02_03_04_05_06_07_08_09_0A_0B_0C_0D_0E_0F_10_11_12_13_14_15_16_17_18_19_1A_1B;
    i_msg = 224'h00_00_00_00_00_00_00_00_00_00_00_00_00_00_00_00_00_00_00_00_00_00_00_00_00_00_00_00;
    
    // Expected codeword
    expected_cw = 352'h0;

    // Process
    // 10
    repeat (2) @(negedge i_clk);

    #1;

    // Autochecking
    if (o_cw == expected_cw) begin
        $display("[PASS] RS Encoder output matches expected codeword");
    end
    else begin
        $display("[FAIL] RS Encoder output mismatch");
        $display("Expected: %h", expected_cw);
        $display("Received: %h", o_cw);
        $fatal;
    end

    $finish;

end

endmodule
