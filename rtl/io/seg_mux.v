// 7-segment display driver for telemetry
// Displays current status: Attempt count, Lockout (L), Unlocked (U)

module seg_mux (
    input clk,
    input rst_n,
    input [1:0] tamper_cnt,
    input lockout_active,
    input unlock,
    output reg [6:0] seg_out // {a, b, c, d, e, f, g}
);

    // Segment encoding (Active LOW for common anode, but let's assume Active HIGH for simplicity)
    // a
    // f   b
    // g
    // e   c
    // d

    always @(*) begin
        if (unlock) begin
            // 'U'
            seg_out = 7'b0111110; // b, c, d, e, f
        end else if (lockout_active) begin
            // 'L'
            seg_out = 7'b0001110; // d, e, f
        end else begin
            case (tamper_cnt)
                2'b01: seg_out = 7'b0110000; // '1' (b, c)
                2'b10: seg_out = 7'b1101101; // '2' (a, b, g, e, d)
                2'b11: seg_out = 7'b1111001; // '3' (a, b, c, d, g)
                default: seg_out = 7'b0000001; // '-' (g)
            endcase
        end
    end

endmodule
