`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/23/2025 07:35:04 PM
// Design Name: 
// Module Name: bram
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

//module bram
//#(
//    parameter ADDR_WIDTH = 12,  
//    parameter DATA_WIDTH = 32
//) 
//(
//    input  logic                  clk,
//    input  logic                  we,
//    input  logic [ADDR_WIDTH-1:0] addr,
//    input  logic [DATA_WIDTH-1:0] din,
//    output logic [DATA_WIDTH-1:0] dout
//);

//    (* ram_style = "block" *) logic [DATA_WIDTH-1:0] ram [0:(1<<ADDR_WIDTH)-1];

//    initial begin : init_ram
//        integer i;
//        for (i = 0; i < (1<<ADDR_WIDTH); i++) begin
//            ram[i] = DATA_WIDTH'(6); 
//        end
//    end

//    always_ff @(posedge clk) begin
//        if (we) ram[addr] <= din;    
//        dout <= ram[addr];       
//    end
//endmodule


module bram #(
    parameter ADDR_WIDTH = 12,
    parameter DATA_WIDTH = 32,
    parameter INIT_FILE  = ""
) (
    input  logic clk,
    input  logic we,
    input  logic [ADDR_WIDTH-1:0] addr,
    input  logic [DATA_WIDTH-1:0] din,
    output logic [DATA_WIDTH-1:0] dout
);
    (* ram_style = "block" *) logic [DATA_WIDTH-1:0] ram [0:(1<<ADDR_WIDTH)-1];

    initial begin
        if (INIT_FILE != "")
            $readmemh(INIT_FILE, ram);
        else begin
            integer i;
            for (i = 0; i < (1<<ADDR_WIDTH); i++)
                ram[i] = 6;
        end
    end

    always_ff @(posedge clk) begin
        if (we) ram[addr] <= din;
        dout <= ram[addr];
    end
endmodule