`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/22/2025 12:35:40 PM
// Design Name: 
// Module Name: x_mas_sub_module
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

module X_MAS_SUB(
    input clk, reset_p,
    input [2:0] STATE_IN, 
    output [4:0] debug_led,
    output [7:0] row, col,
    output [4:0] pwm_led
);

    parameter   E_NORMAL = 5'b00_001;    // off
    parameter   E_HAPPY = 5'b00_010;    // on
    parameter   E_ANGRY = 5'b00_100;    // falsh
    parameter   E_SAD   = 5'b01_000;
    parameter   E_DIZZY = 5'b10_000;

    reg [4:0] STATE;
    
    wire [4:0] dot_state;
    
    assign dot_state = STATE;
    
    dot_matrix a(clk, reset_p, dot_state, row, col);
    
always@(posedge clk, posedge reset_p)begin
    if(reset_p) STATE <= E_NORMAL;
    else begin
        case(STATE_IN)
            3'b000: STATE <= E_NORMAL;
            3'b001: STATE <= E_HAPPY;
            3'b010: STATE <= E_ANGRY;
            3'b011: STATE <= E_SAD;
            3'b100: STATE <= E_DIZZY;
        endcase 
    end
end

assign debug_led = STATE;

endmodule