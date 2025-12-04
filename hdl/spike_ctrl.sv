`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/07/2025 03:50:50 PM
// Design Name: 
// Module Name: spike_ctrl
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

module spike_ctrl
#(
    parameter EXC_IN_NUM = 784,
    parameter INH_IN_NUM = 4,
    parameter ADDR_WIDTH = 10
)
(
    input  logic clk,
    input  logic reset_n,
    input  logic start,
    input  logic neurons_ready,
    input  logic [EXC_IN_NUM - 1 : 0] exc_spikes,
    input  logic [INH_IN_NUM - 1 : 0] inh_spikes,
    
    output logic exc_spike,
    output logic inh_spike,
    output logic [ADDR_WIDTH - 1 : 0] exc_addr,
    output logic [ADDR_WIDTH - 1 : 0] inh_addr,
    output logic exc_en,
    output logic inh_en,
    output logic ready 
);

    wire has_exc;
    wire has_inh;
    wire exc_done;
    wire inh_done;
    wire exc_cnt_en;
    wire inh_cnt_en;
    wire spike_rd_en;
    wire cnt_reset;

    // =========================
    // Instance CU
    // =========================
    spike_ctrl_cu #(
        .CYCLE_NUM(8)
    ) u_spike_ctrl_cu (
        .clk          (clk),
        .reset_n      (reset_n),
        .start        (start),
        .neurons_ready(neurons_ready),
        .has_exc      (has_exc),
        .has_inh      (has_inh),
        .exc_done     (exc_done),
        .inh_done     (inh_done),

        .exc_en       (exc_en),
        .inh_en       (inh_en),
        .exc_cnt_en   (exc_cnt_en),
        .inh_cnt_en   (inh_cnt_en),
        .spike_rd_en  (spike_rd_en),
        .cnt_reset    (cnt_reset),
        .ready        (ready)
    );

    // =========================
    // Instance DP
    // =========================
    spike_ctrl_dp #(
        .EXC_IN_NUM (EXC_IN_NUM),
        .INH_IN_NUM (INH_IN_NUM),
        .ADDR_WIDTH (ADDR_WIDTH)
    ) u_spike_ctrl_dp (
        .clk        (clk),
        .reset_n    (reset_n),
        .exc_spikes (exc_spikes),
        .inh_spikes (inh_spikes),
        .spike_rd_en(spike_rd_en),
        .exc_cnt_en (exc_cnt_en),
        .inh_cnt_en (inh_cnt_en),
        .cnt_reset  (cnt_reset),

        .has_exc    (has_exc),
        .has_inh    (has_inh),
        .exc_done   (exc_done),
        .inh_done   (inh_done),
        .exc_spike  (exc_spike),
        .inh_spike  (inh_spike),
        .exc_addr   (exc_addr),
        .inh_addr   (inh_addr)
    );

endmodule
