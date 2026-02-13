`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Full copy-paste version (reset port unified to: reset_p)
// - UART receives "A:DDD,DDD,DDD,DDD,DDD,DDD\n"
// - Parser outputs target angles in 0.5deg units (0..360)
// - Slew limiter makes PWM follow targets smoothly
// - PWM output: 20ms period, 0.6ms + angle_half*5us
// - Reset default: 90deg (angle_half=180)
//////////////////////////////////////////////////////////////////////////////////

module top_servo6_uart (
    input  wire clk,
    input  wire reset_p,     // active-high
    input  wire uart_rx,     // PC->FPGA RX
    output wire servo0_pwm,
    output wire servo1_pwm,
    output wire servo2_pwm,
    output wire servo3_pwm,
    output wire servo4_pwm,
    output wire servo5_pwm
);

    wire rst = reset_p;

    // UART RX
    wire [7:0] rx_byte;
    wire rx_valid;

    uart_rx #(.CLKS_PER_BIT(868)) u_rx (
        .clk(clk),
        .rst(rst),
        .rx(uart_rx),
        .data(rx_byte),
        .valid(rx_valid)
    );

    // Parser -> target angles (0.5deg units)
    wire [8:0] a0,a1,a2,a3,a4,a5;
    wire frame_ok;

    servo_uart_parser_6ch u_parser (
        .clk(clk),
        .rst(rst),
        .rx_byte(rx_byte),
        .rx_valid(rx_valid),
        .ch0_half(a0),
        .ch1_half(a1),
        .ch2_half(a2),
        .ch3_half(a3),
        .ch4_half(a4),
        .ch5_half(a5),
        .frame_ok_pulse(frame_ok)
    );

    // Slew limiter -> current angles (0.5deg units)
    wire [8:0] c0,c1,c2,c3,c4,c5;
    servo_slew_limiter_6ch u_slew (
        .clk(clk),
        .rst(rst),
        .tgt0(a0), .tgt1(a1), .tgt2(a2), .tgt3(a3), .tgt4(a4), .tgt5(a5),
        .cur0(c0), .cur1(c1), .cur2(c2), .cur3(c3), .cur4(c4), .cur5(c5)
    );

    // PWM cores 6개 (current를 넣음)
    mg996_servo_motor_cntr_5us_cntr u_pwm0(.clk(clk), .angle_half(c0), .pwm_out(servo0_pwm));
    mg996_servo_motor_cntr_5us_cntr u_pwm1(.clk(clk), .angle_half(c1), .pwm_out(servo1_pwm));
    mg996_servo_motor_cntr_5us_cntr u_pwm2(.clk(clk), .angle_half(c2), .pwm_out(servo2_pwm));
    mg996_servo_motor_cntr_5us_cntr u_pwm3(.clk(clk), .angle_half(c3), .pwm_out(servo3_pwm));
    mg996_servo_motor_cntr_5us_cntr u_pwm4(.clk(clk), .angle_half(c4), .pwm_out(servo4_pwm));
    mg996_servo_motor_cntr_5us_cntr u_pwm5(.clk(clk), .angle_half(c5), .pwm_out(servo5_pwm));

endmodule


// ==========================================================
// 6채널 Slew limiter
// ==========================================================
module servo_slew_limiter_6ch #(
    parameter integer TICK_20MS = 2_000_000  // 100MHz 기준 20ms
)(
    input  wire       clk,
    input  wire       rst,

    input  wire [8:0] tgt0, tgt1, tgt2, tgt3, tgt4, tgt5,
    output reg  [8:0] cur0, cur1, cur2, cur3, cur4, cur5
);
    reg [20:0] tick_cnt;
    wire tick_20ms = (tick_cnt == TICK_20MS-1);

    always @(posedge clk) begin
        if (rst) tick_cnt <= 0;
        else if (tick_20ms) tick_cnt <= 0;
        else tick_cnt <= tick_cnt + 1;
    end

    localparam integer W0 = 3;
    localparam integer W1 = 3;
    localparam integer W2 = 3;
    localparam integer W3 = 3;
    localparam integer W4 = 3;
    localparam integer W5 = 3;

    reg [2:0] div0, div1, div2, div3, div4, div5;

    task automatic step_toward(
        input  [8:0] target,
        inout  [8:0] current
    );
    begin
        if (current < target) current = current + 9'd1;
        else if (current > target) current = current - 9'd1;
    end
    endtask

    always @(posedge clk) begin
        if (rst) begin
            cur0 <= 9'd180; cur1 <= 9'd180; cur2 <= 9'd180;
            cur3 <= 9'd180; cur4 <= 9'd180; cur5 <= 9'd180;

            div0 <= 0; div1 <= 0; div2 <= 0; div3 <= 0; div4 <= 0; div5 <= 0;
        end else if (tick_20ms) begin
            if (div0 == W0-1) begin div0 <= 0; step_toward(tgt0, cur0); end else div0 <= div0 + 1;
            if (div1 == W1-1) begin div1 <= 0; step_toward(tgt1, cur1); end else div1 <= div1 + 1;
            if (div2 == W2-1) begin div2 <= 0; step_toward(tgt2, cur2); end else div2 <= div2 + 1;
            if (div3 == W3-1) begin div3 <= 0; step_toward(tgt3, cur3); end else div3 <= div3 + 1;
            if (div4 == W4-1) begin div4 <= 0; step_toward(tgt4, cur4); end else div4 <= div4 + 1;
            if (div5 == W5-1) begin div5 <= 0; step_toward(tgt5, cur5); end else div5 <= div5 + 1;
        end
    end
endmodule


// ==========================================================
// UART 프레임 파서 (6채널)
// 프레임:  A:DDD,DDD,DDD,DDD,DDD,DDD\n
// ==========================================================
module servo_uart_parser_6ch (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] rx_byte,
    input  wire       rx_valid,
    output reg  [8:0] ch0_half,
    output reg  [8:0] ch1_half,
    output reg  [8:0] ch2_half,
    output reg  [8:0] ch3_half,
    output reg  [8:0] ch4_half,
    output reg  [8:0] ch5_half,
    output reg        frame_ok_pulse
);
    // 0~4만 버퍼 (5는 즉시 커밋)
    reg [8:0] buf_half [0:4];

    localparam [2:0]
        P_WAIT_A   = 3'd0,
        P_WAIT_COL = 3'd1,
        P_D1       = 3'd2,
        P_D2       = 3'd3,
        P_D3       = 3'd4,
        P_WAIT_SEP = 3'd5;

    reg [2:0] st;
    reg [2:0] idx;
    reg [3:0] d1, d2, d3;

    // ✅ FIX: always 블록 안에서 선언하지 말고, 여기서 선언
    reg [8:0] half_now;

    function automatic is_digit(input [7:0] c);
        is_digit = (c >= "0" && c <= "9");
    endfunction

    function automatic [3:0] to_digit(input [7:0] c);
        to_digit = c - "0";
    endfunction

    function automatic [8:0] clamp_deg_to_half(
        input [3:0] fd1, input [3:0] fd2, input [3:0] fd3
    );
        reg [8:0] deg_now;
        begin
            deg_now = (fd1*9'd100) + (fd2*9'd10) + fd3;
            if (deg_now > 9'd180) deg_now = 9'd180;
            clamp_deg_to_half = (deg_now << 1);
        end
    endfunction

    integer i;

    always @(posedge clk) begin
        if (rst) begin
            st <= P_WAIT_A;
            idx <= 0;
            d1 <= 0; d2 <= 0; d3 <= 0;
            half_now <= 9'd180;

            ch0_half <= 9'd180; ch1_half <= 9'd180; ch2_half <= 9'd180;
            ch3_half <= 9'd180; ch4_half <= 9'd180; ch5_half <= 9'd180;

            frame_ok_pulse <= 1'b0;
            for (i=0;i<5;i=i+1) buf_half[i] <= 9'd180;
        end else begin
            frame_ok_pulse <= 1'b0;

            if (rx_valid) begin
                case (st)
                    P_WAIT_A: begin
                        if (rx_byte == "A") begin
                            idx <= 0;
                            st <= P_WAIT_COL;
                        end
                    end

                    P_WAIT_COL: begin
                        if (rx_byte == ":") st <= P_D1;
                        else st <= P_WAIT_A;
                    end

                    P_D1: begin
                        if (is_digit(rx_byte)) begin
                            d1 <= to_digit(rx_byte);
                            st <= P_D2;
                        end else st <= P_WAIT_A;
                    end

                    P_D2: begin
                        if (is_digit(rx_byte)) begin
                            d2 <= to_digit(rx_byte);
                            st <= P_D3;
                        end else st <= P_WAIT_A;
                    end

                    P_D3: begin
                        if (is_digit(rx_byte)) begin
                            d3 <= to_digit(rx_byte);
                            st <= P_WAIT_SEP;
                        end else st <= P_WAIT_A;
                    end

                    P_WAIT_SEP: begin
                        if ((idx < 3'd5 && rx_byte == ",") || (idx == 3'd5 && rx_byte == 8'h0A)) begin
                            // half 계산
                            half_now <= clamp_deg_to_half(d1,d2,d3);

                            if (idx < 3'd5) begin
                                // 0~4는 버퍼 저장
                                buf_half[idx] <= clamp_deg_to_half(d1,d2,d3);
                                idx <= idx + 1;
                                st <= P_D1;
                            end else begin
                                // 마지막 채널: 즉시 커밋
                                ch0_half <= buf_half[0];
                                ch1_half <= buf_half[1];
                                ch2_half <= buf_half[2];
                                ch3_half <= buf_half[3];
                                ch4_half <= buf_half[4];
                                ch5_half <= clamp_deg_to_half(d1,d2,d3);

                                frame_ok_pulse <= 1'b1;
                                st <= P_WAIT_A;
                            end
                        end else begin
                            st <= P_WAIT_A;
                        end
                    end

                    default: st <= P_WAIT_A;
                endcase
            end
        end
    end
endmodule


// ==========================================================
// MG996 PWM 코어
// pulse_width = 0.6ms + angle_half*5us
// ==========================================================
module mg996_servo_motor_cntr_5us_cntr (
    input  wire clk,
    input  wire [8:0] angle_half,
    output reg  pwm_out
);
    reg [20:0] counter;
    wire [19:0] pulse_width = 20'd60000 + (angle_half * 20'd500);

    always @(posedge clk) begin
        if (counter >= 21'd1999999) counter <= 0;
        else counter <= counter + 1;
        pwm_out <= (counter < pulse_width);
    end
endmodule


// ==========================================================
// UART RX (8N1)
// ==========================================================
module uart_rx #(
    parameter integer CLKS_PER_BIT = 868
)(
    input  wire       clk,
    input  wire       rst,
    input  wire       rx,
    output reg  [7:0] data,
    output reg        valid
);
    localparam [2:0]
        S_IDLE  = 3'd0,
        S_START = 3'd1,
        S_DATA  = 3'd2,
        S_STOP  = 3'd3,
        S_DONE  = 3'd4;

    reg [2:0] state;
    reg [$clog2(CLKS_PER_BIT+1)-1:0] clk_cnt;
    reg [2:0] bit_idx;
    reg [7:0] data_r;

    always @(posedge clk) begin
        if (rst) begin
            state   <= S_IDLE;
            clk_cnt <= 0;
            bit_idx <= 0;
            data_r  <= 8'd0;
            data    <= 8'd0;
            valid   <= 1'b0;
        end else begin
            valid <= 1'b0;

            case (state)
                S_IDLE: begin
                    clk_cnt <= 0;
                    bit_idx <= 0;
                    if (rx == 1'b0) state <= S_START;
                end

                S_START: begin
                    if (clk_cnt == (CLKS_PER_BIT/2)) begin
                        if (rx == 1'b0) begin
                            clk_cnt <= 0;
                            state <= S_DATA;
                        end else begin
                            state <= S_IDLE;
                        end
                    end else clk_cnt <= clk_cnt + 1;
                end

                S_DATA: begin
                    if (clk_cnt == CLKS_PER_BIT-1) begin
                        clk_cnt <= 0;
                        data_r[bit_idx] <= rx;
                        if (bit_idx == 3'd7) begin
                            bit_idx <= 0;
                            state <= S_STOP;
                        end else bit_idx <= bit_idx + 1;
                    end else clk_cnt <= clk_cnt + 1;
                end

                S_STOP: begin
                    if (clk_cnt == CLKS_PER_BIT-1) begin
                        clk_cnt <= 0;
                        data <= data_r;
                        valid <= 1'b1;
                        state <= S_DONE;
                    end else clk_cnt <= clk_cnt + 1;
                end

                S_DONE: state <= S_IDLE;

                default: state <= S_IDLE;
            endcase
        end
    end
endmodule
