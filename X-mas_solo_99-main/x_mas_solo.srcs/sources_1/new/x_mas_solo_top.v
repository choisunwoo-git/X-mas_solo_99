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
    output [4:0]led,
    output [3:0] debug_led_1,
    output [4:0] debug_led_2,
    output sg90_pwm_1, sg90_pwm_2,
    //output [15:0]led,
    output [2:0] STATE_OUT
);

    assign STATE_OUT =  (STATE == E_NORMAL) ? 3'b000 :
                        (STATE == E_HAPPY) ? 3'b001 :
                        (STATE == E_ANGRY) ? 3'b010 :
                        (STATE == E_SAD) ? 3'b011 : 3'b100;
    // state

    parameter   E_NORMAL = 5'b00_001;    // off
    parameter   E_HAPPY = 5'b00_010;    // on
    parameter   E_ANGRY = 5'b00_100;    // falsh
    parameter   E_SAD   = 5'b01_000;
    parameter   E_DIZZY = 5'b10_000;


    // 현 // 다음 // 이전 상태 < SAD에서 복귀용
    reg [4:0] STATE, NEXT_STATE, PREV_STATE;
    reg [3:0] Alchol_Stack;
    //reg Pump_Trig;
    wire [7:0] distance_cm;
    Pump Alchol_Pump(clk, reset_p, btn, Pump);
    YG_Control YG_0(clk, reset_p, STATE, Alchol_Stack, YG);
    LED_Control L_0(clk, reset_p, STATE, Alchol_Stack, led); // 디버깅용 OFF
    Ultra_Sonic U_0(clk, reset_p, echo, trig, distance_cm);
    x_mas_cntd CNT_0(clk, reset_p, btn_pedge,STATE, btn_nedge, seg, com, buzzer, timeout_flag);    
    // 수정해야함 dot_matrix_main D_0(clk, reset_p, slide, row, col);
    x_mas_motor arm(clk, reset_p, STATE, sg90_pwm_1, sg90_pwm_2);
    
    edge_detector_n btn_ed(.clk(clk), .reset_p(reset_p), .cp(btn), .n_edge(btn_nedge), .p_edge(btn_pedge));

    reg SAD_FLAG;
    wire btn_nedge, btn_pedge;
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


    reg ANGRY_flag;
    
    // 다음상태값 결정
    always@(posedge clk, posedge reset_p)begin
        if(reset_p)begin
            ANGRY_flag <= 0;
            NEXT_STATE <= E_NORMAL;
            SAD_FLAG <= 0;
            PREV_STATE <= E_NORMAL;
        end
        else begin
            if(distance_cm > 100) begin
                if(SAD_FLAG == 0)begin
                SAD_FLAG <= 1;
                PREV_STATE <= STATE;
                NEXT_STATE <= E_SAD;
                end
                else NEXT_STATE <= E_SAD;
            end
            else begin
                if(SAD_FLAG)begin
                    SAD_FLAG <= 0;
                    NEXT_STATE <= PREV_STATE;
                end
                else begin
                    if(btn_nedge)begin
                        ANGRY_flag <= 0; 
                        if(Alchol_Stack >= 7) NEXT_STATE <= E_DIZZY;
                        else if(Alchol_Stack != 0)  NEXT_STATE <= E_HAPPY;
                        else if(Alchol_Stack == 0)  NEXT_STATE <= E_NORMAL;
                    end
                    else begin
                        if(timeout_flag || ANGRY_flag)begin
                        NEXT_STATE <= E_ANGRY;
                        ANGRY_flag <= 1;
                        end
                        else begin 
                            if(Alchol_Stack >= 7) NEXT_STATE <= E_DIZZY;
                            else if(Alchol_Stack != 0)  NEXT_STATE <= E_HAPPY;
                            else if(Alchol_Stack == 0)  NEXT_STATE <= E_NORMAL;
                        end
                    end
                end
            end
        end
    end    

    assign debug_led_1 = Alchol_Stack;
    assign debug_led_2 = STATE;


endmodule
