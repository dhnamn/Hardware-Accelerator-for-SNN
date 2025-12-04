`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/22/2025 09:25:08 PM
// Design Name: 
// Module Name: output_interface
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

module output_interface
#(
    parameter OUTPUT_NUMS = 2,
    parameter CYCLE_NUM  = 8
)
(
    input                   clk,
    input                   reset_n,
    input                   start,
    input                   done,
    input                   layer_ready,
    input [OUTPUT_NUMS-1:0] out_spikes,
    input cycle_done,
    
    output logic [7:0] output_nums[OUTPUT_NUMS-1:0],
    output logic                        ready
);

//    logic [$clog2(CYCLE_NUM):0] cycle_cnt;

    logic [$clog2(CYCLE_NUM+1):0] spike_cnt [OUTPUT_NUMS];
    (* mark_debug = "true" *) wire [$clog2(CYCLE_NUM+1):0] spike_cnt_debug;
    
    assign spike_cnt_debug = spike_cnt[147];
    
    assign ready = !start;

//    always_ff @(posedge clk or negedge reset_n) begin
//        if (!reset_n) begin
//            cycle_cnt <= 0;
//        end else if (!en) begin
//            cycle_cnt <= 0;
//        end else if (cycle_cnt < CYCLE_NUM-1) begin
//            if (start) begin
//                cycle_cnt <= cycle_cnt + 1;
//            end 
//        end else if (layer_ready) begin
//            cycle_cnt <= 0;
//        end
//    end

    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            output_nums <= '{default:0};
            for (int i = 0; i < OUTPUT_NUMS; i++) spike_cnt[i] <= 0;

        end else if (done) begin
            for (int i = 0; i < OUTPUT_NUMS; i++) spike_cnt[i] <= 0;

        end else begin
            for (int i = 0; i < OUTPUT_NUMS; i++) begin
                if (out_spikes[i]) spike_cnt[i] <= spike_cnt[i] + 1;
            end

//            if (layer_ready && (cycle_cnt == CYCLE_NUM-1)) begin
            if (layer_ready && cycle_done) begin
                for (int i = 0; i < OUTPUT_NUMS; i++) begin
                    output_nums[i] <= (spike_cnt[i] * 8'd255) / CYCLE_NUM;
                end
            end
        end
    end

endmodule