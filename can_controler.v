module can_core_minimal (
  input  wire        clk,
  input  wire        rst_n,

  input  wire        enable,
  input  wire        sw_reset,

  input  wire [31:0] bitcfg,       // 나중에 비트 타이밍/샘플 포인트 설정
  input  wire [10:0] filter_id,    // 수신 ID 필터(11-bit)

  // TX command
  input  wire        tx_req,
  input  wire [10:0] tx_id,
  input  wire [3:0]  tx_dlc,
  input  wire [31:0] tx_data0,
  input  wire [31:0] tx_data1,

  // PHY pins
  input  wire        can_rx,
  output wire        can_tx,

  // RX result
  output reg         rx_valid,
  output reg  [10:0] rx_id,
  output reg  [3:0]  rx_dlc,
  output reg  [31:0] rx_data0,
  output reg  [31:0] rx_data1,

  // status
  output reg         tx_busy,
  output reg         tx_done,
  output reg         crc_ok,
  output reg         ack_seen
);

  // ============================================================
  // NOTE:
  // 여기에 아래 블록들을 추가해서 "진짜 CAN"로 완성하면 됨
  // - bit timing generator
  // - RX FSM (SOF/ID/DLC/DATA/CRC/ACK/EOF + destuff)
  // - TX FSM (stuff + CRC + arbitration + ACK 관찰)
  // ============================================================

  // 임시: 라인 유휴(recessive=1) 유지
  assign can_tx = 1'b1;

  // 임시 동작(통합 테스트용):
  // - tx_req 들어오면 tx_busy 1로 몇 클럭 유지 후 tx_done 발생
  // - rx_valid는 아직 생성 안 함 (실제 RX FSM에서 생성)
  reg [7:0] tx_cnt;

  always @(posedge clk) begin
    if(!rst_n) begin
      rx_valid <= 1'b0;
      rx_id    <= 11'd0;
      rx_dlc   <= 4'd0;
      rx_data0 <= 32'd0;
      rx_data1 <= 32'd0;

      tx_busy  <= 1'b0;
      tx_done  <= 1'b0;
      crc_ok   <= 1'b0;
      ack_seen <= 1'b0;
      tx_cnt   <= 8'd0;
    end else begin
      if(sw_reset || !enable) begin
        rx_valid <= 1'b0;
        tx_busy  <= 1'b0;
        tx_done  <= 1'b0;
        crc_ok   <= 1'b0;
        ack_seen <= 1'b0;
        tx_cnt   <= 8'd0;
      end else begin
        tx_done <= 1'b0;  // 펄스

        // 임시 TX busy/done 시뮬레이션
        if(!tx_busy && tx_req) begin
          tx_busy <= 1'b1;
          tx_cnt  <= 8'd50;   // 임시 지연
        end else if(tx_busy) begin
          if(tx_cnt != 0) tx_cnt <= tx_cnt - 1;
          else begin
            tx_busy <= 1'b0;
            tx_done <= 1'b1;
          end
        end

        // 임시 RX: 아직 미구현 → rx_valid는 실제 RX FSM에서 set
        // rx_valid <= ...
      end
    end
  end

endmodule
