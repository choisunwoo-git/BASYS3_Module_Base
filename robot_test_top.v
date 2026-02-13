/*
[수정 제목: 자동 리셋 및 수동 제어권 격리가 적용된 통합 로봇 제어 시스템]
[날짜: 2026-02-05] [시간: 16:20]
[수정 내용 요약: 
 1. Power-on Reset(0.1초) 및 외부 btnC 통합 리셋 시스템 구축.
 2. btnR 토글을 통한 3단 운영 모드(IDLE, AUTO, MANUAL) 구현.
 3. MANUAL 모드 시 t_load_en을 0으로 강제 고정하여 시나리오 간섭 차단.
 4. sw[5:0], btnU, btnD를 u_dut에 직접 연결하여 수동 조작 복구.
 5. AUTO 모드 시 FND에 시나리오(step_cnt) 표시, MANUAL 시 u_dut FND 데이터 통과.]
*/

module robot_arm_test_top (
    input  wire clk,         // [W5] 100MHz
    input  wire btnC,        // [U18] 물리 리셋
    input  wire btnR,        // [T17] 모드 전환 토글
    input  wire btnU,        // [수동] 각도 증가
    input  wire btnD,        // [수동] 각도 감소
    input  wire [5:0] sw,    // [수동] 축 선택 스위치
    
    output wire [5:0] servo_pwm,
    output wire [5:0] axis_done,
    output wire all_done,
    output wire [6:0] seg,
    output wire [3:0] an,
    output wire dp
);

    // --- [1] 통합 리셋 및 모드 토글 로직 ---
    reg [23:0] por_counter = 24'd0;
    reg        internal_reset = 1'b1;
    always @(posedge clk) begin
        if (por_counter < 24'd10_000_000) begin
            por_counter <= por_counter + 24'd1;
            internal_reset <= 1'b1;
        end else internal_reset <= 1'b0;
    end
    wire sys_reset = btnC | internal_reset;

    reg [1:0] op_mode; // 0: IDLE, 1: AUTO, 2: MANUAL
    reg btnR_reg1, btnR_reg2;
    wire btnR_pedge = btnR_reg1 & ~btnR_reg2;
    always @(posedge clk) begin
        btnR_reg1 <= btnR;
        btnR_reg2 <= btnR_reg1;
    end

    always @(posedge clk) begin
        if (sys_reset) op_mode <= 2'd0;
        else if (btnR_pedge) begin
            if (op_mode == 2'd2) op_mode <= 2'd0;
            else op_mode <= op_mode + 2'd1;
        end
    end

    // --- [2] FSM 상태 및 제어 레지스터 ---
    localparam S_IDLE       = 3'd0;
    localparam S_PREP_DATA  = 3'd1;
    localparam S_LOAD_PULSE = 3'd2;
    localparam S_WAIT_DONE  = 3'd3;
    localparam S_NEXT_DELAY = 3'd4;

    reg [2:0]  curr_state;
    reg [3:0]  step_cnt;     
    reg [2:0]  axis_cnt;     
    reg [26:0] wait_timer;   

    reg [2:0]  t_axis_id;
    reg [7:0]  t_bus_val;  
    reg        t_load_en;

    // --- [3] 시나리오 골드 레퍼런스 데이터 ---
    always @(posedge clk) begin
        if (sys_reset) t_bus_val <= 8'd90;
        else begin
            case(step_cnt)
                4'd0: case(axis_cnt) 3'd0: t_bus_val <= 8'd40; 3'd1: t_bus_val <= 8'd80; 3'd2: t_bus_val <= 8'd70; 3'd3: t_bus_val <= 8'd90; 3'd4: t_bus_val <= 8'd90; default: t_bus_val <= 8'd90; endcase
                4'd1: case(axis_cnt) 3'd0: t_bus_val <= 8'd80; 3'd1: t_bus_val <= 8'd85; 3'd2: t_bus_val <= 8'd80; 3'd3: t_bus_val <= 8'd110; 3'd4: t_bus_val <= 8'd0; default: t_bus_val <= 8'd180; endcase
                4'd2: case(axis_cnt) 3'd0: t_bus_val <= 8'd120; 3'd1: t_bus_val <= 8'd90; 3'd2: t_bus_val <= 8'd90; 3'd3: t_bus_val <= 8'd130; 3'd4: t_bus_val <= 8'd90; default: t_bus_val <= 8'd90; endcase
                4'd3: case(axis_cnt) 3'd0: t_bus_val <= 8'd70; 3'd1: t_bus_val <= 8'd86; 3'd2: t_bus_val <= 8'd110; 3'd3: t_bus_val <= 8'd150; 3'd4: t_bus_val <= 8'd170; default: t_bus_val <= 8'd180; endcase
                4'd4: case(axis_cnt) 3'd0: t_bus_val <= 8'd100; 3'd1: t_bus_val <= 8'd70; 3'd2: t_bus_val <= 8'd95; 3'd3: t_bus_val <= 8'd130; 3'd4: t_bus_val <= 8'd90; default: t_bus_val <= 8'd90; endcase
                4'd5: case(axis_cnt) 3'd0: t_bus_val <= 8'd80; 3'd1: t_bus_val <= 8'd65; 3'd2: t_bus_val <= 8'd90; 3'd3: t_bus_val <= 8'd160; 3'd4: t_bus_val <= 8'd0; default: t_bus_val <= 8'd160; endcase
                4'd6: case(axis_cnt) 3'd0: t_bus_val <= 8'd40; 3'd1: t_bus_val <= 8'd70; 3'd2: t_bus_val <= 8'd80; 3'd3: t_bus_val <= 8'd130; 3'd4: t_bus_val <= 8'd90; default: t_bus_val <= 8'd90; endcase
                4'd7: case(axis_cnt) 3'd0: t_bus_val <= 8'd80; 3'd1: t_bus_val <= 8'd85; 3'd2: t_bus_val <= 8'd90; 3'd3: t_bus_val <= 8'd150; 3'd4: t_bus_val <= 8'd170; default: t_bus_val <= 8'd170; endcase
                4'd8: case(axis_cnt) 3'd0: t_bus_val <= 8'd130; 3'd1: t_bus_val <= 8'd90; 3'd2: t_bus_val <= 8'd70; 3'd3: t_bus_val <= 8'd130; 3'd4: t_bus_val <= 8'd90; default: t_bus_val <= 8'd90; endcase
                4'd9: case(axis_cnt) 3'd0: t_bus_val <= 8'd150; 3'd1: t_bus_val <= 8'd85; 3'd2: t_bus_val <= 8'd90; 3'd3: t_bus_val <= 8'd100; 3'd4: t_bus_val <= 8'd0; default: t_bus_val <= 8'd180; endcase
                default: t_bus_val <= 8'd90;
            endcase
        end
    end
// 이어지는 코드는 다음 셀에서 제공합니다.
// --- [4] Master Sequencer (AUTO 모드 제어) ---
    always @(posedge clk) begin
        if (sys_reset || (op_mode != 2'd1)) begin
            curr_state <= S_IDLE;
            step_cnt   <= 4'd0;
            axis_cnt   <= 3'd0;
            t_axis_id  <= 3'd0;
            t_load_en  <= 1'b0;
            wait_timer <= 27'd0;
        end else begin
            case (curr_state)
                S_IDLE: curr_state <= S_PREP_DATA;
                S_PREP_DATA: begin
                    t_axis_id <= axis_cnt;
                    t_load_en <= 1'b0;
                    curr_state <= S_LOAD_PULSE;
                end
                S_LOAD_PULSE: begin
                    t_load_en <= 1'b1;
                    if (axis_cnt == 3'd5) begin
                        axis_cnt <= 3'd0;
                        curr_state <= S_WAIT_DONE;
                    end else begin
                        axis_cnt <= axis_cnt + 3'd1;
                        curr_state <= S_PREP_DATA;
                    end
                end
                S_WAIT_DONE: begin
                    t_load_en <= 1'b0;
                    if (all_done) curr_state <= S_NEXT_DELAY;
                end
                S_NEXT_DELAY: begin
                    if (wait_timer >= 27'd50_000_000) begin
                        wait_timer <= 27'd0;
                        step_cnt <= (step_cnt == 4'd9) ? 4'd0 : step_cnt + 4'd1;
                        curr_state <= S_PREP_DATA;
                    end else wait_timer <= wait_timer + 27'd1;
                end
                default: curr_state <= S_IDLE;
            endcase
        end
    end

    // --- [5] FND 표시 로직 (AUTO 모드 전용) ---
    reg [6:0] auto_seg;
    always @(*) begin
        case(step_cnt)
            4'd0: auto_seg = 7'b1000000; 4'd1: auto_seg = 7'b1111001; 
            4'd2: auto_seg = 7'b0100100; 4'd3: auto_seg = 7'b0110000;
            4'd4: auto_seg = 7'b0011001; 4'd5: auto_seg = 7'b0010010;
            4'd6: auto_seg = 7'b0000010; 4'd7: auto_seg = 7'b1111000;
            4'd8: auto_seg = 7'b0000000; 4'd9: auto_seg = 7'b0010000;
            default: auto_seg = 7'b1111111;
        endcase
    end

    // --- [6] 제어 신호 및 하드웨어 입력 MUX ---
    // [중요] MANUAL 모드(2)에서는 m_load_en을 반드시 0으로 고정하여 시나리오 간섭 차단
    wire [2:0] m_axis_id = (op_mode == 2'd1) ? t_axis_id : 3'd0;
    wire [7:0] m_bus_val = (op_mode == 2'd1) ? t_bus_val : 8'd0;
    wire       m_load_en = (op_mode == 2'd1) ? t_load_en : 1'b0; // 매뉴얼 모드 시 0 고정

    wire [5:0] m_sw      = (op_mode == 2'd2) ? sw   : 6'b0;
    wire       m_btnU    = (op_mode == 2'd2) ? btnU : 1'b0;
    wire       m_btnD    = (op_mode == 2'd2) ? btnD : 1'b0;

    // --- [7] 시스템 톱 인스턴스화 ---
    wire [6:0] dut_seg;
    wire [3:0] dut_an;
    robot_arm_system_top u_dut (
        .clk(clk), .sw(m_sw), .btnU(m_btnU), .btnD(m_btnD), .btnC(sys_reset),
        .axis_id(m_axis_id), .bus_val_8bit(m_bus_val), .load_en(m_load_en),
        .led(), .servo_pwm(servo_pwm), .seg(dut_seg), .an(dut_an), .dp(dp),
        .axis_done(axis_done), .all_done(all_done)
    );

    // --- [8] 출력 최종 MUX (모드별 FND 분기) ---
    assign seg = (op_mode == 2'd1) ? auto_seg : dut_seg;
    assign an  = (op_mode == 2'd1) ? 4'b1110   : dut_an;

endmodule