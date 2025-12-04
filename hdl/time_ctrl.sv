`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/07/2025 03:52:54 PM
// Design Name: 
// Module Name: time_ctrl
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


module time_ctrl
#(parameter CYCLE_NUM = 8,
  parameter LAYER_NUM = 1)
(
    input clk,
    input reset_n,
    input start,
    input all_ready,
    output logic stop_input,
    output logic start_all,
    output logic ready
);
    logic [$clog2(CYCLE_NUM) + 1 : 0] cycle_cnt;
    
    typedef enum logic [1:0] {IDLE, WAIT, UPT_WAIT, UPDATE} state_t;
    state_t state, next_state;
    
    always_ff @(posedge clk, negedge reset_n) begin
        if (!reset_n) begin
            state <= IDLE;
        end else begin
            state <= next_state;
        end
    end
    
    always_comb begin
        case(state) 
            IDLE: begin
                if (all_ready) begin
                    next_state = WAIT;
                end else begin
                    next_state = IDLE;
                end
            end
            
            WAIT: begin
                if (start) begin
                    next_state = UPT_WAIT;
                end else begin
                    next_state = WAIT;
                end
            end
            
            UPT_WAIT: begin
                if (all_ready & (cycle_cnt >= CYCLE_NUM + LAYER_NUM)) begin
                    next_state = IDLE;
                end else if (all_ready & (cycle_cnt < CYCLE_NUM + LAYER_NUM)) begin
                    next_state = UPDATE;
                end else begin
                    next_state = UPT_WAIT;
                end
            end
            
            UPDATE: begin
                next_state = UPT_WAIT;
            end
            
            default: begin
                next_state = IDLE;
            end
        endcase
    end
    
    always_comb begin
        case(state)
            IDLE: begin
                ready = 0;
                start_all = 0;
            end
         
            WAIT: begin
                ready = 1;
                start_all = 0;
            end 
            
            UPT_WAIT: begin
                ready = 0;
                start_all = 0;
            end
            
            UPDATE: begin
                ready = 0;
                start_all = 1;
            end
        endcase
    end 
    
    always_ff @(posedge clk, negedge reset_n) begin
        if (!reset_n) begin
            cycle_cnt <= 0;
        end else begin
            case (state) 
                IDLE: begin
                    cycle_cnt <= 0;
                end
                
                UPDATE: begin
                    cycle_cnt = cycle_cnt + 1;
                end
            endcase
        end
    end
    
    assign stop_input = (cycle_cnt > CYCLE_NUM);
endmodule
