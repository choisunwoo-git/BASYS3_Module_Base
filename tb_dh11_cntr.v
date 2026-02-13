`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/17/2025 02:03:09 PM
// Design Name: 
// Module Name: tb_dh11_cntr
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


//테스트 벤치 
module tb_dh11_cntr();
    
    localparam [7:0] humi_value = 8'd70;    //습도 70%
    localparam [7:0] tmpr_value = 8'd25;
    localparam [7:0] check_sum = humi_value + tmpr_value;
    localparam [39:0] data = {humi_value, 8'd0,tmpr_value, 8'd0, check_sum};
    
    
    
    //tri1 풀업, 선상이면 0,1 인피던스 
    //풀다운 이면 
    reg clk, reset_p;
    tri1 dht11_data;
    wire [7:0] humidity, temperature;
    
    
    //inout이기 떄문에 그냥 사용불가 
    reg dout, wr_e;
    assign dht11_data = wr_e ? dout : 'bz;
    //참이면 dout 거짓이면 인피던스 
    
    dht11_cntr DUT(
                    clk, 
                    reset_p,
                    dht11_data,
                    humidity, 
                    temperature);
        
    //변수만 선정 괄호 안하고 변수만 입력시 변수 지정
    //순서대로 지정이 자동으로 됨
    //예시로 을 이용해서 지정하면 상관이 없지만
    //현재.을 사용 안하고 했기 때문에 순서대로 자동으로 연결됨 
    //중간에 다른것을 안쓰는게 있을경우 wire라도 사용해서 줘야함
    //중간에 있을경우 꼬임 
    
    initial begin
        clk = 0;
        reset_p = 1;
        
        //이미 인피던스 이기 때문에 초기화 값을 사용 않해도됨
        wr_e = 0;
        dout = 0;
    end
    
    always #5 clk = ~clk;
    
    integer i;
    initial begin
        #10;
        reset_p = 0; #10;
        wait(!dht11_data);      //0을 기다림
        wait(dht11_data);       //1이되길 기다림 
        //20~40us 올랐다가 0을 줘야지
        #20_000;
        dout = 0; wr_e = 1; #80_000;        //80us대기
        wr_e = 0;   //풀업 
        #80_000;        //80us
        //응답비트 보냄 이다음 데이터 
        //로우로 50us
        wr_e = 1;
        for(i=0; i<40; i = i+1)begin
            dout = 0;
            
            #50_000;
            dout = 1;       //data전송 
            if(data[39-i])#70_000;
            else #27_000;
        end
        dout = 0; #10;
        //data다 보낸후 0줬다가 풀업 더이사 손안됨 컨트롤 에게 보냄 
        //데이터 다 보낸후 값을 0을 출력해야함 
        wr_e = 0;
        #1000;  //1us
        $stop;
    end
    
endmodule
