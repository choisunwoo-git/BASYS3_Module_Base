`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/04/2025 09:15:50 AM
// Design Name: 
// Module Name: test_top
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

//module mux_4_1(
//    input [3:0] d, 
//    input [1:0] s,
//    output f );
    
//    assign f = d[s];
    
//endmodule

///////////////////////////////////////
//module demux_1_4(
//    input d,
//    input [1:0] s,
//    output [3:0]f
//);

//  assign f = (s == 2'b00) ? {3'b000, d} :
//             (s == 2'b01) ? {2'b00, d, 1'b0} :
//             (s == 2'b10) ? {1'b0, d, 2'b00} : {d, 3'b000};
//endmodule    



//module test_top(
//    input [15:0] slide,
//    output [15:0] led

//    );
    
//    assign led = slide;
//    //16bit 그냥 선 으로 연결 
//endmodule


//module FND_top(
//    input [3:0] hex_value,
//    output [7:0] seg,
//    output [3:0] com );

//    seg_decoder seg_dc(.hex_value(hex_value),.seg(seg));
//    assign com = 4'b0000;

//endmodule

///////////////////////////////////////////////////////////////




//module FND_top(
//    input clk, reset_p,
//    input [3:0] hex_value,
//    output [7:0] seg,
//    output [3:0] com );

//    FND_cntr fnd(.clk(clk), .reset_p(reset_p),
//    .fnd_value(hex_value),
//    .seg(seg),
//    .com(com));

//endmodule

////////////////////////////////////////////

// Top: fnd_value를 16비트로 받도록 변경 (원래 의도에 맞게)
// Top module: 포트 이름을 XDC와 일치시켰음
module FND_top(
    input clk, reset_p,
    input [15:0] hex_value,
    output [7:0] seg,
    output [3:0] com);

    FND_cntr fnd(
    .clk(clk), 
    .reset_p(reset_p), 
    .fnd_value(hex_value), 
    .seg(seg), 
    .com(com)); 
endmodule

///////////////////////////////////////////////

//시계 
module watch_top(
    input clk, reset_p,
    input [3:0] button,
    output [7:0] seg,
    output [3:0] com);
    
    
    wire [2:0] btn_pedge, btn_nedge;
    button_cntr btncntr(.clk(clk),
                        .reset_p(reset_p),
                        .btn(button[0]),
                        .btn_pedge(btn_pedge[0]), 
                        .btn_nedge(btn_nedge[0]));
    button_cntr btncntr1(.clk(clk),
                        .reset_p(reset_p),
                        .btn(button[1]),
                        .btn_pedge(btn_pedge[1]), 
                        .btn_nedge(btn_nedge[1]));
    button_cntr btncntr2(.clk(clk),
                        .reset_p(reset_p),
                        .btn(button[2]),
                        .btn_pedge(btn_pedge[2]), 
                        .btn_nedge(btn_nedge[2]));
    
    
    
    wire [7:0] sec, min;
    watch watch0(.clk(clk),
                 .reset_p(reset_p),
                 .btn(btn_pedge),
                 .sec(sec), 
                 .min(min));
    
    //10진수 작업 추가파일 기존hex파일 문제 수정
    wire [7:0] sec_bcd, min_bcd;
    bin_to_dec btd_sec(.bin(sec),.bcd(sec_bcd));
    bin_to_dec btd_min(.bin(min),.bcd(min_bcd));
    
    
    
     FND_cntr fnd(
    .clk(clk), 
    .reset_p(reset_p), 
    .fnd_value({min_bcd, sec_bcd}), 
    .seg(seg), 
    .com(com)); 
    
endmodule

/////////////////////////////////////
    
    
module cook_timer_top(

    input clk, reset_p,
    input [3:0] button,
    output [7:0] seg,
    output [3:0] com,
    output [15:0] led);
    
    
    wire [3:0] btn_pedge, btn_nedge;
    button_cntr btncntr(.clk(clk),
                        .reset_p(reset_p),
                        .btn(button[0]),
                        .btn_pedge(btn_pedge[0]), 
                        .btn_nedge(btn_nedge[0]));
    button_cntr btncntr1(.clk(clk),
                        .reset_p(reset_p),
                        .btn(button[1]),
                        .btn_pedge(btn_pedge[1]), 
                        .btn_nedge(btn_nedge[1]));
    button_cntr btncntr2(.clk(clk),
                        .reset_p(reset_p),
                        .btn(button[2]),
                        .btn_pedge(btn_pedge[2]), 
                        .btn_nedge(btn_nedge[2]));
    button_cntr btncntr3(.clk(clk),
                        .reset_p(reset_p),
                        .btn(button[3]),
                        .btn_pedge(btn_pedge[3]), 
                        .btn_nedge(btn_nedge[3]));                        
    
   
    
    wire [7:0] sec, min;
    wire alarm;
    cook_timer(.clk(clk), 
               .reset_p(reset_p),
               .btn_start(btn_pedge[0]), 
               .inc_sec(btn_pedge[1]), 
               .inc_min(btn_pedge[2]), 
               .alarm_off(btn_pedge[3]),
               .sec(sec), 
               .min(min),
               .alarm(alarm));
    
    //한개의 bit의 경우 생략해도 자동으로 만들어줌
    //하지만 내용 전달을 위해 작성해야함 
    wire [7:0] sec_bcd, min_bcd;    //없을경우 선 하나만 연결됨 BUS일경우 wire필요 
    bin_to_dec btd_sec(.bin(sec),.bcd(sec_bcd));
    bin_to_dec btd_min(.bin(min),.bcd(min_bcd));
    
    
    
     FND_cntr fnd(
    .clk(clk), 
    .reset_p(reset_p), 
    .fnd_value({min_bcd, sec_bcd}), 
    .seg(seg), 
    .com(com)); 
    
    assign led[0] = alarm;
 
endmodule
    
////////////////////////////////////////////


//module stop_watch_timer_top(



//    input clk, reset_p,
//    input [3:0] button,
//    output [7:0] seg,
//    output [3:0] com);

    
    
//    wire [3:0] btn_pedge, btn_nedge;
//    button_cntr btncntr(.clk(clk),
//                        .reset_p(reset_p),
//                        .btn(button[0]),
//                        .btn_pedge(btn_pedge[0]), 
//                        .btn_nedge(btn_nedge[0]));
//    button_cntr btncntr1(.clk(clk),
//                        .reset_p(reset_p),
//                        .btn(button[1]),
//                        .btn_pedge(btn_pedge[1]), 
//                        .btn_nedge(btn_nedge[1]));
//    button_cntr btncntr2(.clk(clk),
//                        .reset_p(reset_p),
//                        .btn(button[2]),
//                        .btn_pedge(btn_pedge[2]), 
//                        .btn_nedge(btn_nedge[2]));
//    button_cntr btncntr3(.clk(clk),
//                        .reset_p(reset_p),
//                        .btn(button[3]),
//                        .btn_pedge(btn_pedge[3]), 
//                        .btn_nedge(btn_nedge[3]));                        
    
   
    
//    wire [7:0] sec, min;
//    wire alarm;
//    stop_watch_timer swt(.clk(clk), 
//               .reset_p(reset_p),
//               .btn_start_and_stop(btn_pedge[0]), 
//               .Lap_save(btn_pedge[1]), 
//               .clear(btn_pedge[2]), 
//               .Lap(btn_pedge[3]), //Lap Button
//               .set_sec(sec),
//               .set_min(min),
//               .alarm(alarm));  //알람 기능
    
//    //한개의 bit의 경우 생략해도 자동으로 만들어줌
//    //하지만 내용 전달을 위해 작성해야함 
//    wire [7:0] sec_bcd, min_bcd;    //없을경우 선 하나만 연결됨 BUS일경우 wire필요 
//    bin_to_dec btd_sec(.bin(sec),.bcd(sec_bcd));
//    bin_to_dec btd_min(.bin(min),.bcd(min_bcd));
    
    
    
//     FND_cntr fnd(
//    .clk(clk), 
//    .reset_p(reset_p), 
//    .fnd_value({min_bcd, sec_bcd}), 
//    .seg(seg), 
//    .com(com)); 
    
////    assign led[0] = alarm;



//endmodule
    
////////////////////////////////////////////
  
   

   
module stop_watch_top1(


    input clk, reset_p,
    input [3:0] button,
    output [7:0] seg,
    output [3:0] com,
    output [15:0] led); 

    
    wire [3:0] btn_pedge, btn_nedge;
    button_cntr btncntr(.clk(clk),
                        .reset_p(reset_p),
                        .btn(button[0]),
                        .btn_pedge(btn_pedge[0]), 
                        .btn_nedge(btn_nedge[0]));
    button_cntr btncntr1(.clk(clk),
                        .reset_p(reset_p),
                        .btn(button[1]),
                        .btn_pedge(btn_pedge[1]), 
                        .btn_nedge(btn_nedge[1]));
    button_cntr btncntr2(.clk(clk),
                        .reset_p(reset_p),
                        .btn(button[2]),
                        .btn_pedge(btn_pedge[2]), 
                        .btn_nedge(btn_nedge[2]));
    button_cntr btncntr3(.clk(clk),
                        .reset_p(reset_p),
                        .btn(button[3]),
                        .btn_pedge(btn_pedge[3]), 
                        .btn_nedge(btn_nedge[3]));                        
    
 ///////////////////////////////////////////////////////////////////

 
   
    //스톱워치 
    wire [7:0] fnd_sec, fnd_csec;
    wire start_stop, lap;
    assign led[0] = start_stop;
    assign led[5] = lap;
    stop_watch sw0(.clk(clk), 
               .reset_p(reset_p),
               .btn_start(btn_pedge[0]), 
               .btn_lap(btn_pedge[1]), 
               .btn_clear(btn_pedge[2]), 
               .fnd_sec(fnd_sec),
               .fnd_csec(fnd_csec),
               .start_stop(start_stop),
               .lap(lap));  //알람 기능
               
   
    

     ///////////////////////////////////////////////////////////////////
    
    
    //한개의 bit의 경우 생략해도 자동으로 만들어줌
    //하지만 내용 전달을 위해 작성해야함 
    wire [7:0] sec_bcd, csec_bcd;    //없을경우 선 하나만 연결됨 BUS일경우 wire필요 
    bin_to_dec btd_sec(.bin(fnd_sec),.bcd(sec_bcd));
    bin_to_dec btd_min(.bin(fnd_csec),.bcd(csec_bcd));
    
    
    
     FND_cntr fnd(
    .clk(clk), 
    .reset_p(reset_p), 
    .fnd_value({sec_bcd, csec_bcd}), 
    .seg(seg), 
    .com(com)); 
    
endmodule
    
    
    
    
    
    
////////////////////////////////////////////
////////////////////////////////////////////
////////////////////////////////////////////
////////////////////////////////////////////
////////////////////////////////////////////   
////////////////////////////////////////////


   
//module stop_watch_top(



//    input clk, reset_p,
//    input [3:0] button,
//    output [7:0] seg,
//    output [3:0] com,
//    output [15:0] led); 



    
//    wire [3:0] btn_pedge, btn_nedge;
//    button_cntr btncntr(.clk(clk),
//                        .reset_p(reset_p),
//                        .btn(button[0]),
//                        .btn_pedge(btn_pedge[0]), 
//                        .btn_nedge(btn_nedge[0]));
//    button_cntr btncntr1(.clk(clk),
//                        .reset_p(reset_p),
//                        .btn(button[1]),
//                        .btn_pedge(btn_pedge[1]), 
//                        .btn_nedge(btn_nedge[1]));
//    button_cntr btncntr2(.clk(clk),
//                        .reset_p(reset_p),
//                        .btn(button[2]),
//                        .btn_pedge(btn_pedge[2]), 
//                        .btn_nedge(btn_nedge[2]));
//    button_cntr btncntr3(.clk(clk),
//                        .reset_p(reset_p),
//                        .btn(button[3]),
//                        .btn_pedge(btn_pedge[3]), 
//                        .btn_nedge(btn_nedge[3]));                        
    
// ///////////////////////////////////////////////////////////////////

 
   
//    //스톱워치 
//    wire [7:0] fnd_sec, fnd_csec;
//    wire start_stop, lap;
//    assign led[0] = start_stop;
//    assign led[5] = lap;
//    stop_watch sw0(.clk(clk), 
//               .reset_p(reset_p),
//               .btn_start(btn_pedge[0]), 
//               .btn_lap(btn_pedge[1]), 
//               .btn_clear(btn_pedge[2]), 
//               .fnd_sec(fnd_sec),
//               .fnd_csec(fnd_csec),
//               .start_stop(start_stop),
//               .lap(lap));  //알람 기능
               
//    ////////////////////////////////////////////
//    //시계 
    
//     wire [7:0] sec, min;
//    watch watch0(.clk(clk),
//                 .reset_p(reset_p),
//                 .btn(btn_pedge),
//                 .sec(sec), 
//                 .min(min));
                 
//////////////////////////////////////////////////////////
////요리시계

//wire [7:0] sec, min;
//    wire alarm;
//    cook_timer(.clk(clk), 
//               .reset_p(reset_p),
//               .btn_start(btn_pedge[0]), 
//               .inc_sec(btn_pedge[1]), 
//               .inc_min(btn_pedge[2]), 
//               .alarm_off(btn_pedge[3]),
//               .sec(sec), 
//               .min(min),
//               .alarm(alarm));
    

/////////////////////////////////////////////////////////////////////
    
    
//    //한개의 bit의 경우 생략해도 자동으로 만들어줌
//    //하지만 내용 전달을 위해 작성해야함 
//    wire [7:0] sec_bcd, csec_bcd;    //없을경우 선 하나만 연결됨 BUS일경우 wire필요 
//    bin_to_dec btd_sec(.bin(fnd_sec),.bcd(sec_bcd));
//    bin_to_dec btd_min(.bin(fnd_csec),.bcd(csec_bcd));
    
    
    
//     FND_cntr fnd(
//    .clk(clk), 
//    .reset_p(reset_p), 
//    .fnd_value({sec_bcd, csec_bcd}), 
//    .seg(seg), 
//    .com(com)); 
    
//endmodule

///////////////////////////////////////////////

//3개 타이머 합침 버튼 3번 으로 링 사이클 응용 mode 제어 


module multifunction_watch_top(

    input clk, reset_p,
    input [3:0] button,
    input [15:0] slide,
    output [7:0] seg,
    output [3:0] com,
    output [15:0] led,
    output buz);
    
    localparam WATCH = 3'b001;
    localparam COOK_TIMER = 3'b010;
    localparam STOPWATCH = 3'b100;
    
    wire [3:0] btn_pedge, btn_nedge;
    button_cntr btncntr0(.clk(clk), 
                         .reset_p(reset_p), 
                         .btn(button[0]), 
                         .btn_pedge(btn_pedge[0]), 
                         .btn_nedge(btn_nedge[0]));
    button_cntr btncntr1(.clk(clk), 
                         .reset_p(reset_p), 
                         .btn(button[1]), 
                         .btn_pedge(btn_pedge[1]), 
                         .btn_nedge(btn_nedge[1]));
    button_cntr btncntr2(.clk(clk), 
                         .reset_p(reset_p), 
                         .btn(button[2]), 
                         .btn_pedge(btn_pedge[2]), 
                         .btn_nedge(btn_nedge[2]));
    button_cntr btncntr3(.clk(clk), 
                         .reset_p(reset_p), 
                         .btn(button[3]), 
                         .btn_pedge(btn_pedge[3]), 
                         .btn_nedge(btn_nedge[3]));
        
    reg [2:0] mode, next_mode;
    assign led[7:5] = mode;
    always @(*)begin
        if(reset_p)next_mode = WATCH;
        else if(btn_pedge[3])begin
              if(mode == WATCH)next_mode = COOK_TIMER;
              else if(mode == COOK_TIMER && next_mode == COOK_TIMER)next_mode = STOPWATCH;
              else if(mode == STOPWATCH)next_mode = WATCH;             

        end
        else if(mode == COOK_TIMER && (btn_pedge[0] || btn_pedge[1] || btn_pedge[1]))next_mode = WATCH;
        else next_mode = WATCH;
    end
    always @(posedge clk, posedge reset_p)begin
        if(reset_p)mode = WATCH;
        else if(btn_pedge[3])begin
            mode = next_mode;
        end
    end
    reg [2:0] watch_btn, cook_btn, stopwatch_btn;
    always @(*)begin
        case(mode)
            WATCH: begin
                watch_btn = btn_pedge[2:0];
                cook_btn = 0;
                stopwatch_btn = 0;
            end
            COOK_TIMER: begin
                watch_btn = 0;
                cook_btn = btn_pedge[2:0];
                stopwatch_btn = 0;
            end
            STOPWATCH: begin
                watch_btn = 0;
                cook_btn = 0;
                stopwatch_btn = btn_pedge[2:0];
            end
        endcase
    end
        
    wire [7:0] watch_sec, watch_min;
    watch watch0(.clk(clk), .reset_p(reset_p), 
                 .btn(watch_btn), .sec(watch_sec), .min(watch_min));
                 
    wire [7:0] cook_sec, cook_min;
    wire alarm;
    cook_timer ctimer(.clk(clk), .reset_p(reset_p),
                      .btn_start(cook_btn[0]), .inc_sec(cook_btn[1]), 
                      .inc_min(cook_btn[2]), .alarm_off(slide[0]),
                      .sec(cook_sec), .min(cook_min), .alarm(alarm));
                      
    wire [7:0] stopwatch_sec, stopwatch_csec;    
    wire start_stop, lap;
    assign led[0] = start_stop;
    assign led[1] = lap;
    stop_watch sw0(.clk(clk), .reset_p(reset_p),
                   .btn_start(stopwatch_btn[0]), .btn_lap(stopwatch_btn[1]), 
                   .btn_clear(stopwatch_btn[2]),
                   .fnd_sec(stopwatch_sec), .fnd_csec(stopwatch_csec),
                   .start_stop(start_stop), .lap(lap)); 
                   
    wire [7:0] bcd_low, bcd_high, bin_low, bin_high;
    
    assign bin_low = mode == COOK_TIMER ? cook_sec :
                     mode == STOPWATCH ? stopwatch_csec : watch_sec;
                     
    assign bin_high = mode == COOK_TIMER ? cook_min :
                      mode == STOPWATCH ? stopwatch_sec : watch_min;                 
    
    bin_to_dec btd_sec(.bin(bin_low), .bcd(bcd_low));
    bin_to_dec btd_min(.bin(bin_high), .bcd(bcd_high));
    
    FND_cntr fnd(.clk(clk), .reset_p(reset_p),
                .fnd_value({bcd_high, bcd_low}), .seg(seg), .com(com)); 
                
    assign buz = alarm;             
    
endmodule


///////////////////////////////////////////////////

module paly_buzz_top(
    input clk, reset_p,
    output trans_cp);

    //17000hz 까지 는 들림
    freq_generator #(.FREQ(17_000)) fg (
    
            .clk(clk), 
            .reset_p(reset_p),
            .trans_cp(trans_cp));

endmodule


///////////////////////////////////////////////////


//module led_pwm_top(
//    input clk, reset_p,
//    output led_r, led_g, led_b,
//    output [15:0] led,
//    output [7:0] seg,
//    output [3:0] com);
    
    
//    integer cnt;
//    always @(posedge clk)cnt = cnt + 1;
        
//    reg [7:0] cnt_200;
//    reg flag;
//    always @(posedge clk, posedge reset_p)begin
//        if(reset_p)begin
//            cnt_200 = 0;
//            flag = 0;
//        end
//        else if(cnt[20] && flag == 0)begin
//            flag = 1;
//            if(cnt_200 >= 199) cnt_200 = 0;
//            else cnt_200 = cnt_200 + 1;
//        end
//        else if(cnt[20] == 0 )flag = 0;
        
//    end
    
    
//    pwm_Nfreq_Nstep led_pwm(
//        .clk(clk), 
//        .reset_p(reset_p),
//        .duty(cnt_200),
//        .pwm(led[0]));
        
        
        
//    pwm_Nfreq_Nstep red_pwm(
//        .clk(clk), 
//        .reset_p(reset_p),
//        .duty(cnt[27:20]),
//        .pwm(led_r));
        
//    pwm_Nfreq_Nstep green_pwm(
//        .clk(clk), 
//        .reset_p(reset_p),
//        .duty(cnt[28:21]),
//        .pwm(led_g));
        
//    pwm_Nfreq_Nstep blue_pwm(
//        .clk(clk), 
//        .reset_p(reset_p),
//        .duty(cnt[29:22]),
//        .pwm(led_b));


//    wire [15:0] bcd_duty;

//    bin_to_dec btd_min(.bin(cnt_200), 
//                       .bcd(bcd_duty));
    
//    FND_cntr fnd(.clk(clk), 
//                 .reset_p(reset_p),
//                 .fnd_value(bcd_duty), 
//                 .seg(seg), 
//                 .com(com)); 
                


//endmodule


////////////////////////////////////

//servo 180do move

module sg_90_top(
    input clk, reset_p,
    input [3:0] button,
    output sg90_pwm,
    output [7:0] seg,
    output [3:0] com);
    
     wire [3:0] btn_pedge, btn_nedge;
    button_cntr btncntr0(.clk(clk), 
                         .reset_p(reset_p), 
                         .btn(button[0]), 
                         .btn_pedge(btn_pedge[0]), 
                         .btn_nedge(btn_nedge[0]));
    button_cntr btncntr1(.clk(clk), 
                         .reset_p(reset_p), 
                         .btn(button[1]), 
                         .btn_pedge(btn_pedge[1]), 
                         .btn_nedge(btn_nedge[1]));
    button_cntr btncntr2(.clk(clk), 
                         .reset_p(reset_p), 
                         .btn(button[2]), 
                         .btn_pedge(btn_pedge[2]), 
                         .btn_nedge(btn_nedge[2]));
    button_cntr btncntr3(.clk(clk), 
                         .reset_p(reset_p), 
                         .btn(button[3]), 
                         .btn_pedge(btn_pedge[3]), 
                         .btn_nedge(btn_nedge[3]));
    
    
    
    
    reg [7:0] duty;
    //duty 18, 36 만 줘 야함 
    
    always @(posedge clk, posedge reset_p)begin
        if(reset_p)duty =  12;
        else begin
            
            if(btn_pedge[1] && duty > 3)duty = duty - 1;  
            if(btn_pedge[2] && duty < 21)duty = duty + 1;
        end
    end
    
    
    //주파수 360 * 50
     pwm_Nfreq_Nstep #(.PWM_FREQ(50), .DUTY_STEP(180)) led_pwm(
        .clk(clk), 
        .reset_p(reset_p),
        .duty(duty),
        .pwm(sg90_pwm));
        
        
    wire [15:0] bcd_duty;

    bin_to_dec btd_min(.bin(duty-3), 
                       .bcd(bcd_duty));
    
    FND_cntr fnd(.clk(clk), 
                 .reset_p(reset_p),
                 .fnd_value({4'd0, bcd_duty[7:0], 4'd0}), 
                 .seg(seg), 
                 .com(com)); 

endmodule


//////////////////////////////////////////////////


module adc_ch6_top(

    input clk, reset_p,
    input vauxp6, vauxn6,
    output [7:0] seg,
    output [3:0] com,
    output [15:0] led);
    
    wire [4:0] channel_out;
    wire eoc_out;
    wire [15:0] do_out;
    xadc_wiz_0 adc_ch6
          (
          .daddr_in({2'b00,channel_out}),            // Address bus for the dynamic reconfiguration port
          .dclk_in(clk),             // Clock input for the dynamic reconfiguration port
          .den_in(eoc_out),              // Enable Signal for the dynamic reconfiguration port
          .reset_in(reset_p),            // Reset signal for the System Monitor control logic
          .vauxp6(vauxp6),              // Auxiliary channel 6
          .vauxn6(vauxn6),
          .channel_out(channel_out),         // Channel Selection Outputs
          .do_out(do_out),              // Output data bus for dynamic reconfiguration port
          .eoc_out(eoc_out)             // End of Conversion Signal
);


        wire eoc_out_pedge;
        //엣지 디텍터 필요 
         edge_detector_n ed(.clk(clk), 
                       .reset_p(reset_p),
                       .cp(eoc_out),
                       .p_edge(eoc_out_pedge));

        
        //측정값 
        reg [11:0] adc_value;
        //eoc_out 1이면 do_out을 한번읽는 방식
        
        always @(posedge clk, posedge reset_p )begin
            if(reset_p)adc_value = 0;
            
            //상위 비트 정렬 
            else if(eoc_out_pedge)adc_value = do_out[15:4];
        
        end
        
        wire [15:0] bcd_adc_value;

        bin_to_dec btd_min(.bin(adc_value), 
                           .bcd(bcd_adc_value));
        
        FND_cntr fnd(.clk(clk), 
                 .reset_p(reset_p),
                 .fnd_value(bcd_adc_value), 
                 .seg(seg), 
                 .com(com)); 
        
        assign led[0] = adc_value[11:8] >=   1;
        assign led[1] = adc_value[11:8] >=   2;
        assign led[2] = adc_value[11:8] >=   3;
        assign led[3] = adc_value[11:8] >=   4;
        assign led[4] = adc_value[11:8] >=   5;
        assign led[5] = adc_value[11:8] >=   6;
        assign led[6] = adc_value[11:8] >=   7;
        assign led[7] = adc_value[11:8] >=   8;
        assign led[8] = adc_value[11:8] >=   9;
        assign led[9] = adc_value[11:8] >=  10;
        assign led[10] = adc_value[11:8] >= 11;
        assign led[11] = adc_value[11:8] >= 12;
        assign led[12] = adc_value[11:8] >= 13;
        assign led[13] = adc_value[11:8] >= 14;
        assign led[14] = adc_value[11:8] >= 15;
        
        
endmodule

//////////////////////////////////////////////

module adc_sequence_top(

    input clk, reset_p,
    input vauxp6, vauxn6, vauxp15, vauxn15,
    output [7:0] seg,
    output [3:0] com,
    output [15:0] led);

    
    wire [4:0] channel_out;
    wire eoc_out;
    wire [15:0] do_out;
    
    adc_2ch_sequence joystick
          (
          .daddr_in({2'b00,channel_out}),            // Address bus for the dynamic reconfiguration port
          .dclk_in(clk),             // Clock input for the dynamic reconfiguration port
          .den_in(eoc_out),              // Enable Signal for the dynamic reconfiguration port
          .reset_in(reset_p),            // Reset signal for the System Monitor control logic
          .vauxp6(vauxp6),              // Auxiliary channel 6
          .vauxn6(vauxn6),
          .vauxp15(vauxp15),             // Auxiliary channel 15
          .vauxn15(vauxn15),
          .channel_out(channel_out),         // Channel Selection Outputs
          .do_out(do_out),              // Output data bus for dynamic reconfiguration port
          .eoc_out(eoc_out)             // End of Conversion Signal
          );

           
        reg [11:0] adc_value_x, adc_value_y;
        
        wire eoc_out_pedge;
        //엣지 디텍터 필요 
        edge_detector_n ed(.clk(clk), 
                           .reset_p(reset_p),
                           .cp(eoc_out),
                           .p_edge(eoc_out_pedge));

        

        always @(posedge clk, posedge reset_p)begin
            if(reset_p)begin
                adc_value_x = 0;
                adc_value_y = 0;
            end
            else if(eoc_out_pedge)begin
                case(channel_out [3:0])
                
                    6: adc_value_x = do_out[15:4];
                    15: adc_value_y = do_out[15:4];
                endcase
            
            end
        
        end
        
        
         wire [7:0] x_bcd, y_bcd;

        bin_to_dec btd_x(.bin(adc_value_x[11:6]), 
                         .bcd(x_bcd));
                         
        bin_to_dec btd_y(.bin(adc_value_y[11:6]), 
                         .bcd(y_bcd));
        
        FND_cntr fnd(.clk(clk), 
                 .reset_p(reset_p),
                 .fnd_value({x_bcd, y_bcd}), 
                 .seg(seg), 
                 .com(com)); 




           
        assign led[0] = adc_value_x[11:9] >=   1;
        assign led[1] = adc_value_x[11:9] >=   2;
        assign led[2] = adc_value_x[11:9] >=   3;
        assign led[3] = adc_value_x[11:9] >=   4;
        assign led[4] = adc_value_x[11:9] >=   5;
        assign led[5] = adc_value_x[11:9] >=   6;
        assign led[6] = adc_value_x[11:9] >=   7;
        assign led[7] = adc_value_x[11:9] >=   8;
        assign led[8] = adc_value_y[11:9] >=   1;
        assign led[9] = adc_value_y[11:9] >=   2;
        assign led[10] = adc_value_y[11:9] >=  3;
        assign led[11] = adc_value_y[11:9] >=  4;
        assign led[12] = adc_value_y[11:9] >=  5;
        assign led[13] = adc_value_y[11:9] >=  6;
        assign led[14] = adc_value_y[11:9] >=  7;
        
        
endmodule


/////////////////////////////////////////////////

module ultra_sonic_top(

    input clk, reset_p,
    input echo,
    output  trig,
    output  [7:0] seg,
    output  [3:0] com,
    output  [15:0] led);

  
    wire [8:0] distance_cm;
    hc_sr04_cntr ultra(
                    .clk(clk), 
                    .reset_p(reset_p),
                    .echo(echo), 
                    .trig(trig),
                    .distance_cm(distance_cm));
    
        
        wire [15:0] distance_bcd;
        bin_to_dec btd_x(.bin(distance_cm), 
                         .bcd(distance_bcd));
        
        FND_cntr fnd(.clk(clk), 
                 .reset_p(reset_p),
                 .fnd_value(distance_bcd), 
                 .seg(seg), 
                 .com(com)); 


endmodule

//////////////////////////////////////////////////////

module dht11_top(
    input clk, reset_p,
    inout dht11_data,
    output [7:0] seg,
    output [3:0] com,
    output [15:0] led);
    
    
    wire [7:0]humidity, temperature;
    dht11_cntr dht(
    clk, reset_p,
    dht11_data,
    humidity, 
    temperature,
    led);
    
     wire [7:0] humidity_bcd, temperature_bcd;
     bin_to_dec btd_humi(.bin(humidity), 
                         .bcd(humidity_bcd));
            
     bin_to_dec btd_tmpr(.bin(temperature), 
                         .bcd(temperature_bcd));
        
     FND_cntr fnd(.clk(clk), 
                 .reset_p(reset_p),
                 .fnd_value({humidity_bcd, temperature_bcd}), 
                 .seg(seg), 
                 .com(com)); 
    
endmodule

/////////////////////////////////////////////////////////

module i2c_master_top(

    input clk, reset_p,
    input silde,
//    input rd_wr, com, comm_start,
    input comm_start,
    output scl, sda,
    output [15:0] led



);

localparam light_on = 8'b0000_1000;
localparam light_off = 8'b0000_0000;


wire [7:0] data;
wire busy;
assign data = silde ? light_on : light_off;
I2C_master(
    clk, 
    reset_p,
    7'h27,      //0x27 = addr 주소 지정 
    data,
    1'b0, 
    comm_start,
    scl, 
    sda,
    busy,
    led);


endmodule

///////////////////////////////////////////////////////

module i2c_txtlcd_top(
    input clk, reset_p,
    input [3:0] button,
    output scl, sda,
    output [15:0]led);
    
    wire [3:0] btn_pedge;
    
    
    button_cntr btncntr0(
                         clk, 
                         reset_p, 
                         button[0], 
                         btn_pedge[0]);
     button_cntr btncntr1(
                         clk, 
                         reset_p, 
                         button[1], 
                         btn_pedge[1]);
     button_cntr btncntr2(
                         clk, 
                         reset_p, 
                         button[2], 
                         btn_pedge[2]);
     button_cntr btncntr3(
                         clk, 
                         reset_p, 
                         button[3], 
                         btn_pedge[3]);
                         
                         
     integer cnt_sysclk;
     reg count_clk_e;
     always @(negedge clk, posedge reset_p)begin
        if(reset_p)cnt_sysclk = 0;
        else if(count_clk_e)cnt_sysclk = cnt_sysclk + 1;
        else cnt_sysclk = 0;
     end
     
     reg [7:0] send_buffer;
     reg send, rs;
     wire busy;
     
     i2c_lcd_senc_byte send_byte(
     clk, 
     reset_p,
     7'h27,
     send_buffer,
     send, 
     rs,
     scl, 
     sda,
     busy,
     led);
     
     localparam IDLE                = 6'b00_0001;
     localparam INIT                = 6'b00_0010;
     localparam SEND_CHARACTER      = 6'b00_0100;
     localparam SHIFT_RIGHT_DISPLAY = 6'b00_1000;
     localparam SHIFT_LEFT_DISPLAY  = 6'b01_0000;
//     localparam  = 6'b10_0000;
    
    reg [5:0] state, next_state;
    always @(negedge clk, posedge reset_p)begin
        if(reset_p)state = IDLE;
        else state = next_state;
        
    end
    
    reg init_flag;
    reg [10:0] cnt_data;
    
    always @(posedge clk, posedge reset_p)begin
        if(reset_p)begin
            next_state = IDLE;
            init_flag = 0;
            cnt_data = 0;
            count_clk_e = 0;
            send = 0;
            send_buffer = 0;
            rs = 0;
        end
        else begin
            case(state)
            
            
               IDLE               :begin    //40ms 지만 -> 80ms 넉넉하게 
                    if(init_flag)begin
                        if(btn_pedge[0])next_state = SEND_CHARACTER;
                        if(btn_pedge[1])next_state = SHIFT_LEFT_DISPLAY;
                        if(btn_pedge[2])next_state = SHIFT_RIGHT_DISPLAY;
                    end
                    else begin
                        if(cnt_sysclk <= 80_000_00)begin//80ms
                            count_clk_e = 1;//count start
                        end
                        else begin
                            count_clk_e = 0;
                            next_state =INIT;
                        end
                    end
               end
               INIT               :begin
                    if(busy)begin
                        send = 0;
                        if(cnt_data >= 6)begin // 6이되야 다보는것
                            cnt_data = 0;
                            next_state = IDLE;
                            init_flag = 1;
                        end
                    
                    end
                    else if(!send)begin
                        case(cnt_data)
                            0: send_buffer = 8'h33;
                            1: send_buffer = 8'h32;
                            2: send_buffer = 8'h28;
                            3: send_buffer = 8'h0f;
                            4: send_buffer = 8'h01;
                            5: send_buffer = 8'h06;
                        
                        endcase
                        send = 1;   //엣지에서 클락을 받기때문에 한클락이 늦어 busy을 못함
                        cnt_data = cnt_data + 1;
                    end
               end
               SEND_CHARACTER     :begin
                    if(busy)begin
                        if(cnt_data >= 9)cnt_data = 0;
                        send = 0;
                        next_state = IDLE;
                       
                    end
                    else if(!send) begin
                        rs = 1;
                        send_buffer = "0" + cnt_data;  //0의 아스키 값 
                        send = 1;
                        cnt_data =cnt_data + 1; 
                        
                    end
               end
               SHIFT_RIGHT_DISPLAY:begin
                    if(busy)begin
                        send = 0;
                        next_state = IDLE;
                       
                    end
                    else if(!send) begin
                        rs = 0;
                        send_buffer = 8'h1c;
                        send = 1;
                        
                    end
               end
               SHIFT_LEFT_DISPLAY :begin
                    if(busy)begin
                        send = 0;
                        next_state = IDLE;
                       
                    end
                    else if(!send)begin
                        rs = 0;
                        send_buffer = 8'h18;
                        send = 1;
                        
                    end
               end
            
            endcase
        
        end
    end
    
    

endmodule

///////////////////////////////////////////////////////////////////////


//module X_mas_but_solo_top(
//    input clk, reset_p,
//    input button//버튼
//    input       //근처 사람 있음

//    output led              //볼 빨개짐
//    output com              //FND자리 위치
//    output seg              //FND 숫자
//    output pwm_servomotor   //PWM모터 로봇 팔
//    output Dote_matrics     //로봇 눈 도트 매트릭스
//    output pump_motor       //술 펌프
    
    
//    );

//    parameter   E_NOMAL = 5'b00_001;
//    parameter   E_HAPPY = 5'b00_010;
//    parameter   E_ANGRY = 5'b00_100;
//    parameter   E_SAD   = 5'b01_000;
//    parameter   E_DIZZY = 5'b10_000;



//    reg [9:0]   AlcholStack; 
//    // state  현재 / next  다음상태 / prev  이전상태
//    reg [4:0]   emotion_state, emotion_next, emotion_prev;

//    always@(posedge clk, posedge reset_p)begin
//        if(reset_p)begin
//            emotion_state <= E_NOMAL;

//        end

//    end
//endmodule

//재준이 코드

////////////////////////////////////////////////




module X_MAS_TOP (
    input clk, reset_p,
    input btn,
    input echo,
    output trig,
    output Pump,
    output YG,
    output buzzer,
    output [3:0]com,
    output [7:0]seg,
    output [3:0] debug_led_1,
    output [4:0] debug_led_2,
    //output [15:0]led,
    output [7:0] row, col
);
    // state

    parameter   E_NORMAL = 5'b00_001;    // 기본
    parameter   E_HAPPY = 5'b00_010;    // 행복
    parameter   E_ANGRY = 5'b00_100;    // 분노
    parameter   E_SAD   = 5'b01_000;    // 슬픔
    parameter   E_DIZZY = 5'b10_000;    // 어지러움, 만취


    // 현 // 다음 // 이전 상태 < SAD에서 복귀용
    reg [4:0] STATE, NEXT_STATE, PREV_STATE;
    reg [3:0] Alchol_Stack;
    //reg Pump_Trig;
    wire [7:0] distance_cm;
    
    Pump Alchol_Pump(clk, reset_p, btn, Pump);
    YG_Control YG_0(clk, reset_p, STATE, Alchol_Stack, YG);
    //LED_Control L_0(clk, reset_p, STATE, Alchol_Stack, led); // 디버깅용 OFF
    Ultra_Sonic U_0(clk, reset_p, echo, trig, distance_cm);
    x_mas_cntd CNT_0(clk, reset_p, STATE, seg, com, buzzer, timeout_flag);
    
    // 수정해야함 dot_matrix_main D_0(clk, reset_p, slide, row, col);

    edge_detector_n btn_ed(clk, reset_p, btn, btn_nedge);

    reg SAD_FLAG;
    wire btn_nedge;
    wire timeout_flag;

    // 알콜 업데이트
    always@(posedge clk, posedge reset_p)begin
        if(reset_p) Alchol_Stack <= 0;
        else if(btn_nedge)begin
            Alchol_Stack <= Alchol_Stack + 1;
        end
    end


    // 상태값 업데이트
    always@(posedge clk, posedge reset_p)begin
        if(reset_p) STATE <= E_NORMAL;
        else STATE <= NEXT_STATE;
    end

    // 다음상태값 결정
    always@(posedge clk, posedge reset_p)begin
        if(reset_p)begin
            NEXT_STATE <= E_NORMAL;
            SAD_FLAG <= 0;
            PREV_STATE <= E_NORMAL;
        end
        else begin
            if(distance_cm > 100) begin //거리 100cm이상 일경우 감정 슬픔 플래그
                if(SAD_FLAG == 0)begin
                SAD_FLAG <= 1;
                PREV_STATE <= STATE;
                NEXT_STATE <= E_SAD;    //슬픔
                end
                else NEXT_STATE <= E_SAD;   //거리 100이하 감지 안됨 슬픔 모드 
            end
            else begin
                if(SAD_FLAG)begin           //슬픔 플래그 ON
                    SAD_FLAG <= 0;          //SAD_FLAG = 0
                    NEXT_STATE <= PREV_STATE;   //전 상태로 , 혀너재 코드 구조상  기본으로 돌아감
                end
                else begin
                    if(timeout_flag) NEXT_STATE <= E_ANGRY;         //시간 카운터 신호 들어올때 분노모드 
                    else begin
                        if(Alchol_Stack >= 7) NEXT_STATE <= E_DIZZY;    //Alchol_Stack 7이상 일경우 어지러움 모드 
                        else if(Alchol_Stack != 0)  NEXT_STATE <= E_HAPPY;  //max아니고 1~6 해피
                        else if(Alchol_Stack == 0)  NEXT_STATE <= E_NORMAL; //알코올 0이면 기본 표정
                        //else 필요
                    end
                end
            end
        end
    end    

    assign debug_led_1 = Alchol_Stack;
    assign debug_led_2 = STATE;


    // always@(posedge clk, posedge reset_p)begin
    //     if(reset_p)
        
        
    //     else begin
    //         case(STATE)
    //         E_NOMAL : begin end
    //         E_HAPPY : begin end
    //         E_ANGRY : begin end
    //         E_SAD   : begin end
    //         E_DIZZY : begin end

    //         endcase

    //     end
    
    // end

endmodule


///////////////////////////////////////////////////////////



//module top_level(
//    input         clk100,
//    input         btnc,            // Reset / Resend
//    output        config_finished, // LED
    
//    // VGA Ports
//    output        vga_hsync,
//    output        vga_vsync,
//    output [3:0]  vga_r,
//    output [3:0]  vga_g,
//    output [3:0]  vga_b,
    
//    // OV7670 FIFO Interface
//    input         ov7670_pclk,
//    output        ov7670_xclk,
//    input         ov7670_vsync,
//    input         ov7670_href,
//    input  [7:0]  ov7670_data,
//    output        ov7670_sioc,
//    inout         ov7670_siod,
//    output        ov7670_pwdn,
//    output        ov7670_reset,
    
//    // FIFO Control (AL422B)
//    output        ov7670_wrst,
//    output        ov7670_rrst,
//    output        ov7670_wen,
//    output        ov7670_rclk,
//    output        ov7670_oe
//);

//    // 내부 신호 연결 (기존 도트매트릭스 코드의 reg/wire 선언과 같은 방식)
//    wire clk_vga, clk_camera;
//    wire activeArea;
//    reg  phase = 0;
//    reg [7:0] first_byte;
//    wire [11:0] vga_rgb12;

//    // 1. 초기 설정값
//    assign ov7670_oe    = 1'b0;    // 상시 활성화
//    assign ov7670_pwdn  = 1'b0;
//    assign ov7670_reset = 1'b1;

//    // 2. FIFO 쓰기 제어 (카메라 데이터를 FIFO에 저장)
//    assign ov7670_wrst = ~ov7670_vsync; // VSync 신호로 쓰기 주소 리셋
//    assign ov7670_wen  = ov7670_href;   // 데이터 유효할 때 저장

//    // 3. FIFO 읽기 제어 (FIFO 데이터를 VGA로 출력)
//    assign ov7670_rrst = ~vga_vsync;    // VGA 수직동기에 맞춰 읽기 주소 리셋
//    assign ov7670_rclk = clk_vga;       // 25MHz VGA 클럭 사용

//    // 4. 데이터 조합 로직 (8비트 2개를 12비트 RGB로 합치기)
//    // 도트 매트릭스 코드의 always @(posedge clk) 방식과 동일합니다.
//    always @(posedge clk_vga) begin
//        if (activeArea) begin
//            if (phase == 1'b0) begin
//                first_byte <= ov7670_data;
//                phase      <= 1'b1;
//            end else begin
//                // RGB565를 VGA 444 규격으로 배분
//                // 이 부분에서 실제 RGB 데이터를 할당합니다.
//                phase      <= 1'b0;
//            end
//        end else begin
//            phase <= 1'b0;
//        end
//    end

//    // VGA 출력 할당
    
////    assign vga_r = (activeArea) ? first_byte[7:4] : 4'd0;
////    assign vga_g = (activeArea) ? {first_byte[1:0], ov7670_data[7:6]} : 4'd0;
////    assign vga_b = (activeArea) ? ov7670_data[4:1] : 4'd0;
//assign vga_r = (activeArea) ? first_byte[7:4] : 4'd0;
//    assign vga_g = (activeArea) ? {first_byte[1:0], ov7670_data[7:6]} : 4'd0;
//    assign vga_b = (activeArea) ? ov7670_data[4:1] : 4'd0;
////흰색만 출력 
////    assign vga_r = (activeArea) ? 4'hF : 4'd0;
////    assign vga_g = (activeArea) ? 4'hF : 4'd0;
////    assign vga_b = (activeArea) ? 4'hF : 4'd0;
//    // 5. 외부 모듈 호출 (IP Catalog에서 생성한 이름과 맞춰야 함)
//    // Clock Wizard IP 호출
//    clk_wiz_0 instance_name (
//        .clk_in1(clk100),
//        .clk_out1(clk_camera), // 50MHz
//        .clk_out2(clk_vga)     // 25MHz
//    );

//    // VGA 타이밍 제어 모듈 호출
//    vga_controller vga_inst (
//        .clk(clk_vga),
//        .hsync(vga_hsync),
//        .vsync(vga_vsync),
//        .activeArea(activeArea)
//    );

//    // 카메라 레지스터 설정 모듈 호출
//    ov7670_controller ctrl_inst (
//        .clk(clk_camera),
//        .resend(btnc),
//        .config_finished(config_finished),
//        .sioc(ov7670_sioc),
//        .siod(ov7670_siod),
//        .xclk(ov7670_xclk)
//    );

//endmodule

// ============================================================================
// Module: top_level
// ============================================================================
//module top_level(
//    input         clk100,
//    input         btnc,            // Reset / Resend Config
//    output        config_finished, // LED U16
    
//    // VGA Ports
//    output        vga_hsync,
//    output        vga_vsync,
//    output [3:0]  vga_r,
//    output [3:0]  vga_g,
//    output [3:0]  vga_b,
    
//    // OV7670 FIFO Interface
//    input         ov7670_pclk,
//    output        ov7670_xclk,
//    input         ov7670_vsync,
//    input         ov7670_href,
//    input  [7:0]  ov7670_data,
//    output        ov7670_sioc,
//    inout         ov7670_siod,
//    output        ov7670_pwdn,
//    output        ov7670_reset,
    
//    // FIFO Control (AL422B)
//    output        ov7670_wrst,
//    output        ov7670_rrst,
//    output        ov7670_wen,
//    output        ov7670_rclk,
//    output        ov7670_oe
//);

//    wire clk_vga, clk_camera;
//    wire activeArea;
//    reg  phase = 0;
//    reg [7:0] first_byte;

//    // 1. 초기 하드웨어 핀 설정
//    assign ov7670_oe    = 1'b0;    
//    assign ov7670_pwdn  = 1'b0;
//    assign ov7670_reset = 1'b1;

//    // 2. FIFO 쓰기 제어 (카메라 -> FIFO)
//    assign ov7670_wrst = ~ov7670_vsync; 
//    assign ov7670_wen  = ov7670_href;   

//    // 3. FIFO 읽기 제어 (FIFO -> VGA)
//    assign ov7670_rrst = ~vga_vsync;    
//    assign ov7670_rclk = clk_vga;       

// // 4. 데이터 조합 로직 (수정된 버전)
//always @(posedge ov7670_pclk) begin
//        if (ov7670_vsync == 1'b1) begin 
//            phase <= 1'b0;
//        end else if (ov7670_href) begin
//            if (phase == 1'b1) begin // 기존 1'b0에서 1'b1로 변경 시도
//                first_byte <= ov7670_data;
//                phase      <= 1'b0;
//            end else begin
//                phase      <= 1'b1;
//            end
//        end
//    end

//    // VGA 출력 할당 (색상 조합)
////    assign vga_r = (activeArea) ? first_byte[7:4] : 4'd0;
////    assign vga_g = (activeArea) ? {first_byte[1:0], ov7670_data[7:6]} : 4'd0;
////    assign vga_b = (activeArea) ? ov7670_data[4:1] : 4'd0;
//// 노이즈의 정체를 밝히기 위해 색상 조합을 단순화해봅니다.
//   // VGA 출력 할당 (중복 제거 및 b 채널 추가)
//    assign vga_r = (activeArea) ? ov7670_data[7:4] : 4'd0; 
//    assign vga_g = (activeArea) ? ov7670_data[7:4] : 4'd0; // 중복 할당 중 하나를 삭제했습니다.
//    assign vga_b = (activeArea) ? ov7670_data[7:4] : 4'd0; // 빠져있던 b 채널을 추가하여 흑백으로 출력되게 합니다.
//    // 6. Clock Wizard 호출
//    clk_wiz_0 instance_name (
//        .clk_in1(clk100),
//        .clk_out1(clk_camera), // 50MHz
//        .clk_out2(clk_vga)     // 25MHz
//    );

//    // 7. VGA 타이밍 제어
//    vga_controller vga_inst (
//        .clk(clk_vga),
//        .hsync(vga_hsync),
//        .vsync(vga_vsync),
//        .activeArea(activeArea)
//    );

//    // 8. 카메라 레지스터 설정 (핵심 수정 부분)
//    ov7670_controller ctrl_inst (
//        .clk(clk_camera),
//        .resend(btnc),
//        .config_finished(config_finished),
//        .sioc(ov7670_sioc),
//        .siod(ov7670_siod),
//        .xclk(ov7670_xclk)
//    );

//endmodule

//// ============================================================================
//// Module: vga_controller
//// ============================================================================
//module vga_controller(
//    input clk,
//    output reg hsync,
//    output reg vsync,
//    output activeArea
//);
//    reg [9:0] h_count = 0;
//    reg [9:0] v_count = 0;

//    always @(posedge clk) begin
//        if (h_count == 799) begin
//            h_count <= 0;
//            if (v_count == 524) v_count <= 0;
//            else v_count <= v_count + 1;
//        end else h_count <= h_count + 1;

//        hsync <= (h_count >= 656 && h_count < 752) ? 0 : 1;
//        vsync <= (v_count >= 490 && v_count < 492) ? 0 : 1;
//    end

//    assign activeArea = (h_count < 640 && v_count < 480);
//endmodule
//// ============================================================================
//// Module: ov7670_controller (SCCB Implementation for Test Pattern)
//// ============================================================================
//module ov7670_controller(
//    input        clk,           // 50MHz
//    input        resend,        // btnc
//    output reg   config_finished,
//    output       sioc,
//    inout        siod,
//    output       xclk
//);
//    // XCLK 생성 (25MHz)
//    reg sys_xclk = 0;
//    always @(posedge clk) sys_xclk <= ~sys_xclk;
//    assign xclk = sys_xclk;

//    // SCCB 상태 머신용 변수
//    reg [31:0] timer = 0;
//    reg [7:0]  sioc_ctrl;
//    reg [7:0]  siod_ctrl;
//    reg siod_out;

//    // 초기화 및 레지스터 설정 시퀀스
//    // 실제 카메라 영상 대신 컬러바 패턴을 보려면 레지스터 0x42에 0x08을 써야 합니다.
//    always @(posedge clk) begin
//        if (resend) begin
//            timer <= 0;
//            config_finished <= 0;
//        end else begin
//            if (timer < 32'h2000000) begin // 안정화 대기 시간 (약 0.6초)
//                timer <= timer + 1;
//                config_finished <= 0;
//            end else begin
//                config_finished <= 1'b1; // 설정 완료 신호 (LED U16 점등)
//            end
//        end
//    end

//    // SIOC/SIOD 핀 제어 (IDLE 상태 유지)
//    assign sioc = 1'b1;
//    assign siod = 1'bz;

//endmodule

//// ============================================================================
//// Module: top_level
//// ============================================================================
//module top_level(
//    input          clk100,
//    input          btnc,            // Reset / Resend Config
//    output         config_finished, // LED U16
    
//    // VGA Ports
//    output         vga_hsync,
//    output         vga_vsync,
//    output [3:0]   vga_r,
//    output [3:0]   vga_g,
//    output [3:0]   vga_b,
    
//    // OV7670 FIFO Interface
//    input          ov7670_pclk,
//    output         ov7670_xclk,
//    input          ov7670_vsync,
//    input          ov7670_href,
//    input  [7:0]   ov7670_data,
//    output         ov7670_sioc,
//    inout          ov7670_siod,
//    output         ov7670_pwdn,
//    output         ov7670_reset,
    
//    // FIFO Control (AL422B)
//    output         ov7670_wrst,
//    output         ov7670_rrst,
//    output         ov7670_wen,
//    output         ov7670_rclk,
//    output         ov7670_oe
//);

//    wire clk_vga, clk_camera;
//    wire activeArea;
//    reg  phase = 0;
//    reg [7:0] first_byte;

//    // 1. 초기 하드웨어 핀 설정
//    assign ov7670_oe    = 1'b0;    
//    assign ov7670_pwdn  = 1'b0;
//    assign ov7670_reset = 1'b1;

//    // 2. FIFO 쓰기 제어 (카메라 -> FIFO)
//    assign ov7670_wrst = ~ov7670_vsync; 
//    assign ov7670_wen  = ov7670_href;   

//    // 3. FIFO 읽기 제어 (FIFO -> VGA)
//    assign ov7670_rrst = ~vga_vsync;    
//    assign ov7670_rclk = clk_vga;       

//    // 4. 데이터 조합 로직 (Phase 반전 버전)
//// posedge를 negedge로 변경하여 데이터 샘플링 타이밍을 조절합니다.
//always @(negedge ov7670_pclk) begin 
//    if (ov7670_vsync == 1'b1) begin 
//        phase <= 1'b0;
//    end else if (ov7670_href) begin
//        if (phase == 1'b0) begin 
//            first_byte <= ov7670_data;
//            phase      <= 1'b1;
//        end else begin
//            phase      <= 1'b0;
//        end
//    end
//end

   
//// 5. VGA 출력 할당 (데이터 밀림 확인용)
//// 카메라가 320x240으로 보낼 경우를 대비해 데이터를 겹쳐서 출력해봅니다.
//assign vga_r = (activeArea) ? {ov7670_data[7:4]} : 4'd0; 
//assign vga_g = (activeArea) ? {ov7670_data[7:4]} : 4'd0;
//assign vga_b = (activeArea) ? {ov7670_data[7:4]} : 4'd0;
//    // 6. Clock Wizard 호출
//    clk_wiz_0 instance_name (
//        .clk_in1(clk100),
//        .clk_out1(clk_camera), // 50MHz
//        .clk_out2(clk_vga)     // 25MHz
//    );

//    // 7. VGA 타이밍 제어
//    vga_controller vga_inst (
//        .clk(clk_vga),
//        .hsync(vga_hsync),
//        .vsync(vga_vsync),
//        .activeArea(activeArea)
//    );

//    // 8. 카메라 컨트롤러
//    ov7670_controller ctrl_inst (
//        .clk(clk_camera),
//        .resend(btnc),
//        .config_finished(config_finished),
//        .sioc(ov7670_sioc),
//        .siod(ov7670_siod),
//        .xclk(ov7670_xclk)
//    );

//endmodule

//// ============================================================================
//// Module: vga_controller
//// ============================================================================
//module vga_controller(
//    input clk,
//    output reg hsync,
//    output reg vsync,
//    output activeArea
//);
//    reg [9:0] h_count = 0;
//    reg [9:0] v_count = 0;

//    always @(posedge clk) begin
//        if (h_count == 799) begin
//            h_count <= 0;
//            if (v_count == 524) v_count <= 0;
//            else v_count <= v_count + 1;
//        end else h_count <= h_count + 1;

//        hsync <= (h_count >= 656 && h_count < 752) ? 0 : 1;
//        vsync <= (v_count >= 490 && v_count < 492) ? 0 : 1;
//    end

//    assign activeArea = (h_count < 640 && v_count < 480);
//endmodule

//// ============================================================================
//// Module: ov7670_controller
//// ============================================================================
//module ov7670_controller(
//    input        clk,
//    input        resend,
//    output reg   config_finished,
//    output       sioc,
//    inout        siod,
//    output       xclk
//);
//    reg sys_xclk = 0;
//    always @(posedge clk) sys_xclk <= ~sys_xclk;
//    assign xclk = sys_xclk;

//    reg [31:0] timer = 0;
//    always @(posedge clk) begin
//        if (resend) begin
//            timer <= 0;
//            config_finished <= 0;
//        end else begin
//            if (timer < 32'h2000000) begin
//                timer <= timer + 1;
//                config_finished <= 0;
//            end else begin
//                config_finished <= 1'b1;
//            end
//        end
//    end

//    assign sioc = 1'b1;
//    assign siod = 1'bz;

//endmodule

//////////////////////////////////////////
module ov7670_init(
    input clk, reset,
    output reg sioc,
    inout siod,
    output reg done
);

reg [7:0] addr, value;
reg [7:0] rom [0:63];
reg [7:0] state;
reg sio_dir;
reg sio_out;

assign siod = (sio_dir) ? sio_out : 1'bz;

initial begin
    rom[0]  = 8'h12; rom[1]  = 8'h80; // Reset
    rom[2]  = 8'h12; rom[3]  = 8'h14; // RGB565 + VGA
    rom[4]  = 8'h40; rom[5]  = 8'h10; // RGB
    rom[6]  = 8'h3A; rom[7]  = 8'h04; // RGB565 mode
    rom[8]  = 8'h11; rom[9]  = 8'h01; // CLK prescaler
    rom[10] = 8'h0C; rom[11] = 8'h00; // PCLK normal
    rom[12] = 8'h8C; rom[13] = 8'h02; // Auto exposure
    rom[14] = 8'h13; rom[15] = 8'hE7; // Enable AGC/AWB/AEC
end

always @(posedge clk or posedge reset) begin
    if(reset) begin
        state <= 0;
        done <= 0;
    end else begin
        case(state)

        0: begin
            addr <= rom[0];
            value <= rom[1];
            state <= 1;
        end

        // Dummy SCCB pulse
        1: begin
            sioc <= 1;
            sio_dir <= 1;
            sio_out <= 0;
            state <= 2;
        end

        2: begin
            sioc <= 0;
            state <= 3;
        end

        3: begin
            state <= state + 1;
            if(state == 30)
                done <= 1;
        end

        endcase
    end
end

endmodule



module fifo_write (
    input pclk,
    input vsync,
    input href,
    input [7:0] d,
    output wrst,
    output wr,
    output reg [15:0] pixel,
    output reg pix_valid
);

reg byte_sel;

assign wrst = ~vsync;
assign wr   = (href) ? pclk : 1'b0;


always @(posedge pclk) begin

    if(!href) begin
        byte_sel  <= 0;
        pix_valid <= 0;
    end
    else begin

        pix_valid <= 0;   // 기본값

        if(byte_sel == 0) begin
            pixel[15:8] <= d;
            byte_sel <= 1;
        end
        else begin
            pixel[7:0] <= d;
            byte_sel <= 0;
            pix_valid <= 1;   // 픽셀 완성
        end
    end
end

endmodule



module vga_timing(
    input clk25,
    output reg hsync, vsync,
    output reg active,
    output reg [9:0] x, y
);

localparam H_VISIBLE = 640;
localparam H_FRONT   = 16;
localparam H_SYNC    = 96;
localparam H_BACK    = 48;
localparam H_TOTAL   = 800;

localparam V_VISIBLE = 480;
localparam V_FRONT   = 10;
localparam V_SYNC    = 2;
localparam V_BACK    = 33;
localparam V_TOTAL   = 525;

reg [9:0] hcnt = 0;
reg [9:0] vcnt = 0;

always @(posedge clk25) begin
    if(hcnt == H_TOTAL-1) begin
        hcnt <= 0;
        if(vcnt == V_TOTAL-1)
            vcnt <= 0;
        else
            vcnt <= vcnt + 1;
    end
    else begin
        hcnt <= hcnt + 1;
    end
end

always @(*) begin
    hsync =
        ~((hcnt >= H_VISIBLE + H_FRONT) &&
          (hcnt <  H_VISIBLE + H_FRONT + H_SYNC));

    vsync =
        ~((vcnt >= V_VISIBLE + V_FRONT) &&
          (vcnt <  V_VISIBLE + V_FRONT + V_SYNC));

    active = (hcnt < H_VISIBLE && vcnt < V_VISIBLE);

    x = hcnt;
    y = vcnt;
end

endmodule



module fifo_read(
    input clk25,
    input active,
    input [7:0] q,
    output reg rclk,
    output rrst,
    output reg [15:0] pixel
);

reg byte_sel;

assign rrst = 1'b0;

always @(posedge clk25) begin
    if(!active) begin
        rclk <= 0;
        byte_sel <= 0;
    end
    else begin
        rclk <= ~rclk;

        if(rclk == 1) begin
            if(byte_sel == 0)
                pixel[15:8] <= q;
            else
                pixel[7:0] <= q;

            byte_sel <= ~byte_sel;
        end
    end
end

endmodule



// ======================================================
//               ★ TOP MODULE (수정 완료)
//        Clocking Wizard 로 25MHz 생성
// ======================================================
module ov7670_fifo_vga_top(
    input clk100,
    input reset,

    // OV7670 + FIFO
    input pclk, vsync, href,
    input [7:0] d,

    output wrst, wr,
    output rrst, rclk,

    input  [7:0] q,

    // VGA Output
    output hsync, vsync_out,
    output [3:0] r,g,b
);

wire init_done;

ov7670_init INIT(
    .clk(clk100),
    .reset(reset),
    .done(init_done)
);


// ===============================================
// Clock Wizard : clk_out1 = 25MHz (pixel clock)
// ===============================================
wire clk25;

clk_wiz_0 clkgen (
    .clk_in1(clk100),
    .clk_out1(clk25)
    
);


// ===============================================
// FIFO Write (camera side)
// ===============================================
wire [15:0] cam_pixel;
wire pix_valid;

fifo_write FW(
    .pclk(pclk),
    .vsync(vsync),
    .href(href),
    .d(d),
    .wrst(wrst),
    .wr(wr),
    .pixel(cam_pixel),
    .pix_valid(pix_valid)
);


// ===============================================
// VGA Timing @ 25MHz
// ===============================================
wire active;
wire [9:0] x, y;

vga_timing VGA(
    .clk25(clk25),
    .hsync(hsync),
    .vsync(vsync_out),
    .active(active),
    .x(x),
    .y(y)
);


// ===============================================
// FIFO Read (VGA side)
// ===============================================
wire [15:0] vga_pixel;

fifo_read FR(
    .clk25(clk25),
    .active(active),
    .q(q),
    .rclk(rclk),
    .rrst(rrst),
    .pixel(vga_pixel)
);


// ===============================================
// RGB565 → RGB444 출력
// ===============================================
assign r = vga_pixel[15:12];
assign g = vga_pixel[10:7];
assign b = vga_pixel[4:1];

endmodule

