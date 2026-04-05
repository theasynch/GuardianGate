// GuardianGate Top-Level Wrapper
// Connects security FSM, IO conditioning, and peripherals

module guardian_top #(
    parameter KEY_LEN = 4,
    parameter [15:0] SECRET_KEY = 16'hA529,
    parameter LOCKOUT_DURATION = 32'd1_000_000_000, // 10s @ 100MHz
    parameter [19:0] DEBOUNCE_COUNT = 20'hFFFFF    // Default ~10ms @ 100MHz
) (
    input clk,
    input rst_n,           // Physical Reset Button
    input enter_n,         // Physical Enter Button (Active Low)
    input [3:0] digit_sw,  // Physical Switches
    output unlock_led,
    output lockout_led,
    output [6:0] seg_output,
    output solenoid_relay
);

    // Internal Signals
    wire sync_rst_n, clean_rst_n;
    wire sync_enter_n, clean_enter_n;
    wire enter_pulse;
    wire timer_trigger, timer_timeout;
    wire [1:0] tamper_cnt;
    wire fsm_unlock, fsm_lockout;

    // --- Input Conditioning ---

    // Synchronize Reset
    cdc_sync rst_sync (
        .clk(clk),
        .rst_n(1'b1), // Always enabled for reset chain
        .async_in(rst_n),
        .sync_out(sync_rst_n)
    );

    debouncer #(
        .COUNT_MAX(DEBOUNCE_COUNT)
    ) rst_deb (
        .clk(clk),
        .rst_n(1'b1),
        .noisy_in(sync_rst_n),
        .clean_out(clean_rst_n)
    );

    // Synchronize Enter
    cdc_sync enter_sync (
        .clk(clk),
        .rst_n(clean_rst_n),
        .async_in(enter_n),
        .sync_out(sync_enter_n)
    );

    debouncer #(
        .COUNT_MAX(DEBOUNCE_COUNT)
    ) enter_deb (
        .clk(clk),
        .rst_n(clean_rst_n),
        .noisy_in(sync_enter_n),
        .clean_out(clean_enter_n)
    );

    // Edge Detection for Enter Pulse (Falling edge since active low)
    reg clean_enter_q;
    always @(posedge clk or negedge clean_rst_n) begin
        if (!clean_rst_n) clean_enter_q <= 1'b1;
        else clean_enter_q <= clean_enter_n;
    end
    assign enter_pulse = (clean_enter_q && !clean_enter_n);

    // --- Control Path ---

    guardian_fsm #(
        .KEY_LEN(KEY_LEN),
        .SECRET_KEY(SECRET_KEY)
    ) fsm_inst (
        .clk(clk),
        .rst_n(clean_rst_n),
        .enter(enter_pulse),
        .digit_in(digit_sw),
        .timer_timeout(timer_timeout),
        .unlock(fsm_unlock),
        .lockout_active(fsm_lockout),
        .tamper_cnt_out(tamper_cnt),
        .timer_trigger(timer_trigger)
    );

    tamper_timer #(
        .LOCKOUT_DURATION(LOCKOUT_DURATION)
    ) timer_inst (
        .clk(clk),
        .rst_n(clean_rst_n),
        .trigger(timer_trigger),
        .timeout(timer_timeout)
    );

    // --- Output Layer ---

    seg_mux seg_inst (
        .clk(clk),
        .rst_n(clean_rst_n),
        .tamper_cnt(tamper_cnt),
        .lockout_active(fsm_lockout),
        .unlock(fsm_unlock),
        .seg_out(seg_output)
    );

    // Registered Outputs for Glitch-Free Operation
    reg out_unlock, out_lockout, out_solenoid;
    always @(posedge clk or negedge clean_rst_n) begin
        if (!clean_rst_n) begin
            out_unlock <= 1'b0;
            out_lockout <= 1'b0;
            out_solenoid <= 1'b0;
        end else begin
            out_unlock <= fsm_unlock;
            out_lockout <= fsm_lockout;
            out_solenoid <= fsm_unlock; // Solenoid mimics unlock
        end
    end

    assign unlock_led = out_unlock;
    assign lockout_led = out_lockout;
    assign solenoid_relay = out_solenoid;

endmodule
