`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/07/2025 03:47:14 PM
// Design Name: 
// Module Name: neuron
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


module neuron
#(
    parameter WEIGHT_W = 8,
    parameter NEURON_W = 16,
    parameter WEIGHT_INH_W = 12,
    parameter SHIFT    = 4,
    parameter V_TH    = 4160,
    parameter V_REST    = 1600
)
(
    input  logic clk,
    input  logic reset_n,
    input  logic exc_en,
    input  logic inh_en,
    input  logic exc_spike,
    input  logic inh_spike,
    input  logic [WEIGHT_W - 1 : 0] exc_weight,
    input  logic [WEIGHT_INH_W - 1 : 0] inh_weight,
    input  logic [NEURON_W - 1 : 0] v_th,
    
    output logic spike_out,
    output logic neuron_ready 
);

    wire [1:0] update_sel;
    wire       update_en;
    wire       fire;

    // =========================
    // Instance CU
    // =========================
    neuron_cu u_neuron_cu (
        .clk         (clk),
        .reset_n     (reset_n),
        .exc_en      (exc_en),
        .inh_en      (inh_en),
        .fire        (fire),
        .update_sel  (update_sel),
        .update_en   (update_en),
        .spike_out   (spike_out),
        .neuron_ready(neuron_ready)
    );
    
    // =========================
    // Instance DP
    // =========================
    neuron_dp #(
        .WEIGHT_W       (WEIGHT_W),
        .WEIGHT_INH_W   (WEIGHT_INH_W),
        .NEURON_W       (NEURON_W),
        .SHIFT          (SHIFT),
        .V_TH           (V_TH),
        .V_REST         (V_REST)
    ) u_neuron_dp (
        .clk        (clk),
        .reset_n    (reset_n),
        .exc_spike  (exc_spike),
        .inh_spike  (inh_spike),
        .exc_weight (exc_weight),
        .inh_weight (inh_weight),
        .update_en  (update_en),
        .update_sel (update_sel),
        .fire       (fire),
        .v_th       (v_th)
    );

endmodule
