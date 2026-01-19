`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/19/2025 03:09:39 PM
// Design Name: 
// Module Name: x_mas_but_solo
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

// 탑모듈 추가 완료

module Pump(
    input clk, reset_p,
    input Pump_Trig,
    output Pump_Out
);

    reg [9:0] PWM_DUTY = 500; // 펌프 속도 조절용
    wire pwm;
        
    x_mas_pwm X_PWM(clk, reset_p, PWM_DUTY, pwm);
    
    assign Pump_Out = Pump_Trig ? pwm : 1'b0;
    
endmodule

// 탑모듈 추가 완료

module YG_Control(
    input clk, reset_p,
    input [4:0] emotion_state,
    input [3:0] Alchol_Stack,
    output YG
);

    parameter   E_NOMAL = 5'b00_001;    // off
    parameter   E_HAPPY = 5'b00_010;    // on
    parameter   E_ANGRY = 5'b00_100;    // falsh
    parameter   E_SAD   = 5'b01_000;
    parameter   E_DIZZY = 5'b10_000;

    reg [9:0] PWM_DUTY_MAX;       // fade mode duty check
    reg [9:0] PWM_DUTY;

    wire pwm;

    assign YG = pwm;
    
    x_mas_pwm X_PWM(clk, reset_p, PWM_DUTY, pwm);

    reg [3:0] YG_STATE;

    always@(posedge clk, posedge reset_p)begin
        if(reset_p) YG_STATE <= 0;
        else YG_STATE <= Alchol_Stack;
    end

    always@(posedge clk, posedge reset_p)begin
        if(reset_p)begin
            PWM_DUTY_MAX <= 0;
        end
        else begin
            case(YG_STATE)
                0: PWM_DUTY <= 100;
                1: PWM_DUTY <= 200;
                2: PWM_DUTY <= 300;
                3: PWM_DUTY <= 400;
                4: PWM_DUTY <= 500;
                5: PWM_DUTY <= 600;
                6: PWM_DUTY <= 700;
                7: PWM_DUTY <= 800;
                8: PWM_DUTY <= 900;
                9: PWM_DUTY <= 1000;
            endcase
        end
    end

endmodule

// 탑모듈 추가 완료

module LED_Control(
    input clk, reset_p,
    input [4:0] emotion_state,
    input [3:0] Alchol_Stack,
    output [4:0] led
);
    // Alchol_Stack 0 ~ 9단계
    parameter   E_NOMAL = 5'b00_001;    // off
    parameter   E_HAPPY = 5'b00_010;    // on
    parameter   E_ANGRY = 5'b00_100;    // falsh
    parameter   E_SAD   = 5'b01_000;
    parameter   E_DIZZY = 5'b10_000;

    parameter L_OFF     = 5'b00_001;
    parameter L_ON      = 5'b00_010;
    parameter L_FLASH   = 5'b00_100;
    // 0.1 ~ 1.0 초까지 0.1초 간격으로 모드
    // 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0
    parameter L_FADE    = 5'b01_000;
    // duty 100 / 200 / 300 / 400 / 500 /600 ~ 1000
    parameter L_SHIFT   = 5'b10_000;

    wire clk_msec_pedge, clk_msec_nedge;
    wire clk_msec;



    reg [9:0] PWM_DUTY_MAX;       // fade mode duty check
    reg [9:0] PWM_DUTY;

    reg PWM_En;               // pwm en


    reg [9:0] On_Off_MAX;   // flash mode time check
    reg [9:0] On_Off_Count;   // flash mode time count
    reg Toggle_Flag;

    reg On_Off_Count_En;    // Counter en

    reg [4:0] STATE;    

    reg [4:0]  led_reg;
    reg [15:0]  led_shift_reg;
    wire pwm;

    x_mas_ms_clk X_MS(clk, reset_p,clk_msec, clk_msec_nedge, clk_msec_pedge);
    x_mas_pwm X_PWM(clk, reset_p, PWM_DUTY, pwm);

    // STATE 변경 + Alchol State 변경
    always@(posedge clk, posedge reset_p)begin
        if(reset_p)begin
            STATE <= L_OFF;
            PWM_DUTY_MAX <= 0;
            On_Off_MAX <= 0;
        end
        else begin
        //    state
            case(emotion_state)
                E_NOMAL: begin
                    STATE <= L_OFF;
                end
                E_HAPPY: begin
                    STATE <= L_ON;
                 end
                E_ANGRY: begin
                    STATE <= L_FLASH;
                end
                E_SAD  : begin
                    STATE <= L_FADE;
                 end 
                E_DIZZY: begin
                    STATE <= L_SHIFT;
                end
         endcase
         //   alchol
         case(Alchol_Stack)
            4'd0 : begin
                PWM_DUTY_MAX <= 100;
                On_Off_MAX <= 200;
            end
            4'd1 : begin
                PWM_DUTY_MAX <= 200;
                On_Off_MAX <= 300;
            end
            4'd2 : begin
                PWM_DUTY_MAX <= 300;
                On_Off_MAX <= 400;
            end
            4'd3 : begin
                PWM_DUTY_MAX <= 400;
                On_Off_MAX <= 500;
            end
            4'd4 : begin
                PWM_DUTY_MAX <= 500;
                On_Off_MAX <= 600;
            end
            4'd5 : begin
                PWM_DUTY_MAX <= 600;
                On_Off_MAX <= 700;
            end
            4'd6 : begin
                PWM_DUTY_MAX <= 700;
                On_Off_MAX <= 800;
            end
            4'd7 : begin
                PWM_DUTY_MAX <= 800;
                On_Off_MAX <= 900;
            end
            4'd8 : begin
                PWM_DUTY_MAX <= 900;
                On_Off_MAX <= 1000;
            end
            4'd9 : begin
                PWM_DUTY_MAX <= 1000;
                On_Off_MAX <= 1500;
            end
            default : begin
                PWM_DUTY_MAX <= 0;
                On_Off_MAX <= 2000;
            end
         endcase
        end
    end

    reg Rise_Fall; // fade용 플래그
    // counter 모음
   always@(posedge clk, posedge reset_p)begin
        if(reset_p)begin
            On_Off_Count <= 0;
            PWM_DUTY <= 0;
            Toggle_Flag <= 0;
            Rise_Fall <= 1;
        end
        else begin
            // // Flash 
            if(On_Off_Count_En)begin
                if(clk_msec_pedge)begin// 1ms가 지남
                    if(On_Off_Count >= On_Off_MAX)begin
                        On_Off_Count <= 0;
                        Toggle_Flag <= 1;
                    end
                    else begin
                        On_Off_Count <= On_Off_Count + 1;
                        Toggle_Flag <= 0;
                    end
                end
                else Toggle_Flag <=  0; 
            end
            else begin
                On_Off_Count <= 0;
                Toggle_Flag <=  0; 
            end
            // FADE
            if(PWM_En)begin
                if(clk_msec_pedge)begin
                    if(Rise_Fall)begin 
                        if(PWM_DUTY >= PWM_DUTY_MAX)begin
                            //PWM_DUTY <= 0;
                            Rise_Fall <= 0;
                        end
                        else PWM_DUTY <= PWM_DUTY + 1;
                    end
                    else begin  // fall
                        if(PWM_DUTY == 0)   Rise_Fall <= 1;
                        else PWM_DUTY <= PWM_DUTY - 1;
                    end
                    
                end
            end
            else PWM_DUTY <= 0;
        end
   end



    // STATE별 동작
    always@(posedge clk, posedge reset_p)begin
        if(reset_p)begin
            led_reg <= 16'h0000;
            On_Off_Count_En <= 0;
            PWM_En <= 0;
            led_shift_reg <= 16'h0001;
        end

        else begin
            case(STATE)
                L_OFF: begin
                    PWM_En <= 0;
                    On_Off_Count_En <= 0;
                    led_reg <= 5'h00;
                end
                L_ON: begin
                    PWM_En <= 0;
                    On_Off_Count_En <= 0;
                    led_reg <= 5'h1f;
                 end
                L_FLASH: begin
                    PWM_En <= 0;
                    On_Off_Count_En <= 1;
                    if(Toggle_Flag) led_reg <= ~led_reg;
                end
                L_FADE  : begin
                    PWM_En <= 1;
                    On_Off_Count_En <= 0;
                    led_reg <= {5{pwm}};    // 1bit > 16비트로 펌핑
                end 
                L_SHIFT: begin
                    PWM_En <= 0;
                    On_Off_Count_En <= 1;
                    if(Toggle_Flag) led_shift_reg <= {led_shift_reg[3:0],led_shift_reg[4]};

                end
                default: begin
                    PWM_En <= 0;
                    On_Off_Count_En <= 0;
                    led_reg <= 5'h00;
                end
         endcase

        end
    
    end
    
    assign led = (STATE != L_SHIFT) ? led_reg : led_shift_reg;
    
endmodule



module x_mas_pwm(
    input clk, reset_p,
    input [9:0] duty, // 0~ 1023
    output reg pwm
);
    parameter SYS_CLK_FREQ = 100_000_000;   //.100Mhz
    parameter PWM_FREQ = 1_000;    // 1Khz
    parameter DUTY_STEP = 1000;    // duty 1000이 max 
    parameter temp = SYS_CLK_FREQ / (PWM_FREQ * DUTY_STEP) / 2 - 1;

    integer cnt;

    reg pwm_freqXstep;  // pwm용 내부 클럭

    always@(posedge clk, posedge reset_p)begin
        if(reset_p)begin
            cnt <= 0;
            pwm_freqXstep <= 0;
        end
        else begin
            if(cnt >= temp)begin
                cnt <= 0;
                pwm_freqXstep <= ~ pwm_freqXstep;
            end
            else cnt <= cnt + 1;
        end
    end

    wire pwm_freqXstep_pedge;
    
    integer cnt_duty;

    edge_detector_n ed(clk,reset_p, pwm_freqXstep, pwm_freqXstep_pedge);

    always@(posedge clk, posedge reset_p)begin
        if(reset_p)begin
            cnt_duty <= 0;
            pwm <= 0;
        end
        else if(pwm_freqXstep_pedge)begin
            if(cnt_duty >= DUTY_STEP - 1) cnt_duty <= 0;
            else cnt_duty <= cnt_duty + 1;
            if(cnt_duty < duty) pwm <= 1;
            else pwm <= 0;
        end
    end

endmodule

module edge_detector_p(
    input clk, reset_p,
    input cp,
    output p_edge, n_edge); 

    reg ff_cur, ff_old;

    always @(posedge clk, posedge reset_p)begin
        if(reset_p)begin
            ff_cur <= 0;
            ff_old <= 0;
        end
        else begin
            ff_old = ff_cur;
            ff_cur = cp;
        end
    end

    assign p_edge = ({ff_cur, ff_old} == 2'b10) ? 1 : 0;
    assign n_edge = ({ff_cur, ff_old} == 2'b01) ? 1 : 0;

endmodule


module edge_detector_n(
    input clk, reset_p,
    input cp,
    output p_edge, n_edge); 

    reg ff_cur, ff_old;

    always @(negedge clk, posedge reset_p)begin
        if(reset_p)begin
            ff_cur <= 0;
            ff_old <= 0;
        end
        else begin
            ff_old = ff_cur;
            ff_cur = cp;
        end
    end

    assign p_edge = ({ff_cur, ff_old} == 2'b10) ? 1 : 0;
    assign n_edge = ({ff_cur, ff_old} == 2'b01) ? 1 : 0;

endmodule


module x_mas_us_clk(
    input clk, reset_p,
    output reg clk_usec,
    output clk_usec_nedge, clk_usec_pedge
);

    reg [31:0] cnt_sysclk;

    always@(posedge clk, posedge reset_p)begin
        if(reset_p)begin
            cnt_sysclk = 0;
            clk_usec = 0;
        end
        else begin
            if(cnt_sysclk >= 49)begin
                cnt_sysclk = 0;
                clk_usec = ~ clk_usec;
            end
            else cnt_sysclk =  cnt_sysclk + 1;
        end
    end

    edge_detector_n ed(.clk(clk), .reset_p(reset_p), .cp(clk_usec),
                       .p_edge(clk_usec_pedge), .n_edge(clk_usec_nedge)); 

endmodule


module x_mas_ms_clk(
    input clk, reset_p,
    output reg clk_msec,
    output clk_msec_nedge, clk_msec_pedge
);

    reg [31:0] cnt_sysclk;
    
    always@(posedge clk, posedge reset_p)begin
        if(reset_p)begin
            cnt_sysclk = 0;
            clk_msec = 0;
        end
        else begin
            if(cnt_sysclk >= 49999)begin
                cnt_sysclk = 0;
                clk_msec = ~ clk_msec;
            end
            else cnt_sysclk =  cnt_sysclk + 1;
        end
    end

    edge_detector_n ed(.clk(clk), .reset_p(reset_p), .cp(clk_msec),
                       .p_edge(clk_msec_pedge), .n_edge(clk_msec_nedge)); 

endmodule

// 탑모듈 추가 완료

module Ultra_Sonic(
    input clk, reset_p,
    input echo,
    output reg trig,
    output reg [8:0] distance_cm
);

    localparam time_1cm = 58;
    
    integer cnt_sysclk, cnt_sysclk0, cnt_usec;
    reg count_usec_en;
    reg [8:0] cnt_cm;

    always@(posedge clk, posedge reset_p)begin
        if(reset_p)begin
            cnt_sysclk0 = 0;
            cnt_usec = 0;
            cnt_cm = 0;
        end
        else  if(count_usec_en)begin
            if(cnt_sysclk0 >= 99)begin
                cnt_sysclk0 = 0;
                if(cnt_usec >= time_1cm - 1)begin
                    cnt_usec = 0;
                    cnt_cm = cnt_cm + 1;
                end
                else cnt_usec = cnt_usec + 1;
            end
            else cnt_sysclk0 = cnt_sysclk0 + 1;
        end
        else begin
            cnt_sysclk0 = 0;
            cnt_usec = 0;
            cnt_cm = 0;
        end
    end 
    
    always@(posedge clk) cnt_sysclk = cnt_sysclk + 1;
    
    wire cnt_26_pedge, cnt_9_pedge;
    edge_detector_n ed_26( .clk(clk), .reset_p(reset_p), .cp(cnt_sysclk[24]), .p_edge(cnt_26_pedge));
    edge_detector_n ed_09( .clk(clk), .reset_p(reset_p), .cp(cnt_sysclk[9]), .p_edge(cnt_9_pedge));
    
    always@(posedge clk, posedge reset_p)begin
        if(reset_p)begin
            trig = 0;
        end
        else if(cnt_26_pedge)trig = 1;
        else if(cnt_9_pedge) trig = 0;      
    end
    
    wire echo_pedge, echo_nedge;
    
    edge_detector_n ed_echo( .clk(clk), .reset_p(reset_p), .cp(echo), .p_edge(echo_pedge), .n_edge(echo_nedge));
    
    
    
    always@(posedge clk, posedge reset_p)begin
        if(reset_p)begin
            count_usec_en = 0;
            distance_cm = 0;
        end
        else begin
            if(echo_pedge)begin
                count_usec_en = 1;
            end 
            else if(echo_nedge)begin
                distance_cm = cnt_cm;
                count_usec_en = 0;
            end
        
        end
    
    end
    
endmodule


module ultra_sonic_top(
    input clk, reset_p,
    input echo, 
    output trig,
    output [7:0] seg,
    output [3:0] com,
    output [15:0] led
);
    wire [8:0] distance_cm;
    
    Ultra_Sonic u(.clk(clk),.reset_p(reset_p), .echo(echo),
        .trig(trig), .distance_cm(distance_cm));
    
    wire [15:0] distance_bcd;
    
    bin_to_dec distance_en(.bin(distance_cm), .bcd(distance_bcd));
    
    FND_cntr fnd(.clk(clk), .reset_p(reset_p), .fnd_value(distance_bcd),
                  .seg(seg), .com(com));
   
endmodule

module bin_to_dec(
    input [11:0] bin,
    output reg [15:0] bcd
);
    integer i;
    
    always@(bin)begin
        bcd = 0;
        for(i = 0; i < 12; i = i + 1)begin
            if(bcd[3:0] >= 5 ) bcd[3:0] = bcd[3:0] + 3;
            if(bcd[7:4] >= 5 ) bcd[7:4] = bcd[7:4] + 3;
            if(bcd[11:8] >= 5 ) bcd[11:8] = bcd[11:8] + 3;
            if(bcd[15:12] >= 5 ) bcd[15:12] = bcd[15:12] + 3;
            bcd = {bcd[14:0], bin[11-i]};
        end
       
    
    end

endmodule 


module FND_cntr(
    input clk, reset_p,
    input [15:0] fnd_value,
    output [7:0] seg,
    output reg [3:0] com
    );
    
    reg [16:0] clk_div;
    wire clk_div_ed;

    always @(posedge clk)   clk_div = clk_div + 1;
    edge_detector_n ed_com( .clk(clk), .reset_p(reset_p), .cp(clk_div[16]),
    .p_edge(clk_div_ed));
    
    
    always@(posedge clk, posedge reset_p)begin
        if(reset_p == 1) com = 4'b1110;
        else if(clk_div_ed == 1)begin
            if( com[0] + com[1] + com[2] + com[3] != 3) com = 4'b1110;                         
            else com = {com[2:0], com[3]}; 
        end
    end
    
    reg [3:0] digit_value;    
    always@(posedge clk, posedge reset_p) begin
        if(reset_p == 1) digit_value = 0;
        else begin
            case(com)
                4'b1110 : digit_value = fnd_value[3:0];
                4'b1101 : digit_value = fnd_value[7:4];
                4'b1011 : digit_value = fnd_value[11:8];
                4'b0111 : digit_value = fnd_value[15:12];
            endcase
        end
    end
    
    Seg_Decoder dec(.hex_value(digit_value), .seg(seg));    
    
endmodule


 module Seg_Decoder(    
    input [3:0] hex_value,
    output reg [7:0] seg
 );
 
    always@(hex_value)begin
       case(hex_value) 
        //4'd0 : seg = 8b'pgfe_dcba;
        4'd0 : seg = 8'b1100_0000;
        4'd1 : seg = 8'b1111_1001;
        4'd2 : seg = 8'b1010_0100;
        4'd3 : seg = 8'b1011_0000;
        4'd4 : seg = 8'b1001_1001;
        4'd5 : seg = 8'b1001_0010;
        4'd6 : seg = 8'b1000_0010;
        4'd7 : seg = 8'b1111_1000;
        4'd8 : seg = 8'b1000_0000;
        4'd9 : seg = 8'b1001_0000;
        4'd10 : seg = 8'b1000_1000;
        4'd11 : seg = 8'b1000_0011;
        4'd12 : seg = 8'b1100_0110;
        4'd13 : seg = 8'b1010_0001;
        4'd14 : seg = 8'b1000_0110;
        4'd15 : seg = 8'b1000_1110;
       endcase
    end
 endmodule



// 표정은 나중에

module dot_matrix_main(
    input clk,                // 100MHz
    input reset_p,            // btnC
    // slide > emotion_state

    input [15:0] slide,       // 슬라이드 스위치

    // ROW (애노드, HIGH 활성)
    output reg [7:0] row,

    // COL (캐소드, LOW 활성)
    output reg [7:0] col
);

    /*--------------------------------------------------
      1. 클럭 분주 + scan_tick (엣지 기반)
    --------------------------------------------------*/
    reg [16:0] clk_count;
    reg clk_count_14_d;
    reg scan_tick;

    always @(posedge clk or posedge reset_p) begin
        if (reset_p) begin
            clk_count      <= 17'd0;
            clk_count_14_d <= 1'b0;
            scan_tick      <= 1'b0;
        end else begin
            clk_count <= clk_count + 1'b1;

            // clk_count[14] 상승엣지 → 1클럭 펄스
            scan_tick      <= clk_count[14] & ~clk_count_14_d;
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
        else if (scan_tick)
            row_sel <= row_sel + 3'd1;
    end

    /*--------------------------------------------------
      3. 슬픔 애니메이션 프레임 (0~3)
         프레임 단위로 눈물 위치 이동
    --------------------------------------------------*/
    reg [4:0] sad_anim;


    // ★ 슬픔 애니메이션 속도 조절용
    reg [16:0] sad_div;

   always @(posedge clk or posedge reset_p) begin
    if (reset_p) begin
        sad_div  <= 8'd0;
        sad_anim <= 8'd0;
    end else if (scan_tick && row_sel == 3'd7) begin
        if(sad_anim == 8'd8)begin                   // sad_anim 최대 프레임
            sad_anim <= 8'd0;
        end
        else begin 
            if (sad_div == 8'd150) begin   // ← 이 숫자가 속도  클수록 느려짐 
                sad_div  <= 8'd0;
                sad_anim <= sad_anim + 8'd1;    //sad_div 값의 따른 sad_anim 카운터 증가 
            end else begin
                sad_div <= sad_div + 8'd1;
            end
        end
    end
end

    /*--------------------------------------------------
      4. 표정 패턴
    --------------------------------------------------*/
    reg [7:0] pattern_val;

    always @(*) begin
        pattern_val = 8'b00000000;

        case (slide[5:0])

            // 😭 슬픔 (눈 고정 + 눈물 하강 애니메이션)
            6'b000001: begin
                case (row_sel)
                    // 눈 (고정)
                    3'd0: pattern_val = 8'b00000000;
                    3'd1: pattern_val = 8'b11111111;
                    3'd2: pattern_val = 8'b11111111;
                    
                    3'd3: pattern_val = (sad_anim == 4'd0) ? 8'b00000000 : 
                                        (sad_anim == 4'd1) ? 8'b01100000 : 
                                        (sad_anim == 4'd2) ? 8'b01100000 : 
                                        (sad_anim == 4'd3) ? 8'b00000000 :
                                        (sad_anim == 4'd4) ? 8'b00000000 :
                                        (sad_anim == 4'd5) ? 8'b00000000 :
                                        (sad_anim == 4'd6) ? 8'b00000000 :
                                        (sad_anim == 4'd7) ? 8'b00000000 :
                                        (sad_anim == 4'd8) ? 8'b00000000 :8'b00000000;
                                        
                   
                    3'd4: pattern_val = (sad_anim == 4'd0) ? 8'b00000000 : 
                                        (sad_anim == 4'd1) ? 8'b00000000 : 
                                        (sad_anim == 4'd2) ? 8'b01100000 : 
                                        (sad_anim == 4'd3) ? 8'b01100000 :
                                        (sad_anim == 4'd4) ? 8'b00000000 :
                                        (sad_anim == 4'd5) ? 8'b00000000 :
                                        (sad_anim == 4'd6) ? 8'b00000000 :
                                        (sad_anim == 4'd7) ? 8'b00000000 :
                                        (sad_anim == 4'd8) ? 8'b00000000 :8'b00000000;
                                        
                    3'd5: pattern_val = (sad_anim == 4'd0) ? 8'b00000000 : 
                                        (sad_anim == 4'd1) ? 8'b00000000 : 
                                        (sad_anim == 4'd2) ? 8'b00000000 : 
                                        (sad_anim == 4'd3) ? 8'b01100000 :
                                        (sad_anim == 4'd4) ? 8'b01100000 :
                                        (sad_anim == 4'd5) ? 8'b00000000 :
                                        (sad_anim == 4'd6) ? 8'b00000000 :
                                        (sad_anim == 4'd7) ? 8'b00000000 :
                                        (sad_anim == 4'd8) ? 8'b00000000 :8'b00000000;
                                        
                    3'd6: pattern_val = (sad_anim == 4'd0) ? 8'b00000000 : 
                                        (sad_anim == 4'd1) ? 8'b00000000 : 
                                        (sad_anim == 4'd2) ? 8'b00000000 : 
                                        (sad_anim == 4'd3) ? 8'b00000000 :
                                        (sad_anim == 4'd4) ? 8'b01100000 :
                                        (sad_anim == 4'd5) ? 8'b01100000 :
                                        (sad_anim == 4'd6) ? 8'b00000000 :
                                        (sad_anim == 4'd7) ? 8'b00000000 :
                                        (sad_anim == 4'd8) ? 8'b00000000 :8'b00000000;
                                        
                    3'd7: pattern_val = (sad_anim == 4'd0) ? 8'b00000000 : 
                                        (sad_anim == 4'd1) ? 8'b00000000 : 
                                        (sad_anim == 4'd2) ? 8'b00000000 : 
                                        (sad_anim == 4'd3) ? 8'b00000000 :
                                        (sad_anim == 4'd4) ? 8'b00000000 :
                                        (sad_anim == 4'd5) ? 8'b01100000 :
                                        (sad_anim == 4'd6) ? 8'b01100000 :
                                        (sad_anim == 4'd7) ? 8'b00000000 :
                                        (sad_anim == 4'd8) ? 8'b00000000 :8'b00000000;
                                                            
                    
                    
                    
                 
                    
//                  3'd3: pattern_val = 8'b01100000;
//                  3'd4: pattern_val = 8'b01100000;
//                  3'd5: pattern_val = 8'b00000000;
//                  3'd6: pattern_val = 8'b00000000;
//                  3'd7: pattern_val = 8'b00000000;
                    
                    
//                  3'd0: pattern_val = 8'b01110000;

                    // 눈물 (00001110) 프레임별 하강
//                    3'd3: pattern_val = (sad_anim == 2'd0) ? 8'b01110000 : 8'b00000000;
//                    3'd4: pattern_val = (sad_anim == 2'd1) ? 8'b01110000 : 8'b00000000;
//                    3'd5: pattern_val = (sad_anim == 2'd2) ? 8'b01110000 : 8'b00000000;
//                    3'd6: pattern_val = (sad_anim == 2'd3) ? 8'b01110000 : 8'b00000000;

                    default: pattern_val = 8'b00000000;
                endcase
            end

            // 😐 무표정
            6'b000010: begin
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

            // 😑 눈감음
            6'b000100: begin
                case (row_sel)
                    3'd0: pattern_val = 8'b00000000;
                    3'd1: pattern_val = 8'b00000000;
                    3'd2: pattern_val = 8'b00000000;
                    3'd3: pattern_val = 8'b11111111;
                    3'd4: pattern_val = 8'b11111111;
                    3'd5: pattern_val = 8'b00000000;
                    3'd6: pattern_val = 8'b00000000;
                    3'd7: pattern_val = 8'b00000000;
                endcase
            end

            // 😠 화남
            6'b001000: begin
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
            6'b010000: begin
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

            // 🤪 만취
            6'b100000: begin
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
      5. 출력 로직
    --------------------------------------------------*/
    always @(*) begin
        row = (8'b00000001 << row_sel); // 한 행만 ON
        col = ~pattern_val;            // 컬럼 LOW 활성
    end

endmodule



module x_mas_cntd(
    input clk, reset_p, btn_pedge,
    input [4:0] emotion_state,
    input n_edge,                // Top에서 오는 버튼 엣지 신호
    output [7:0] seg, [3:0] com,
    output reg buzzer,
    output reg timeout_flag      // 0초 도달 혹은 신호 끊김 시 보고
);
    parameter E_NORMAL = 5'b00_001;
    parameter E_HAPPY  = 5'b00_010;
    parameter E_ANGRY  = 5'b00_100;
    parameter E_DIZZY  = 5'b10_000;

    reg [7:0] r_sec;
    reg [31:0] cnt_1sec;
    reg [31:0] buzzer_cnt;
    reg n_edge_flag;             // 내부 제어용 플래그
    reg ANGRY_SWAP_FLAG;

    always @(posedge clk or posedge reset_p) begin
        if (reset_p) begin
            r_sec <= 8'd30;
            cnt_1sec <= 0;
            buzzer <= 0;
            buzzer_cnt <= 0;
            timeout_flag <= 0;
            n_edge_flag <= 0;    // 리셋 시 플래그 초기화
            ANGRY_SWAP_FLAG <= 0;
        end else begin
            // n_edge 입력에 따라 플래그 상태 결정
            if (n_edge) n_edge_flag <= 1;
            //else        n_edge_flag <= 0;

            case (emotion_state)
                E_NORMAL: begin
                    r_sec <= 8'd30;
                    buzzer <= 0;
                    timeout_flag <= 0;
                    cnt_1sec <= 0;
                end
                 
                E_HAPPY, E_DIZZY: begin
                    buzzer <= 0;
                    if(n_edge_flag != 1) r_sec <= 8'd30;
                    // 핵심 로직: n_edge_flag가 1일 때만 카운트다운 수행
                    if (n_edge_flag) begin
                        if (cnt_1sec >= 100_000_000 - 1) begin
                            cnt_1sec <= 0;
                            if (r_sec == 0) begin
                                timeout_flag <= 1; // 시간 종료
                                n_edge_flag <= 0; // 수정사항
                            end else begin
                                r_sec <= r_sec - 1;
                                timeout_flag <= 0;
                            end
                        end else begin
                            cnt_1sec <= cnt_1sec + 1;
                        end
                    end 
                end

                E_ANGRY: begin
                    if(btn_pedge)begin
                        timeout_flag <= 0; // 수정사항 
                    end
                    buzzer_cnt <= buzzer_cnt + 1;
                    if (buzzer_cnt[17]) buzzer <= ~buzzer; 
                end

                default: begin
                    buzzer <= 0;
                    timeout_flag <= 0;
                end
            endcase
        end
    end

    // FND Driver 연결
    wire [15:0] bcd_sec;
    bin_to_dec btd_inst (.bin({8'd0, r_sec}), .bcd(bcd_sec));
    FND_cntr fnd_inst (.clk(clk), .reset_p(reset_p), .fnd_value(bcd_sec), .seg(seg), .com(com));

endmodule


module x_mas_motor(
    input clk, reset_p,
    input [4:0] emotion_state,
    output sg90_pwm_1, sg90_pwm_2
);
    parameter E_NORMAL = 5'b00_001;
    parameter E_HAPPY  = 5'b00_010;
    parameter E_ANGRY  = 5'b00_100;
    parameter E_SAD    = 5'b01_000;
    parameter E_DIZZY  = 5'b10_000;

    reg [9:0] duty1, duty2; 
    reg [31:0] move_cnt;
    reg move_dir;

    always @(posedge clk or posedge reset_p) begin
        if (reset_p) begin
            duty1 <= 15; duty2 <= 15; 
            move_cnt <= 0; move_dir <= 0;
        end else begin
            case (emotion_state)
                // 1. NORMAL: 정지 상태 유지
                E_NORMAL: begin 
                    duty1 <= 15; duty2 <= 15;
                    move_cnt <= 0;
                end
                
                // 2. HAPPY, DIZZY: 상태가 유지되는 한 계속 엇박자 댄스
                E_HAPPY, E_DIZZY: begin
                    move_cnt <= move_cnt + 1;
                    if (move_cnt >= 80_000_000) begin
                        move_cnt <= 0;
                        move_dir <= ~move_dir;
                        duty1 <= move_dir ? 10 : 15;
                        duty2 <= move_dir ? 15 : 10;
                    end
                end

                // 3. ANGRY: 상태가 유지되는 한 계속 동기화된 격렬한 동작
                E_ANGRY: begin
                    move_cnt <= move_cnt + 1;
                    if (move_cnt >= 50_000_000) begin
                        move_cnt <= 0;
                        move_dir <= ~move_dir;
                        duty1 <= move_dir ? 10 : 15;
                        duty2 <= move_dir ? 10 : 15;
                    end
                end
                E_SAD: begin
                    // "만세" 포즈 유지
                    duty1 <= 10; 
                    duty2 <= 10; 
                    move_cnt <= 0;
                end
                default: begin
                    duty1 <= 15; duty2 <= 15;
                end
            endcase
        end
    end

    x_mas_pwm_motor motor_1(.clk(clk), .reset_p(reset_p), .duty(duty1), .pwm(sg90_pwm_1));
    x_mas_pwm_motor motor_2(.clk(clk), .reset_p(reset_p), .duty(duty2), .pwm(sg90_pwm_2));

endmodule


module x_mas_pwm_motor(
    input clk, reset_p,
    input [9:0] duty, // 0 ~ 1000
    output reg pwm
);
    parameter SYS_CLK_FREQ = 100_000_000; // 100MHz
    parameter PWM_FREQ = 50;           // 50Hz
    parameter DUTY_STEP = 200;           // 단계

    parameter TICK_MAX = SYS_CLK_FREQ / (PWM_FREQ * DUTY_STEP) - 1;

    reg [31:0] tick_cnt;  // 100클럭 세는 놈
    reg [31:0] duty_cnt;  // 0~999 세는 놈 (듀티 사이클)

    always @(posedge clk, posedge reset_p) begin
        if(reset_p) begin
            tick_cnt <= 0;
            duty_cnt <= 0;
            pwm <= 0;
        end
        else begin
            if(tick_cnt >= TICK_MAX) begin
                tick_cnt <= 0;
                if(duty_cnt >= DUTY_STEP - 1) duty_cnt <= 0;
                else duty_cnt <= duty_cnt + 1;
            end
            else begin
                tick_cnt <= tick_cnt + 1;
            end
            // PWM 출력 결정
            if(duty_cnt < duty) pwm <= 1;
            else pwm <= 0;
        end
    end

endmodule
