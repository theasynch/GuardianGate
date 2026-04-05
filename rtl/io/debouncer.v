// Multi-stage debouncer for physical button inputs
// Filters out noise and mechanical bounce

module debouncer #(
    parameter COUNT_MAX = 20'hFFFFF // Default ~10ms at 100MHz
) (
    input clk,
    input rst_n,
    input noisy_in,
    output reg clean_out
);

    reg [1:0] sync_reg;
    reg [19:0] counter;
    reg state;

    initial begin
        sync_reg = 2'b11;
        counter = 20'h0;
        state = 1'b1;
        clean_out = 1'b1;
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sync_reg <= 2'b11;
            counter <= 20'h0;
            state <= 1'b1;
            clean_out <= 1'b1;
        end else begin
            // Synchronize input
            sync_reg <= {sync_reg[0], noisy_in};

            // If input is stable and different from current state
            if (sync_reg[1] != state) begin
                if (counter == COUNT_MAX) begin
                    state <= sync_reg[1];
                    clean_out <= sync_reg[1];
                    counter <= 20'h0;
                end else begin
                    counter <= counter + 1'b1;
                end
            end else begin
                counter <= 20'h0;
            end
        end
    end

endmodule
