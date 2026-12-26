module top(
    input clk,
    input rst_n,
    input [1:0] sw,
    output pwm,
    output reg [3:0] led
);
servo_pwm u_pwm(.clk(clk), .rst_n(rst_n), .sel(sw), .pwm(pwm));

always @(*) begin
    case (sw)
        2'b00: led = 4'b0001;
        2'b01: led = 4'b0010;
        2'b10: led = 4'b0100;
        2'b11: led = 4'b1000;
    endcase
end
endmodule