module servo_pwm(
    input clk,
    input rst_n,
    input [1:0] sel,
    output reg pwm
);
reg [20:0] cnt;
reg [17:0] high;

always @(posedge clk) begin
    if (!rst_n) begin
        cnt  <= 0;
        high <= 50000;
        pwm  <= 0;
    end else begin
        if (cnt == 1999999) begin
            cnt <= 0;
            case (sel)
                2'b00: high <= 50000;
                2'b01: high <= 113333;
                2'b10: high <= 176666;
                2'b11: high <= 240000;
            endcase
        end else begin
            cnt <= cnt + 1;
        end
        pwm <= (cnt < high);
    end
end
endmodule
