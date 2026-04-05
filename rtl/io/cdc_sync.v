// 2-Flop Synchronizer for CDC (Clock Domain Crossing)
// Prevents metastability for asynchronous external signals

module cdc_sync (
    input clk,
    input rst_n,
    input async_in,
    output sync_out
);

    reg [1:0] sync_reg;

    initial sync_reg = 2'b11;

    assign sync_out = sync_reg[1];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sync_reg <= 2'b11;
        end else begin
            sync_reg <= {sync_reg[0], async_in};
        end
    end

endmodule
