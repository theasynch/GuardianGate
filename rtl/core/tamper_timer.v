// Parameterized Lockout Timer
// Provides a 'timeout' signal after the specified lockout duration

module tamper_timer #(
    parameter LOCKOUT_DURATION = 32'd1_000_000_000 // 10s @ 100MHz
) (
    input clk,
    input rst_n,
    input trigger,
    output reg timeout
);

    reg [31:0] counter;
    reg running;

    initial begin
        counter = 32'h0;
        running = 1'b0;
        timeout = 1'b0;
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            counter <= 32'h0;
            running <= 1'b0;
            timeout <= 1'b0;
        end else if (trigger && !running) begin
            counter <= LOCKOUT_DURATION;
            running <= 1'b1;
            timeout <= 1'b0;
        end else if (running) begin
            if (counter == 32'h0) begin
                running <= 1'b0;
                timeout <= 1'b1;
            end else begin
                counter <= counter - 1'b1;
                timeout <= 1'b0;
            end
        end else begin
            timeout <= 1'b0;
        end
    end

endmodule
