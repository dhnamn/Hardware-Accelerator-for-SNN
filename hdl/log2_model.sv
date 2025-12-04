`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/29/2025 04:09:19 PM
// Design Name: 
// Module Name: log2_model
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


module log2_model #(
    parameter int N = 400,                             
    parameter int IDX_WIDTH = 9
)(
    input  logic [N-1:0] b,
    output logic [IDX_WIDTH-1:0] idx
);

    integer i;

    always_comb begin
        idx   = '0;
        for (i = 0; i < N; i++) begin
            if (b[i]) begin
                idx   = i[IDX_WIDTH-1:0];
            end
        end
    end

endmodule

