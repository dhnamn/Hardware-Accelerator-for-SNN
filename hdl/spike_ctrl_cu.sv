`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/07/2025 03:51:29 PM
// Design Name: 
// Module Name: spike_ctrl_cu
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



module spike_ctrl_cu
#(parameter CYCLE_NUM = 8)
(
    input clk,
    input reset_n,
    input start,
    input neurons_ready,
    input has_exc,
    input has_inh,
    input exc_done,
    input inh_done,
    
    output logic exc_en,
    output logic inh_en,
    output logic exc_cnt_en,
    output logic inh_cnt_en,
    output logic spike_rd_en,
    output logic cnt_reset,
    output logic ready
);
    
    typedef enum logic [2:0] {IDLE, WAIT, READ, EXC_WAIT, EXC_UPT, INH_WAIT, INH_UPT} state_t;
    state_t state, next_state;
//    logic has_inhs, has_excs;
    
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
                if (neurons_ready) begin
                    next_state = WAIT;
                end else begin
                    next_state = IDLE;
                end
            end
            
            WAIT: begin
                if (start) begin
                    next_state = READ;
                end else begin
                    next_state = WAIT;
                end
            end
            
            READ: begin
                if (has_exc) begin
                    next_state = EXC_WAIT;
                end else if (has_inh & (!has_exc)) begin
                    next_state = INH_WAIT;
                end else begin
                    next_state = IDLE;
                end
            end
            
            EXC_WAIT: begin
                if (neurons_ready) begin
                    next_state = EXC_UPT;
                end else begin
                    next_state = EXC_WAIT;
                end
            end
            
            INH_WAIT: begin
                if (neurons_ready) begin
                    next_state = INH_UPT;
                end else begin
                    next_state = INH_WAIT;
                end
            end
            
            EXC_UPT: begin
                if (exc_done & has_inh) begin
                    next_state = INH_WAIT;
                end else if (exc_done & (~has_inh)) begin
                    next_state = IDLE;
                end else begin
                    next_state = EXC_UPT;
                end
            end
            
            INH_UPT: begin
                if (inh_done) begin
                    next_state = IDLE;
                end else begin
                    next_state = INH_UPT;
                end
            end
            
            default: begin
                next_state = IDLE;
            end
        endcase
    end
    
    always_comb begin
        cnt_reset = 0;
        ready = 0;
        exc_en = 0;
        inh_en = 0;
        inh_cnt_en = 0;
        exc_cnt_en = 0;
        spike_rd_en = 0;

        case(state)
            IDLE: begin
                cnt_reset = 1;
            end
         
            WAIT: begin
                ready = 1;
            end 
            
            READ: begin
                exc_en = 1;
                inh_en = 1;
                spike_rd_en = 1;
            end
            
            EXC_UPT: begin
                exc_en = 1;
                exc_cnt_en = 1;
            end
            
            INH_UPT: begin
                inh_en = 1;
                inh_cnt_en = 1;
            end
            
            default: begin
                cnt_reset = 1;
                ready = 0;
                exc_en = 0;
                inh_en = 0;
                spike_rd_en = 0;
            end
        endcase
    end 

//    always_ff @(posedge clk or negedge reset_n) begin
//        if(~reset_n) begin
//            // exc_cnt_en <= 0;
//            // inh_cnt_en <= 0;
////            spike_rd_en <= 0;
//            // cnt_reset <= 0;
//        end else begin
//            spike_rd_en <= 0;
//            // exc_cnt_en <= 0;
//            // inh_cnt_en <= 0;
//            // cnt_reset <= 0;
//            case (state)
//                IDLE: begin
//                    // cnt_reset <= 1;
//                end

//                READ: begin
////                    spike_rd_en <= 1;
//                end

//                // // EXC_WAIT: begin
//                // //     if (neurons_ready) begin
//                // //         exc_cnt_en <= 1;
//                // //     end
//                // // end

//                // EXC_UPT: begin
//                //     exc_cnt_en <= 1;
//                //     // if (exc_done) begin
//                //     //     exc_cnt_en <= 0;
//                //     // end
//                // end

//                // // INH_WAIT: begin
//                // //     if (neurons_ready) begin
//                // //         inh_cnt_en <= 1;
//                // //     end
//                // // end

//                // INH_UPT: begin
//                //     inh_cnt_en <= 1;
//                //     // if (inh_done) begin
//                //     //     inh_cnt_en <= 0;
//                //     // end
//                // end
//            endcase
//        end
//    end
endmodule
