// GuardianGate Security FSM
// Implements the logic for password validation and tamper lockout
// [FSM] SYSTEM BOOT - Security Controller Active

module guardian_fsm #(
    parameter KEY_LEN = 4,
    parameter [15:0] SECRET_KEY = 16'hA529, // 4-bit digits: A, 5, 2, 9
    parameter MAX_ATTEMPTS = 3
) (
    input clk,
    input rst_n,
    input enter,
    input [3:0] digit_in,
    input timer_timeout,
    output reg unlock,
    output reg lockout_active,
    output reg [1:0] tamper_cnt_out,
    output reg timer_trigger
);

    reg [3:0] current_state, next_state;
    reg [1:0] tamper_cnt;

    // Diagnostic Boot Log & Initialization
    initial begin
        $display("[FSM] SYSTEM BOOT - Security Controller Active");
        current_state = IDLE;
        tamper_cnt = 2'b00;
    end


    // State Encoding (Moore FSM)
    localparam IDLE        = 4'h0;
    localparam DIGIT_1     = 4'h1;
    localparam DIGIT_2     = 4'h2;
    localparam DIGIT_3     = 4'h3;
    localparam DIGIT_4     = 4'h4;
    localparam UNLOCKED    = 4'h5;
    localparam ERROR_CHECK = 4'h6;
    localparam LOCKOUT     = 4'h7;

    reg [3:0] current_state, next_state;
    reg [1:0] tamper_cnt;

    // State Transition Logic
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            current_state <= IDLE;
            tamper_cnt <= 2'b00;
        end else begin
            current_state <= next_state;
            if (current_state == ERROR_CHECK) begin
                tamper_cnt <= (tamper_cnt == MAX_ATTEMPTS - 1) ? 2'b00 : (tamper_cnt + 1'b1);
            end else if (current_state == LOCKOUT && timer_timeout) begin
                tamper_cnt <= 2'b00;
            end else if (current_state == UNLOCKED) begin
                tamper_cnt <= 2'b00;
            end
        end
    end

    // Debugging Logic
    always @(posedge clk) begin
        if (rst_n && (enter || current_state != next_state)) begin
            $display("[FSM] Time:%0t State:%h -> %h | Enter:%b | Digit:%h | TamperCnt:%0d", 
                      $time, current_state, next_state, enter, digit_in, tamper_cnt);
        end
    end

    // Next State Logic
    always @(*) begin
        next_state = current_state;
        case (current_state)
            IDLE: begin
                if (enter) begin
                    if (digit_in == SECRET_KEY[15:12]) next_state = DIGIT_2;
                    else next_state = ERROR_CHECK;
                end
            end
            DIGIT_2: begin
                if (enter) begin
                    if (digit_in == SECRET_KEY[11:8]) next_state = DIGIT_3;
                    else next_state = ERROR_CHECK;
                end
            end
            DIGIT_3: begin
                if (enter) begin
                    if (digit_in == SECRET_KEY[7:4]) next_state = DIGIT_4;
                    else next_state = ERROR_CHECK;
                end
            end
            DIGIT_4: begin
                if (enter) begin
                    if (digit_in == SECRET_KEY[3:0]) next_state = UNLOCKED;
                    else next_state = ERROR_CHECK;
                end
            end
            UNLOCKED: begin
                // Stays unlocked until reset
                next_state = UNLOCKED;
            end
            ERROR_CHECK: begin
                if (tamper_cnt == MAX_ATTEMPTS - 1) next_state = LOCKOUT;
                else next_state = IDLE;
            end
            LOCKOUT: begin
                if (timer_timeout) next_state = IDLE;
            end
            default: next_state = IDLE;
        endcase
    end

    // Output Logic (Moore)
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            unlock <= 1'b0;
            lockout_active <= 1'b0;
            timer_trigger <= 1'b0;
            tamper_cnt_out <= 2'b00;
        end else begin
            unlock <= (current_state == UNLOCKED);
            lockout_active <= (current_state == LOCKOUT);
            timer_trigger <= (current_state == ERROR_CHECK && tamper_cnt == MAX_ATTEMPTS - 1);
            tamper_cnt_out <= tamper_cnt;
        end
    end

endmodule
