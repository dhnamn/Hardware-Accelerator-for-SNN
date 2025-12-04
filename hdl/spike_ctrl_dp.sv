`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/07/2025 03:51:52 PM
// Design Name: 
// Module Name: spike_ctrl_dp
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


module spike_ctrl_dp
#(
    parameter EXC_IN_NUM = 784,
    parameter INH_IN_NUM = 4,
    parameter ADDR_WIDTH = 10)
(
    input clk,
    input reset_n,
    input [EXC_IN_NUM - 1 : 0] exc_spikes,
    input [INH_IN_NUM - 1 : 0] inh_spikes,
    input spike_rd_en,
    input exc_cnt_en,
    input inh_cnt_en,
    input cnt_reset,

    output logic has_exc,
    output logic has_inh,
    output logic exc_done,
    output logic inh_done,
    output logic exc_spike,
    output logic inh_spike,
    output logic [ADDR_WIDTH - 1 : 0] exc_addr,
    output logic [ADDR_WIDTH - 1 : 0] inh_addr
    
);
    logic [INH_IN_NUM - 1 : 0] inh_spikes_val;
    logic [EXC_IN_NUM - 1 : 0] exc_spikes_val;
    logic [EXC_IN_NUM - 1 : 0] first_bit_exc, mask_exc;
    logic [ADDR_WIDTH - 1 : 0] next_exc_addr;
    logic [ADDR_WIDTH - 1 : 0] prev_exc_addr;
    
    logic [INH_IN_NUM - 1 : 0] first_bit_inh, mask_inh;
    logic [ADDR_WIDTH - 1 : 0] next_inh_addr;
    logic [ADDR_WIDTH - 1 : 0] prev_inh_addr;
    
    logic [EXC_IN_NUM - 1 : 0] b_log;
    
    always_ff @(posedge clk, negedge reset_n) begin
        if (!reset_n) begin
            exc_spikes_val <= 0;
        end else if (spike_rd_en) begin
            exc_spikes_val <= exc_spikes;
        end
    end
    
    always_ff @(posedge clk, negedge reset_n) begin
        if (!reset_n) begin
            inh_spikes_val <= 0;
        end else if (spike_rd_en) begin
            inh_spikes_val <= inh_spikes;
        end
    end
    
    always_comb begin
        if (spike_rd_en) begin
            has_exc = |exc_spikes;
            has_inh = |inh_spikes;
        end else begin
            has_exc = |exc_spikes_val;
            has_inh = |inh_spikes_val;
        end
    end
    
    assign mask_exc = ( ~( (1 << (exc_addr + 1)) - 1) ) & exc_spikes_val;
    assign first_bit_exc = mask_exc & ((~mask_exc) + 1);
    
    assign mask_inh = ( ~( (1 << (inh_addr + 1)) - 1) ) & inh_spikes_val;
    assign first_bit_inh = mask_inh & ((~mask_inh) + 1);
        
    assign b_log = inh_cnt_en ? 
                (|first_bit_inh) ? first_bit_inh : (1 << (INH_IN_NUM - 1)) :
                (|first_bit_exc) ? first_bit_exc : (1 << (EXC_IN_NUM - 1)) ;

    log2_model #(.N(EXC_IN_NUM), .IDX_WIDTH (ADDR_WIDTH)) log2model_exc
        (
            .b     (b_log),
            .idx   (next_exc_addr)
        );
    assign next_inh_addr = next_exc_addr;
    
//    log2_model #(.N(EXC_IN_NUM), .IDX_WIDTH (ADDR_WIDTH)) log2model_exc
//        (
//            .b     ((|first_bit_exc) ? first_bit_exc : (1 << (EXC_IN_NUM - 1))),
//            .idx   (next_exc_addr)
//        );
        
//    log2_model #(.N(INH_IN_NUM), .IDX_WIDTH (ADDR_WIDTH)) log2model_inh
//        (
//            .b     ((|first_bit_inh) ? first_bit_inh : (1 << (INH_IN_NUM - 1))),
//            .idx   (next_inh_addr)
//        );
    
    always_ff @(posedge clk, negedge reset_n) begin
        if (!reset_n) begin
            exc_addr <= 0;
        end else if (cnt_reset) begin
            exc_addr <= 0;
        end else if (~(exc_addr + 1 >= EXC_IN_NUM) & exc_cnt_en) begin
//            exc_addr <= exc_addr + 1;
            exc_addr <= (next_exc_addr < EXC_IN_NUM) ? next_exc_addr : EXC_IN_NUM - 1;
        end
    end
    
    always_ff @(posedge clk, negedge reset_n) begin
        if (!reset_n) begin
            prev_exc_addr <= 0;
        end else if (cnt_reset) begin
            prev_exc_addr <= 0;
        end else if (exc_cnt_en) begin
            prev_exc_addr <= exc_addr;
        end
    end
    
    assign exc_done = (exc_addr + 1 >= EXC_IN_NUM);

    always_ff @(posedge clk, negedge reset_n) begin
        if (!reset_n) begin
            inh_addr <= 0;
        end else if (cnt_reset) begin
            inh_addr <= 0;
        end else if (~(inh_addr + 1 >= INH_IN_NUM) & inh_cnt_en) begin
//            inh_addr <= inh_addr + 1;
            inh_addr <= (next_inh_addr < INH_IN_NUM) ? next_inh_addr : INH_IN_NUM - 1;
        end
    end
    
    always_ff @(posedge clk, negedge reset_n) begin
        if (!reset_n) begin
            prev_inh_addr <= 0;
        end else if (cnt_reset) begin
            prev_inh_addr <= 0;
        end else if (inh_cnt_en) begin
            prev_inh_addr <= inh_addr;
        end
    end

    assign inh_done = (inh_addr + 1 >= INH_IN_NUM);

//    assign exc_spike = (exc_addr > 0) ? exc_spikes_val[exc_addr - 1] : exc_spikes_val[exc_addr];
    assign exc_spike = (exc_addr > 0) ? exc_spikes_val[prev_exc_addr] : exc_spikes_val[exc_addr];
//    assign inh_spike = (inh_addr > 0) ? inh_spikes_val[inh_addr - 1] : inh_spikes_val[inh_addr];
    assign inh_spike = (inh_addr > 0) ? inh_spikes_val[prev_inh_addr] : inh_spikes_val[inh_addr];
    
endmodule