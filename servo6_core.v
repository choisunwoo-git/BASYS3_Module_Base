`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Servo 6ch Core (NO UART, NO AXI)
// - Inputs: target angles (0.5deg units) 0..360
// - Slew limiter: tick 20ms, step 0.5deg, per-channel divider W
// - PWM: 20ms period, 0.6ms + angle_half*5us  (100MHz 기준: 5us=500clk)
// - Reset default: 90deg (angle_half=180)
//
// This module is meant to be instantiated inside AXI4-Lite slave template later.
// (slv_regX[8:0] -> tgtX_half, outputs -> top wrapper ports)
//////////////////////////////////////////////////////////////////////////////////

module servo6_core (
    input  wire       clk,
    input  wire       reset_p,     // active-high

    input  wire [8:0] tgt0_half,
    input  wire [8:0] tgt1_half,
    input  wire [8:0] tgt2_half,
    input  wire [8:0] tgt3_half,
    input  wire [8:0] tgt4_half,
    input  wire [8:0] tgt5_half,

    output wire       servo0_pwm,
    output wire       servo1_pwm,
    output wire       servo2_pwm,
    output wire       servo3_pwm,
    output wire       servo4_pwm,
    output wire       servo5_pwm,

    // (선택) 디버그/상태 확인용: 현재 각도(0.5deg)
    output wire [8:0] cur0_half,
    output wire [8:0] cur1_half,
    output wire [8:0] cur2_half,
    output wire [8:0] cur3_half,
    output wire [8:0] cur4_half,
    output wire [8:0] cur5_half
);

    wire rst = reset_p;

    // Slew limiter -> current angles
    servo_slew_limiter_6ch u_slew (
        .clk(clk),
        .rst(rst),
        .tgt0(tgt0_half), .tgt1(tgt1_half), .tgt2(tgt2_half),
        .tgt3(tgt3_half), .tgt4(tgt4_half), .tgt5(tgt5_half),
        .cur0(cur0_half), .cur1(cur1_half), .cur2(cur2_half),
        .cur3(cur3_half), .cur4(cur4_half), .cur5(cur5_half)
    );

    // PWM cores
    mg996_servo_motor_cntr_5us_cntr u_pwm0(.clk(clk), .rst(rst), .angle_half(cur0_half), .pwm_out(servo0_pwm));
    mg996_servo_motor_cntr_5us_cntr u_pwm1(.clk(clk), .rst(rst), .angle_half(cur1_half), .pwm_out(servo1_pwm));
    mg996_servo_motor_cntr_5us_cntr u_pwm2(.clk(clk), .rst(rst), .angle_half(cur2_half), .pwm_out(servo2_pwm));
    mg996_servo_motor_cntr_5us_cntr u_pwm3(.clk(clk), .rst(rst), .angle_half(cur3_half), .pwm_out(servo3_pwm));
    mg996_servo_motor_cntr_5us_cntr u_pwm4(.clk(clk), .rst(rst), .angle_half(cur4_half), .pwm_out(servo4_pwm));
    mg996_servo_motor_cntr_5us_cntr u_pwm5(.clk(clk), .rst(rst), .angle_half(cur5_half), .pwm_out(servo5_pwm));

endmodule


// ==========================================================
// 6채널 Slew limiter (20ms tick 기반, 0.5deg step)
// ==========================================================
module servo_slew_limiter_6ch #(
    parameter integer TICK_20MS = 2_000_000  // 100MHz 기준 20ms
)(
    input  wire       clk,
    input  wire       rst,

    input  wire [8:0] tgt0, tgt1, tgt2, tgt3, tgt4, tgt5,
    output reg  [8:0] cur0, cur1, cur2, cur3, cur4, cur5
);
    // 20ms tick
    reg [20:0] tick_cnt;
    wire tick_20ms = (tick_cnt == TICK_20MS-1);

    always @(posedge clk) begin
        if (rst) tick_cnt <= 0;
        else if (tick_20ms) tick_cnt <= 0;
        else tick_cnt <= tick_cnt + 1;
    end

    // 채널별 속도 (W가 클수록 느림): W=3이면 60ms마다 0.5deg 이동
    localparam integer W0 = 3;
    localparam integer W1 = 3;
    localparam integer W2 = 3;
    localparam integer W3 = 3;
    localparam integer W4 = 3;
    localparam integer W5 = 3;

    reg [2:0] div0, div1, div2, div3, div4, div5;

    function automatic [8:0] step_toward(input [8:0] cur, input [8:0] tgt);
        begin
            if (cur < tgt) step_toward = cur + 9'd1;
            else if (cur > tgt) step_toward = cur - 9'd1;
            else step_toward = cur;
        end
    endfunction

    always @(posedge clk) begin
        if (rst) begin
            // default 90deg => half=180
            cur0 <= 9'd180; cur1 <= 9'd180; cur2 <= 9'd180;
            cur3 <= 9'd180; cur4 <= 9'd180; cur5 <= 9'd180;

            div0 <= 0; div1 <= 0; div2 <= 0; div3 <= 0; div4 <= 0; div5 <= 0;
        end else if (tick_20ms) begin
            if (div0 == W0-1) begin div0 <= 0; cur0 <= step_toward(cur0, tgt0); end else div0 <= div0 + 1;
            if (div1 == W1-1) begin div1 <= 0; cur1 <= step_toward(cur1, tgt1); end else div1 <= div1 + 1;
            if (div2 == W2-1) begin div2 <= 0; cur2 <= step_toward(cur2, tgt2); end else div2 <= div2 + 1;
            if (div3 == W3-1) begin div3 <= 0; cur3 <= step_toward(cur3, tgt3); end else div3 <= div3 + 1;
            if (div4 == W4-1) begin div4 <= 0; cur4 <= step_toward(cur4, tgt4); end else div4 <= div4 + 1;
            if (div5 == W5-1) begin div5 <= 0; cur5 <= step_toward(cur5, tgt5); end else div5 <= div5 + 1;
        end
    end
endmodule


// ==========================================================
// MG996 PWM 코어
// pulse_width = 0.6ms + angle_half*5us
// - 100MHz 기준: 1clk=10ns, 5us=500clk, 0.6ms=60000clk
// ==========================================================
module mg996_servo_motor_cntr_5us_cntr (
    input  wire       clk,
    input  wire       rst,
    input  wire [8:0] angle_half,
    output reg        pwm_out
);
    reg  [20:0] counter;
    wire [20:0] pulse_width = 21'd60000 + (angle_half * 21'd500);

    always @(posedge clk) begin
        if (rst) begin
            counter <= 0;
            pwm_out <= 1'b0;
        end else begin
            if (counter >= 21'd1999999) counter <= 0;     // 20ms
            else counter <= counter + 1;
            pwm_out <= (counter < pulse_width);
        end
    end
endmodule
