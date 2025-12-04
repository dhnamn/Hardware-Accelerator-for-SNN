`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/22/2025 08:18:31 PM
// Design Name: 
// Module Name: input_interface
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


module input_interface
#(
    parameter INPUT_NUM = 4
)
(
    input clk,
    input reset_n,
    input [7:0] pixels [INPUT_NUM-1:0],
    input start,
    input en,
    input stop_input,
    
    output logic [INPUT_NUM-1:0] spikes,
    output logic ready
);
    
    logic [7:0] rand_num;

    // LFSR instance
    lfsr lfsr_inst (
        .clk      (clk),
        .reset_n  (reset_n),
        .start    (start),
        .en       (en),
        .init     (8'd37),
        .curr_num (rand_num)
    );

    // Generate spikes: spike[i] = 1 if pixel[i] > rand_num
    always_comb begin
        for (int i = 0; i < INPUT_NUM; i++) begin
            if (stop_input) begin 
                spikes[i] = 0;
            end else begin
                spikes[i] = (pixels[i] > rand_num);
            end
            
        end
    end

    assign ready = ~start;

endmodule
