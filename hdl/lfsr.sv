`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/22/2025 08:18:58 PM
// Design Name: 
// Module Name: lfsr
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


module lfsr (
    input  logic       clk,
    input  logic       reset_n,     // active low async reset
    input  logic       start,     // control: when 1, shift LFSR
    input  logic       en,        // enable: 0 -> force output = init
    input  logic [7:0] init,      // must be non-zero for full period
    output logic [7:0] curr_num
);

    logic [7:0] next_num;

    // taps for polynomial x^8 + x^6 + x^5 + x^4 + 1
    always_comb begin
        logic fb;
        fb       = curr_num[7] ^ curr_num[5] ^ curr_num[4] ^ curr_num[3];
        next_num = {curr_num[6:0], fb};
    end

    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
//            curr_num <= 8'h01; 
            curr_num <= init; 
        end else if (!en) begin
            curr_num <= (init == 8'h00) ? 8'h01 : init;
        end else begin
            if (start) begin
                curr_num <= next_num; // shift LFSR
            end
        end
    end

endmodule
