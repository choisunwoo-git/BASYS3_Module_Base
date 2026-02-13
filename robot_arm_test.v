/*
[수정 제목: 하단 축 가중치 기반 진동 억제 및 2배 저속 제어 적용]
[날짜: 2026-02-05] [시간: 20:20]
[수정 내용 요약:
 1. 0번 축(Base) 기준 최저 속도를 기존 350만에서 750만 틱으로 2배 이상 감속.
 2. motion_profile_unit에 axis_id를 추가하여 축별로 차등 가중치(Speed Delay) 적용.
 3. 하단 축일수록 더 촘촘한 펄스 간격을 유지하여 상단으로의 진동 전파(Whip Effect) 차단.
 4. 기존 동기화기, 초기값, PWM 및 FND 로직은 골드 레퍼런스 100% 유지.]
*/

module robot_arm_system_top (
    input  wire clk,                // [W5] 100MHz
    input  wire [5:0] sw,           // [V17,V16,W16,W17,W15,V15] 스위치: 관절 선택
    input  wire btnU, btnD, btnC,   // [T18,U17,U18] 각도 조절 및 리셋/이동트리거
    
    // --- 신규 추가된 버스 인터페이스 (Pmod JB, JC 활용) ---
    input  wire [2:0] axis_id,      // [JB 1,2,3] 버스 제어용 축 ID (0~5)
    input  wire [7:0] bus_val_8bit, // [JC 1-8] 버스 제어용 1도 단위 각도 (8-bit)
    input  wire load_en,            // [JB 4] 버스 데이터 로드 신호
    
    output wire [5:0] led,          // [U16,E19,U19,V19,W18,U15] 선택된 관절 LED
    output wire [5:0] servo_pwm,    // [J1,L2,J2,G2,A14,A16] PWM 출력
    output wire [6:0] seg,          // [W7,W6,U8,V8,U5,V5,U7] FND
    output wire [3:0] an,           // [U2,U4,V4,W4] FND Digit
    output wire dp,                  // [V7] FND DP
    output wire [5:0] axis_done,    // [U14,V14,V13,V3,W3,U3] 각 축별 완료 신호
    output wire all_done            // [L1] 전체 완료 신호
);

    // --- [1] 입력 동기화 및 에지 디텍터 섹션 ---
    reg [5:0] sw_sync_0, sw_sync_1;
    reg btnU_sync_0, btnU_sync_1;
    reg btnD_sync_0, btnD_sync_1;
    reg btnC_sync_0, btnC_sync_1;
    reg load_en_sync_0, load_en_sync_1, load_en_sync_2;
    reg btnC_sync_2;
    reg [2:0] axis_id_sync_0, axis_id_sync_1;
    reg [7:0] bus_val_sync_0, bus_val_sync_1;

    always @(posedge clk) begin
        sw_sync_0 <= sw; sw_sync_1 <= sw_sync_0;
        btnU_sync_0 <= btnU; btnU_sync_1 <= btnU_sync_0;
        btnD_sync_0 <= btnD; btnD_sync_1 <= btnD_sync_0;
        btnC_sync_0 <= btnC; btnC_sync_1 <= btnC_sync_0; btnC_sync_2 <= btnC_sync_1;
        load_en_sync_0 <= load_en; load_en_sync_1 <= load_en_sync_0; load_en_sync_2 <= load_en_sync_1;
        axis_id_sync_0 <= axis_id; axis_id_sync_1 <= axis_id_sync_0;
        bus_val_sync_0 <= bus_val_8bit; bus_val_sync_1 <= bus_val_sync_0;
    end

    wire load_en_edge = load_en_sync_1 && !load_en_sync_2; // load_en 상승 에지
    wire btnC_edge   = btnC_sync_1 && !btnC_sync_2;     // btnC 상승 에지

    // --- 내부 메모리 및 신호 ---
    reg [8:0] target_angle_mem [0:5]; // 목표 각도 (0.5도 단위)
    wire [8:0] current_angles [0:5];  // 가감속 중인 현재 각도
    reg [27:0] btn_tick;
    integer j;

    // 축별 소프트 리미트 (하드웨어 보호용 0.5도 단위)
    wire [8:0] L_MIN [0:5]; wire [8:0] L_MAX [0:5];
    assign L_MIN[0]=9'd20;  assign L_MAX[0]=9'd340;
    assign L_MIN[1]=9'd60;  assign L_MAX[1]=9'd300;
    assign L_MIN[2]=9'd40;  assign L_MAX[2]=9'd320;
    assign L_MIN[3]=9'd0;   assign L_MAX[3]=9'd360;
    assign L_MIN[4]=9'd0;   assign L_MAX[4]=9'd360;
    assign L_MIN[5]=9'd180; assign L_MAX[5]=9'd360;

    assign led = sw_sync_1;
    assign dp = 1'b1;
    reg [8:0] bus_05;

    // --- 초기값 및 통합 목표 제어 로직 ---
    always @(posedge clk) begin
        if (btnC_edge) begin
            // 초기값 (0.5도 단위): 160, 100, 260, 300, 180, 220
            target_angle_mem[0] <= 9'd160; target_angle_mem[1] <= 9'd100;
            target_angle_mem[2] <= 9'd260; target_angle_mem[3] <= 9'd300;
            target_angle_mem[4] <= 9'd180; target_angle_mem[5] <= 9'd220;
            btn_tick <= 0;
        end else begin
            // 1. 버스 명령 로직
            if (load_en_edge && axis_id_sync_1 < 6) begin
                bus_05 = bus_val_sync_1 << 1;
                if (bus_05 < L_MIN[axis_id_sync_1])      target_angle_mem[axis_id_sync_1] <= L_MIN[axis_id_sync_1];
                else if (bus_05 > L_MAX[axis_id_sync_1]) target_angle_mem[axis_id_sync_1] <= L_MAX[axis_id_sync_1];
                else                                     target_angle_mem[axis_id_sync_1] <= bus_05;
            end

            // 2. 물리 버튼 제어
            btn_tick <= btn_tick + 1;
            if (btn_tick >= 3500000) begin 
                btn_tick <= 0;
                for (j = 0; j < 6; j = j + 1) begin
                    if (sw_sync_1[j]) begin
                        if (btnU_sync_1 && target_angle_mem[j] < L_MAX[j]) 
                            target_angle_mem[j] <= target_angle_mem[j] + 1;
                        else if (btnD_sync_1 && target_angle_mem[j] > L_MIN[j]) 
                            target_angle_mem[j] <= target_angle_mem[j] - 1;
                    end
                end
            end
        end
    end

    // --- 병렬 가감속 모션 제어기 및 PWM ---
    assign all_done = &axis_done;
    genvar k;
    generate
        for (k = 0; k < 6; k = k + 1) begin : axis_control
            motion_profile_unit u_motion (
                .clk(clk), .rst(btnC_sync_1),
                .axis_id(k[2:0]), // 축 ID 전달하여 가중치 적용
                .target_angle(target_angle_mem[k]),
                .current_angle_out(current_angles[k]),
                .done(axis_done[k])
            );
            mg996r_pwm_core_0_5deg u_pwm (
                .clk(clk),
                .angle_half(current_angles[k]),
                .pwm_out(servo_pwm[k])
            );
        end
    endgenerate

    // --- FND 디스플레이 로직 (골드 레퍼런스 유지) ---
    reg [3:0] active_joint;
    reg [7:0] display_angle;
    always @(*) begin
        active_joint = 0; display_angle = 0;
        for (j = 0; j < 6; j = j + 1) begin
            if (sw_sync_1[j]) begin
                active_joint = j + 1;
                display_angle = current_angles[j] >> 1;
            end
        end
    end

    reg [11:0] bcd_data;
    integer b;
    always @(*) begin
        bcd_data = 0;
        for (b = 7; b >= 0; b = b - 1) begin
            if (bcd_data[3:0] >= 5) bcd_data[3:0] = bcd_data[3:0] + 3;
            if (bcd_data[7:4] >= 5) bcd_data[7:4] = bcd_data[7:4] + 3;
            if (bcd_data[11:8] >= 5) bcd_data[11:8] = bcd_data[11:8] + 3;
            bcd_data = {bcd_data[10:0], display_angle[b]};
        end
    end

    fnd_driver u_fnd (.clk(clk), .digit1(active_joint), .digit2(bcd_data[11:8]), .digit3(bcd_data[7:4]), .digit4(bcd_data[3:0]), .seg(seg), .an(an));
endmodule

// ==========================================================
// 가감속 모션 프로필 유닛 (축별 가중치 적용 수정본)
// ==========================================================
module motion_profile_unit (
    input  wire clk,
    input  wire rst,
    input  wire [2:0] axis_id,       // 축 식별 포트 추가
    input  wire [8:0] target_angle,
    output reg  [8:0] current_angle_out,
    output reg  done
);
    reg [31:0] step_timer;
    reg [28:0] speed_delay;
    wire [8:0] dist = (target_angle > current_angle_out) ? (target_angle - current_angle_out) : (current_angle_out - target_angle);

    always @(posedge clk) begin
        if (rst) begin
            done <= 1'b1;
            step_timer <= 0;
            if (current_angle_out == 0) current_angle_out <= target_angle; 
        end else begin
            if (current_angle_out != target_angle) begin
                done <= 1'b0;
                
                // --- 축별 하중 가중치 및 2배 저속 제어 로직 ---
                if (axis_id == 3'd0) begin // 0번 축 (Base): 기존 대비 2배+ 저속
                    if (dist > 60)      speed_delay <= 28'd5000000;
                    else if (dist > 20) speed_delay <= 28'd7000000;
                    else                speed_delay <= 28'd9500000; // 지시사항: 350만의 2배 이상
                end 
                else if (axis_id == 3'd1 || axis_id == 3'd2) begin // 1~2번 축: 중속 가중치
                    if (dist > 60)      speed_delay <= 28'd4200000;
                    else if (dist > 20) speed_delay <= 28'd5500000;
                    else                speed_delay <= 28'd7000000;
                end
                else begin // 3~5번 축 (Wrist): 기존 속도 유지
                    if (dist > 60)      speed_delay <= 28'd3500000;
                    else if (dist > 20) speed_delay <= 28'd4500000;
                    else                speed_delay <= 28'd6500000;
                end

                if (step_timer >= speed_delay) begin
                    step_timer <= 0;
                    if (current_angle_out < target_angle) current_angle_out <= current_angle_out + 1;
                    else current_angle_out <= current_angle_out - 1;
                end else step_timer <= step_timer + 1;
            end else begin
                done <= 1'b1;
                step_timer <= 0;
            end
        end
    end
endmodule

// ==========================================================
// 0.5도 정밀 PWM 코어 (원본 유지)
// ==========================================================
module mg996r_pwm_core_0_5deg (
    input  wire clk,
    input  wire [8:0] angle_half,
    output reg  pwm_out
);
    reg [20:0] counter;
    wire [19:0] pulse_width = 60000 + (angle_half * 500);

    always @(posedge clk) begin
        if (counter >= 1999999) counter <= 0;
        else counter <= counter + 1;
        pwm_out <= (counter < pulse_width);
    end
endmodule

// ==========================================================
// FND 드라이버 (원본 유지)
// ==========================================================
module fnd_driver (
    input  wire clk,
    input  wire [3:0] digit1, digit2, digit3, digit4,
    output reg  [6:0] seg,
    output reg  [3:0] an
);
    reg [16:0] scan_cnt;
    reg [3:0] hex_to_decode;

    always @(posedge clk) scan_cnt <= scan_cnt + 1;

    always @(*) begin
        case (scan_cnt[16:15])
            2'b00: begin an = 4'b0111; hex_to_decode = digit1; end
            2'b01: begin an = 4'b1011; hex_to_decode = digit2; end
            2'b10: begin an = 4'b1101; hex_to_decode = digit3; end
            2'b11: begin an = 4'b1110; hex_to_decode = digit4; end
            default: begin an = 4'b1111; hex_to_decode = 4'h0; end
        endcase
    end

    always @(*) begin
        case (hex_to_decode)
            4'h0: seg = 7'b1000000; 4'h1: seg = 7'b1111001;
            4'h2: seg = 7'b0100100; 4'h3: seg = 7'b0110000;
            4'h4: seg = 7'b0011001; 4'h5: seg = 7'b0010010;
            4'h6: seg = 7'b0000010; 4'h7: seg = 7'b1111000;
            4'h8: seg = 7'b0000000; 4'h9: seg = 7'b0010000;
            default: seg = 7'b1111111;
        endcase
    end
endmodule