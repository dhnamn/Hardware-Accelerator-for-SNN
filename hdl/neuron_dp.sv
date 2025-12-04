`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/07/2025 03:48:29 PM
// Design Name: 
// Module Name: neuron_dp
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

module neuron_dp
#(
    parameter WEIGHT_W      = 8,
    parameter WEIGHT_INH_W  = 12,
    parameter NEURON_W      = 16,
    parameter SHIFT         = 10,
    parameter V_TH          = 4160,
    parameter V_REST        = 320
)
(
    input  logic                     clk,
    input  logic                     reset_n,
    input  logic                     exc_spike,
    input  logic                     inh_spike,
    input  logic [WEIGHT_W - 1 : 0]  exc_weight,
    input  logic [WEIGHT_INH_W - 1 : 0]  inh_weight,
    input  logic                     update_en,
    input  logic [1:0]               update_sel,
    input  logic [NEURON_W-1:0]      v_th,

    output logic                     fire
);
    logic [NEURON_W-1:0] v_mem;
    logic [NEURON_W-1:0] exc_v, inh_v, leak_v;

    assign exc_v  = exc_spike ? exc_weight : '0;
    assign inh_v  = inh_spike ? inh_weight : '0;
//    assign exc_v  = exc_spike ? 500 : '0;
    assign leak_v = v_mem >> SHIFT;

    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            v_mem <= '0;
        end else if (update_en) begin
            unique case (update_sel)
                2'b00: v_mem <= V_REST;
                2'b01: v_mem <= ((v_mem + exc_v) < v_mem) ? {NEURON_W{1'b1}} :
                                 ((v_mem + exc_v) > {NEURON_W{1'b1}}) ? {NEURON_W{1'b1}} :
                                 v_mem + exc_v;
                2'b10: v_mem <= (v_mem < inh_v) ? '0 : v_mem - inh_v;
                2'b11: v_mem <= (v_mem < leak_v) ? '0 : v_mem - leak_v;
                default: v_mem <= v_mem;
            endcase
        end
    end

    assign fire = (v_mem >= v_th);

endmodule