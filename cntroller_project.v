`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/20/2025 11:19:01 AM
// Design Name: 
// Module Name: cntroller_project
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

//`timescale 1ns / 1ps
////////////////////////////////////////////////////////////////////////////////////
//// Company: 
//// Engineer: 
//// 
//// Create Date: 12/19/2025 03:09:39 PM
//// Design Name: 
//// Module Name: x_mas_but_solo
//// Project Name: 
//// Target Devices: 
//// Tool Versions: 
//// Description: 
//// 
//// Dependencies: 
//// 
//// Revision:
//// Revision 0.01 - File Created
//// Additional Comments:
//// 
////////////////////////////////////////////////////////////////////////////////////

//module LED_Control(
//    input clk, reset_p,
//    input [4:0] emotion_state,
//    input [3:0] Alchol_Stack,
//    output [15:0] led
//);
//    // Alchol_Stack 0 ~ 9단계
//    parameter   E_NOMAL = 5'b00_001;
//    parameter   E_HAPPY = 5'b00_010;
//    parameter   E_ANGRY = 5'b00_100;
//    parameter   E_SAD   = 5'b01_000;
//    parameter   E_DIZZY = 5'b10_000;

//    parameter L_OFF     = 5'b00_001;
//    parameter L_ON      = 5'b00_010;
//    parameter L_FLASH   = 5'b00_100;
//    // 0.1 ~ 1.0 초까지 0.1초 간격으로 모드
//    // 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0
//    parameter L_FADE    = 5'b01_000;
//    // duty 100 / 200 / 300 / 400 / 500 /600 ~ 1000
//    parameter L_SHIFT   = 5'b10_000;


    
//    x_mas_us_clk(clk, reset_p, )
//    x_mas_pwm(clk, reset_p, Alchol_Stack, pwm);

//    reg [9:0] PWM_DUTY;       // fade mode duty check

//    reg [9:0] On_Off_Count;   // flash mode time check

//    reg [4:0] STATE;    

//    reg [15:0]led_reg;

//    wire pwm;

//    assign pwm = PWM_DUTY;

//    // STATE 변경 + Alchol State 변경
//    always@(posedge clk, posedge reset_p)begin
//        if(reset_p) STATE <= L_OFF;
//        else begin
//            case(emotion_state)
//                E_NOMAL: begin
//                    STATE <= L_OFF;
//                end
//                E_HAPPY: begin
//                    STATE <= L_ON;
//                 end
//                E_ANGRY: begin
//                    STATE <= L_FLASH;
//                end
//                E_SAD  : begin
//                    STATE <= L_FADE;
//                 end 
//                E_DIZZY: begin
//                    STATE <= L_SHIFT;
//                end
//         endcase
//         case(Alchol_Stack)
//            4'd0 : begin
                
//            end
//            4'd1 : begin

//            end
//            4'd2 : begin

//            end
//            4'd3 : begin

//            end
//            4'd4 : begin

//            end
//            4'd5 : begin

//            end
//            4'd6 : begin

//            end
//            4'd7 : begin

//            end
//            4'd8 : begin

//            end
//            4'd9 : begin

//            end
//            default :

//         endcase
//        end
//    end
    
//    // STATE별 동작
//    always@(posedge clk, posedge reset)begin
//        if(reset_p)begin
//            led_reg = 16'h0000;
//        end

//        else begin
//            case(STATE)
//                L_OFF: begin
//                    led_reg = 16'h0000;
//                end
//                L_ON: begin
//                    led_reg = 16'hffff;
//                 end
//                L_FLASH: begin
//                    if()
//                end
//                L_FADE  : begin

//                    led_reg = {16{pwm}};    // 1bit > 16비트로 펌핑
//                end 
//                L_SHIFT: begin

//                end
//         endcase

//        end
    
//    end
    
//    assign led = led_reg;
//endmodule


//module x_mas_pwm(
//    input clk, reset_p,
//    input [9:0] duty, // 0~ 1023
//    output reg pwm
//);
//    parameter SYS_CLK_FREQ = 100_000_000;   //.100Mhz
//    parameter PWM_FREQ = 1_000;    // 1Khz
//    parameter DUTY_STEP = 1000;    // duty 1000이 max 
//    parameter temp = SYS_CLK_FREQ / (PWM_FREQ * DUTY_STEP) / 2 - 1;

//    integer cnt;

//    reg pwm_freqXstep;  // pwm용 내부 클럭

//    always@(posedge clk, posedge reset_p)begin
//        if(reset_p)begin
//            cnt = 0;
//            pwm_freqXstep = 0;
//        end
//        else begin
//            if(cnt >= temp)begin
//                cnt = 0;
//                pwm_freqXstep = ~ pwm_freqXstep
//            end
//            else cnt = cnt + 1;
//        end
//    end

//    wire pwm_freqXstep_pedge;
//    integer cnt_duty;
//    edge_detector_n ed(clk,reset_p, pwm_freqXstep, pwm_freqXstep_pedge);
//    always@(posedge clk, posedge reset_p)begin
//        if(reset_p)begin
//            cnt_duty = 0;
//            pwm = 0;
//        end
//        else if(pwm_freqXstep_pedge)begin
//            if(cnt_duty >= DUTY_STEP - 1) cnt_duty = 0;
//            else cnt_duty = cnt_duty + 1;
//            if(cnt_duty < duty) pwm = 1;
//            else pwm = 0;
//        end
//    end

//endmodule


//module edge_detector_n(
//    input clk, reset_p,
//    input cp,
//    output p_edge, n_edge); 

//    reg ff_cur, ff_old;

//    always @(negedge clk, posedge reset_p)begin
//        if(reset_p)begin
//            ff_cur <= 0;
//            ff_old <= 0;
//        end
//        else begin
//            ff_old = ff_cur;
//            ff_cur = cp;
//        end
//    end

//    assign p_edge = ({ff_cur, ff_old} == 2'b10) ? 1 : 0;
//    assign n_edge = ({ff_cur, ff_old} == 2'b01) ? 1 : 0;

//endmodule


//module x_mas_us_clk(
//    input clk, reset_p,
//    output reg clk_usec,
//    output clk_usec_nedge, clk_usec_pedge
//);

//    reg [5:0] cnt_sysclk;

//    always@(posedge clk, posedge reset_p)begin
//        if(reset_p)begin
//            cnt_sysclk = 0;
//            cnt_usec = 0;
//        end
//        else begin
//            if(cnt_sysclk >= 49)begin
//                cnt_sysclk = 0;
//                clk_usec = ~ clk_usec;
//            end
//            else cnt_sysclk =  cnt_sysclk + 1;
//        end
//    end

//    edge_detector_n ed(.clk(clk), .reset_p(reset_p), .cp(clk_usec),
//                       .p_edge(clk_usec_pedge), .n_edge(clk_usec_nedge)); 

//endmodule


//module x_mas_ms_clk(
//    input clk, reset_p,
//    output reg clk_msec,
//    output clk_msec_nedge, clk_msec_pedge
//);

//    reg [5:0] cnt_sysclk;

//    always@(posedge clk, posedge reset_p)begin
//        if(reset_p)begin
//            cnt_sysclk = 0;
//            cnt_msec = 0;
//        end
//        else begin
//            if(cnt_sysclk >= 49999)begin
//                cnt_sysclk = 0;
//                clk_msec = ~ clk_msec;
//            end
//            else cnt_sysclk =  cnt_sysclk + 1;
//        end
//    end

//    edge_detector_n ed(.clk(clk), .reset_p(reset_p), .cp(clk_msec),
//                       .p_edge(clk_msec_pedge), .n_edge(clk_msec_nedge)); 

//endmodule


/////////////////////////////////////////////////////



//module dot_matrix_main(
//    input clk,                // 100MHz
//    input reset_p,             // btnC
//    input [4:0] slide,         // 슬라이드 스위치 5개

//    // ROW (애노드)
//    output reg [7:0] row,

//    // COL (캐소드)
//    output reg [7:0] col
//);

//    /*--------------------------------------------------
//     1. 클럭 분주
//    --------------------------------------------------*/
//    reg [20:0] clk_count;
//    always @(posedge clk or posedge reset_p) begin
//        if (reset_p)
//            clk_count <= 0;
//        else
//            clk_count <= clk_count + 1;
//    end

//    wire scan_clk = clk_count[15]; // 약 3kHz

//    /*--------------------------------------------------
//     2. 행 스캔
//    --------------------------------------------------*/
//    reg [2:0] row_sel;
//    always @(posedge scan_clk or posedge reset_p) begin
//        if (reset_p)
//            row_sel <= 0;
//        else
//            row_sel <= row_sel + 1;
//    end

//    /*--------------------------------------------------
//     3. 슬라이드 스위치 one-hot 판별
//    --------------------------------------------------*/
//    wire one_hot =
//        (slide == 5'b00001) |
//        (slide == 5'b00010) |
//        (slide == 5'b00100) |
//        (slide == 5'b01000) |
//        (slide == 5'b10000);

//    /*--------------------------------------------------
//     4. 표정 패턴 정의
//    --------------------------------------------------*/
//    reg [7:0] pattern_val;

//    always @(*) begin
//        pattern_val = 8'b00000000; // 기본 OFF

//        if (one_hot) begin
//            case (slide)
//                // 😭 ㅠ 모양 (지금 만든 패턴)
//                5'b00001: begin
//                    case (row_sel)
//                        3'd0: pattern_val = 8'b00000000;
//                        3'd1: pattern_val = 8'b11111111;
//                        3'd2: pattern_val = 8'b11111111;
//                        3'd3: pattern_val = 8'b01100110;
//                        3'd4: pattern_val = 8'b01100110;
//                        3'd5: pattern_val = 8'b01100110;
//                        3'd6: pattern_val = 8'b01100110;
//                        3'd7: pattern_val = 8'b00000000;
//                    endcase
//                end

//                // 😐 표정 2
                
//                5'b00010: begin
//                    case (row_sel)
//                        3'd0: pattern_val = 8'b01111110;
//                        3'd1: pattern_val = 8'b01111110;
//                        3'd2: pattern_val = 8'b01100110;
//                        3'd3: pattern_val = 8'b01100110;
//                        3'd4: pattern_val = 8'b01100110;
//                        3'd5: pattern_val = 8'b01100110;
//                        3'd6: pattern_val = 8'b01111110;
//                        3'd7: pattern_val = 8'b01111110;
//                    endcase
//                end

//                // 😊 표정 3
//                5'b00100: begin
//                    case (row_sel)
//                        3'd0: pattern_val = 8'b00000000;
//                        3'd1: pattern_val = 8'b00000000;
//                        3'd2: pattern_val = 8'b00000000;
//                        3'd3: pattern_val = 8'b11111111;
//                        3'd4: pattern_val = 8'b11111111;
//                        3'd5: pattern_val = 8'b00000000;
//                        3'd6: pattern_val = 8'b00000000;
//                        3'd7: pattern_val = 8'b00000000;
//                    endcase
//                end

//                // 😮 표정 4
//                5'b01000: begin
//                    case (row_sel)
//                        3'd0: pattern_val = 8'b11000000;
//                        3'd1: pattern_val = 8'b11100000;
//                        3'd2: pattern_val = 8'b01110000;
//                        3'd3: pattern_val = 8'b00111000;
//                        3'd4: pattern_val = 8'b00011100;
//                        3'd5: pattern_val = 8'b00001110;
//                        3'd6: pattern_val = 8'b00000111;
//                        3'd7: pattern_val = 8'b00000011;
//                    endcase
//                end

//                // 😎 표정 5
//                5'b10000: begin
//                    case (row_sel)
//                        3'd0: pattern_val = 8'b01111000;
//                        3'd1: pattern_val = 8'b00111100;
//                        3'd2: pattern_val = 8'b00011110;
//                        3'd3: pattern_val = 8'b00001111;
//                        3'd4: pattern_val = 8'b00001111;
//                        3'd5: pattern_val = 8'b00011110;
//                        3'd6: pattern_val = 8'b00111100;
//                        3'd7: pattern_val = 8'b01111000;
//                    endcase
//                end
//            endcase
//        end
//    end

//    /*--------------------------------------------------
//     5. 출력 로직
//    --------------------------------------------------*/
//    always @(*) begin
//        row = 8'b00000000;
//        col = 8'b11111111;

//        row[row_sel] = 1'b1;      // 행 선택
//        col = ~pattern_val;       // LED ON = 0
//    end

//endmodule



///////////////////////////////////////////////////////////////////


module dot_matrix_top(
    input clk,
    input reset_p,
    input [4:0] slide,
    output [7:0] row,
    output [7:0] col
);

    dot_matrix dot_matrix_module(
        .clk(clk),
        .reset_p(reset_p),
        .slide(slide),
        .row(row),
        .col(col)
    );

endmodule


////////////////


module dot_matrix(
    input        clk,
    input        reset_p,
    input  [4:0] slide,      // 현재는 슬라이드 (1클럭 트리거용)
    output reg [7:0] row,
    output reg [7:0] col
);

    /*--------------------------------------------------
      0. slide → 1클럭 펄스 → emotion_state 저장
    --------------------------------------------------*/
    reg  [4:0] slide_d;
    wire [4:0] emotion_pulse;
    reg  [4:0] emotion_state;

    assign emotion_pulse = (~slide_d) & slide;   // 상승엣지 1클럭

    always @(posedge clk or posedge reset_p) begin
        if (reset_p) begin
            slide_d       <= 5'd0;
            emotion_state <= 5'd0;
        end else begin
            slide_d <= slide;
            if (emotion_pulse != 5'd0)
                emotion_state <= emotion_pulse; // 마지막 입력 표정 유지
        end
    end

    /*--------------------------------------------------
      1. 클럭 분주 + scan_tick
    --------------------------------------------------*/
    reg [16:0] clk_count;
    reg        clk_count_14_d;
    reg        scan_tick;

    always @(posedge clk or posedge reset_p) begin
        if (reset_p) begin                                  //리셋
            clk_count      <= 17'd0;
            clk_count_14_d <= 1'b0;
            scan_tick      <= 1'b0;
        end else begin
            clk_count <= clk_count + 1'b1;                  //clk_count = clk_count + 1 카운터 상승
            scan_tick <= clk_count[14] & ~clk_count_14_d;   //clk_count_[14] *2 = 1주기 , 반주기 
            clk_count_14_d <= clk_count[14];
        end
    end

    /*--------------------------------------------------
      2. 행 선택 (0~7)
    --------------------------------------------------*/
    reg [2:0] row_sel;

    always @(posedge clk or posedge reset_p) begin
        if (reset_p)
            row_sel <= 3'd0;
        else if (scan_tick)             //도트 매트릭스 세로 0 ~ 7까지 GND 위에서 순차적으로 반복
            row_sel <= row_sel + 3'd1;              
    end

    /*--------------------------------------------------
      3. 슬픔 애니메이션
    --------------------------------------------------*/
    reg [4:0]  sad_anim;        //sad_anim 애니메이션 출력 비트 시간 총 8프레임
    reg [16:0] sad_div;

    always @(posedge clk or posedge reset_p) begin  //리셋부분
        if (reset_p) begin
            sad_div  <= 17'd0;
            sad_anim <= 5'd0;
        end 
        else if (scan_tick && row_sel == 3'd7) begin    //도트매트랙스 세로 8 출력 한바퀴
            if (sad_anim == 5'd8)                       //애니메이션 최대 장면 MAX = 8, 최대 일경우 리셋
                sad_anim <= 5'd0;
            else if (sad_div == 17'd150) begin          //애니메이션 1프레임 출력 프레임 속도 , 숫자가 클수록 주기가 커짐
                sad_div  <= 17'd0;                      //sad_div 카운트 0
                sad_anim <= sad_anim + 5'd1;    
            end else
                sad_div <= sad_div + 17'd1;             //sad_div카운트 1식 증가 
        end
    end

    /*--------------------------------------------------
      4. 표정 패턴 생성 (※ 수정 금지 영역)
    --------------------------------------------------*/
    reg [7:0] pattern_val;

    always @(*) begin
        pattern_val = 8'b00000000;

        case (emotion_state)

            // 😭 슬픔
            5'b00001: begin
                case (row_sel)
                    3'd0: pattern_val = 8'b00000000;
                    3'd1: pattern_val = 8'b11111111;
                    3'd2: pattern_val = 8'b11111111;

                    3'd3: pattern_val = (sad_anim == 5'd0) ? 8'b00000000 :
                                        (sad_anim == 5'd1) ? 8'b01100000 :
                                        (sad_anim == 5'd2) ? 8'b01100000 :
                                        (sad_anim == 5'd3) ? 8'b00000000 :
                                        (sad_anim == 5'd4) ? 8'b00000000 :
                                        (sad_anim == 5'd5) ? 8'b00000000 :
                                        (sad_anim == 5'd6) ? 8'b00000000 :
                                        (sad_anim == 5'd7) ? 8'b00000000 :
                                        (sad_anim == 5'd8) ? 8'b00000000 : 8'b00000000;

                    3'd4: pattern_val = (sad_anim == 5'd0) ? 8'b00000000 :
                                        (sad_anim == 5'd1) ? 8'b00000000 :
                                        (sad_anim == 5'd2) ? 8'b01100000 :
                                        (sad_anim == 5'd3) ? 8'b01100000 :
                                        (sad_anim == 5'd4) ? 8'b00000000 :
                                        (sad_anim == 5'd5) ? 8'b00000000 :
                                        (sad_anim == 5'd6) ? 8'b00000000 :
                                        (sad_anim == 5'd7) ? 8'b00000000 :
                                        (sad_anim == 5'd8) ? 8'b00000000 : 8'b00000000;

                    3'd5: pattern_val = (sad_anim == 5'd0) ? 8'b00000000 :
                                        (sad_anim == 5'd1) ? 8'b00000000 :
                                        (sad_anim == 5'd2) ? 8'b00000000 :
                                        (sad_anim == 5'd3) ? 8'b01100000 :
                                        (sad_anim == 5'd4) ? 8'b01100000 :
                                        (sad_anim == 5'd5) ? 8'b00000000 :
                                        (sad_anim == 5'd6) ? 8'b00000000 :
                                        (sad_anim == 5'd7) ? 8'b00000000 :
                                        (sad_anim == 5'd8) ? 8'b00000000 : 8'b00000000;

                    3'd6: pattern_val = (sad_anim == 5'd0) ? 8'b00000000 :
                                        (sad_anim == 5'd1) ? 8'b00000000 :
                                        (sad_anim == 5'd2) ? 8'b00000000 :
                                        (sad_anim == 5'd3) ? 8'b00000000 :
                                        (sad_anim == 5'd4) ? 8'b01100000 :
                                        (sad_anim == 5'd5) ? 8'b01100000 :
                                        (sad_anim == 5'd6) ? 8'b00000000 :
                                        (sad_anim == 5'd7) ? 8'b00000000 :
                                        (sad_anim == 5'd8) ? 8'b00000000 : 8'b00000000;

                    3'd7: pattern_val = (sad_anim == 5'd0) ? 8'b00000000 :
                                        (sad_anim == 5'd1) ? 8'b00000000 :
                                        (sad_anim == 5'd2) ? 8'b00000000 :
                                        (sad_anim == 5'd3) ? 8'b00000000 :
                                        (sad_anim == 5'd4) ? 8'b00000000 :
                                        (sad_anim == 5'd5) ? 8'b01100000 :
                                        (sad_anim == 5'd6) ? 8'b01100000 :
                                        (sad_anim == 5'd7) ? 8'b00000000 :
                                        (sad_anim == 5'd8) ? 8'b00000000 : 8'b00000000;

                    default: pattern_val = 8'b00000000;
                endcase
            end

            // 😐 기본
            5'b00010: begin
                case (row_sel)
                    3'd0: pattern_val = 8'b01111110;
                    3'd1: pattern_val = 8'b01111110;
                    3'd2: pattern_val = 8'b01100110;
                    3'd3: pattern_val = 8'b01100110;
                    3'd4: pattern_val = 8'b01100110;
                    3'd5: pattern_val = 8'b01100110;
                    3'd6: pattern_val = 8'b01111110;
                    3'd7: pattern_val = 8'b01111110;
                endcase
            end

            // 😠 화남
            5'b00100: begin
                case (row_sel)
                    3'd0: pattern_val = 8'b11000000;
                    3'd1: pattern_val = 8'b11100000;
                    3'd2: pattern_val = 8'b01110000;
                    3'd3: pattern_val = 8'b00111000;
                    3'd4: pattern_val = 8'b00011100;
                    3'd5: pattern_val = 8'b00001110;
                    3'd6: pattern_val = 8'b00000111;
                    3'd7: pattern_val = 8'b00000011;
                endcase
            end

            // 😊 기쁨
            5'b01000: begin
                case (row_sel)
                    3'd0: pattern_val = 8'b01111000;
                    3'd1: pattern_val = 8'b00111100;
                    3'd2: pattern_val = 8'b00011110;
                    3'd3: pattern_val = 8'b00001111;
                    3'd4: pattern_val = 8'b00001111;
                    3'd5: pattern_val = 8'b00011110;
                    3'd6: pattern_val = 8'b00111100;
                    3'd7: pattern_val = 8'b01111000;
                endcase
            end

            // 😵 만취
            5'b10000: begin
                case (row_sel)
                    3'd0: pattern_val = 8'b11111110;
                    3'd1: pattern_val = 8'b10000010;
                    3'd2: pattern_val = 8'b10111010;
                    3'd3: pattern_val = 8'b10101010;
                    3'd4: pattern_val = 8'b10101010;
                    3'd5: pattern_val = 8'b10100010;
                    3'd6: pattern_val = 8'b10111110;
                    3'd7: pattern_val = 8'b10000000;
                endcase
            end

            default: pattern_val = 8'b00000000;
        endcase
    end

    /*--------------------------------------------------
      5. ROW / COL 출력
    --------------------------------------------------*/
    always @(*) begin
        row = (8'b00000001 << row_sel);
        col = ~pattern_val;
    end

endmodule

///////////////////////////////////////////////////////////////////////////

