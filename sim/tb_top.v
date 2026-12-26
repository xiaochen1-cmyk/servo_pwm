`timescale 1ns / 1ps
module tb_top;
reg clk = 0;
reg rst_n = 0;
reg [1:0] sw = 2'b00;
wire pwm;
wire [3:0] led;
realtime t1, t2, t3;
real duty;
always @(*) duty = dut.u_pwm.high * 100.0 / 2000000.0;

top dut(.clk(clk), .rst_n(rst_n), .sw(sw), .pwm(pwm), .led(led));

always #5 clk = ~clk;

task do_xung;
begin
    @(posedge pwm);
    @(posedge pwm);
    t1 = $realtime;
    @(negedge pwm);
    t2 = $realtime;
    @(posedge pwm);
    t3 = $realtime;
    $display("sw = %b | led = %b | Ton = %0.4f ms | T = %0.3f ms", sw, led, (t2 - t1) / 1e6, (t3 - t1) / 1e6);
end
endtask

initial begin
    #100 rst_n = 1;
    sw = 2'b00; do_xung;
    sw = 2'b01; do_xung;
    sw = 2'b10; do_xung;
    sw = 2'b11; do_xung;
    $finish;
end
endmodule
