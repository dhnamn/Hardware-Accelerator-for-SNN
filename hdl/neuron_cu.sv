`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/07/2025 03:48:00 PM
// Design Name: 
// Module Name: neuron_cu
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


module neuron_cu
#()
(
    input clk,
    input reset_n,
    input exc_en,
    input inh_en,
    input fire,
    output logic [1:0] update_sel,
    output logic update_en,
    output logic spike_out,
    output logic neuron_ready
);
    
    typedef enum logic [2:0] {IDLE, EXC, INH, LEAK, FIRE} state_t;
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
                if (exc_en & inh_en & fire) begin
                    next_state = FIRE;
                end else if (exc_en & inh_en) begin
                    next_state = LEAK;
                end else if (exc_en) begin
                    next_state = EXC;
                end else if (inh_en) begin
                    next_state = INH;
                end else begin
                    next_state = IDLE;
                end
            end
            
            EXC: begin
                if (!exc_en) begin
                    next_state = IDLE;
                end else begin
                    next_state = EXC;
                end
            end
            
            INH: begin
                if (!inh_en) begin
                    next_state = IDLE;
                end else begin
                    next_state = INH;
                end
            end
            
            LEAK: begin
                if (!(exc_en & inh_en)) begin
                    next_state = IDLE;
                end else begin
                    next_state = LEAK;
                end
            end
            
            FIRE: begin
                next_state = LEAK;
            end
            
            default: begin
                next_state = IDLE;
            end
        endcase
    end
    
    always_comb begin
        case(state)
            IDLE: begin
                update_en = 0;
                update_sel = 2'b00;
                neuron_ready = 1;
                if (exc_en & inh_en & fire) begin
                    spike_out = 1;
                end else begin
                    spike_out = 0;
                end
            end
         
            EXC: begin
                update_en = 1;
                update_sel = 2'b01;
                neuron_ready = 0;
                spike_out = 0;
            end 
            
            INH: begin
                update_en = 1;
                update_sel = 2'b10;
                neuron_ready = 0;
                spike_out = 0;
            end
            
            LEAK: begin
                update_en = 1;
                update_sel = 2'b11;
                neuron_ready = 0;
                spike_out = 0;
            end
            
            FIRE: begin
                update_en = 1;
                update_sel = 2'b00;
                neuron_ready = 0;
                spike_out = 0;
            end
            
            default: begin
                update_en = 0;
                update_sel = 2'b00;
                neuron_ready = 1;
                spike_out = 0;
            end
        endcase
    end 
    
//    always_ff @(posedge clk or negedge reset_n) begin
//        if(~reset_n) begin
//            spike_out <= 0;
//        end else begin
//            spike_out <= 0;
//            case (state)
//                IDLE: begin
//                    if (exc_en & inh_en & fire) begin
//                        spike_out <= 1;
//                    end
//                end
//            endcase
//        end
//    end
endmodule