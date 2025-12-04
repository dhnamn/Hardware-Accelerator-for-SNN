`timescale 1ns / 1ps 
module spiker_top
#(
    parameter INPUT_NUM  = 784,
    parameter OUTPUT_NUMS = 400,
    parameter CYCLE_NUM = 350,
    parameter LAYER_NUM = 1,
    parameter V_TH = 800,
    parameter V_REST = 320,
    parameter NEURON_W = 12,
    parameter WEIGHT_W = 8,
    parameter WEIGHT_INH_W = 12,
    parameter ADDR_WIDTH = 10,
    parameter SHIFT = 10,
    parameter LAYER_1_NN = 400,
    parameter INIT_IMG = "D:/RTL_Pj/Spike/Spiker.srcs/sim_1/image0/image0.mem"
)
(
//    input  logic                        clk,
    input  logic    clk_p,
    input  logic    clk_n,
    input  logic                        reset_n,
    input  logic                        start,
//    input  logic [7:0] pixels [INPUT_NUM-1:0],
    (* mark_debug = "true" *) output logic   done,
    (* mark_debug = "true" *) output logic   load_done 
);

    // ==============================
    // Internal wires
    // ==============================
    logic clk;
//    logic reset_n;
//    logic start;
    logic [7:0] pixels [INPUT_NUM-1:0];
    logic in_ready;
    logic [INPUT_NUM-1:0] in_spikes;

    logic layer1_ready;
    logic [OUTPUT_NUMS-1:0] layer1_out_spikes;
    (* dont_touch = "yes" *) logic  [7:0] output_nums [OUTPUT_NUMS-1:0];

    logic out_ready;

    (* mark_debug = "true" *) logic all_ready;
    logic start_all;
    logic stop_input;
    logic pre_done;

    logic [ADDR_WIDTH-1:0] pixel_load_counter, pixel_load_counter_d;
    logic pixel_load_done_reg, layer1_load_done;
    logic [7:0] pixel_data;
    
//    vio_reset vio_rst(
//        .clk        (clk),
//        .probe_out0 (reset_n)
//    );
    
//     vio_start vio_str(
//        .clk        (clk),
//        .probe_out0 (start)
//    );
    
    // Differential input buffer for clocks
    IBUFDS #(
        .DIFF_TERM("TRUE")    // Enable differential termination
//        .IBUF_LOW_PWR("FALSE") // High performance mode
    ) ibufds_inst (
        .I(clk_p),    // Differential positive input
        .IB(clk_n),   // Differential negative input
        .O(clk)   // Single-ended clock output
    );
    
//    assign load_done = 1;

    // ==============================
    // Pixel BRAM
    // ==============================
    // Task để testbench gọi
    task load_image(input string fname);
        begin
            $display("[DUT] Loading image from %s at time %t", fname, $time);
            $readmemh(fname, pixels);
        end
    endtask
   

    
//    assign load_done = pixel_load_done_reg & layer1_load_done;
    assign load_done = layer1_load_done;
//    bram #(
//        .ADDR_WIDTH(ADDR_WIDTH),
//        .DATA_WIDTH(8),
//        .INIT_FILE("D:/RTL_Pj/Spike/Spiker.srcs/sim_1/image0/image0.mem")
//    ) u_pixel_bram (
//        .clk(clk),
//        .we(1'b0),
//        .addr(pixel_load_counter),
//        .din(8'd0),
//        .dout(pixel_data)
//    );

//    // Gán pixels từ BRAM
//    always_ff @(posedge clk or negedge reset_n) begin
//        if (!reset_n) begin
//            pixel_load_counter <= 0;
//            pixel_load_done_reg <= 0;
//            pixel_load_counter_d <= 0;
//        end else begin
//            // cấp địa chỉ cho BRAM
//            pixel_load_counter_d <= pixel_load_counter;
    
//            if (!pixel_load_done_reg) begin
    
//                // sau 1 clock, pixel_data sẵn sàng
//                pixels[pixel_load_counter_d] <= pixel_data;
    
//                if (pixel_load_counter < INPUT_NUM)
//                    pixel_load_counter <= pixel_load_counter + 1;
//                else
//                    pixel_load_done_reg <= 1;
//            end
//        end
//    end


//    initial begin
//        $readmemh("D:/RTL_Pj/Spike/Spiker.srcs/sim_1/image0/image0.mem", pixels);
//    end

    // ==============================
    // Input interface
    // ==============================
    input_interface #(
        .INPUT_NUM (INPUT_NUM)
    ) u_input_interface (
        .clk    (clk),
        .reset_n(reset_n),
        .pixels (pixels),
        .start  (start_all),
        .en     (1'b1),
        .stop_input (stop_input),
        .spikes (in_spikes),
        .ready  (in_ready)
    );

    // ==============================
    // Layer 1
    // ==============================
    layer #(
        .V_TH           (V_TH),
        .V_REST         (V_REST),
        .NEURON_W       (NEURON_W),
        .WEIGHT_W       (WEIGHT_W),
        .WEIGHT_INH_W   (WEIGHT_INH_W),
        .ADDR_WIDTH     (ADDR_WIDTH),
        .SHIFT          (SHIFT),
        .EXC_IN_NUM     (INPUT_NUM),
        .NEURON_NUM     (LAYER_1_NN)
    ) u_layer1 (
        .clk        (clk),
        .reset_n    (reset_n),
        .start      (start_all),
        .exc_spikes (in_spikes),
        .layer_ready(layer1_ready),
        .out_spikes (layer1_out_spikes),
        .load_done  (layer1_load_done)  
    );

    // ==============================
    // Output interface
    // ==============================
    output_interface #(
        .OUTPUT_NUMS (OUTPUT_NUMS),
        .CYCLE_NUM   (CYCLE_NUM)
    ) u_output_interface (
        .clk         (clk),
        .reset_n     (reset_n),
        .start       (start_all),
        .done        (done),          
        .layer_ready (layer1_ready),   
        .out_spikes  (layer1_out_spikes),
        .output_nums (output_nums),
        .ready       (out_ready),
        .cycle_done  (pre_done)
    );

    // ==============================
    // Time controller
    // ==============================
    time_ctrl #(
        .CYCLE_NUM  (CYCLE_NUM),
        .LAYER_NUM  (LAYER_NUM)
    ) u_time_ctrl  (
        .clk        (clk),
        .reset_n    (reset_n),
        .start      (start),
        .stop_input (stop_input),
        .all_ready  (all_ready),
        .start_all  (start_all),
        .ready      (pre_done)
    );
    
    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            done <= 0;
        end else begin
            done <= pre_done;
        end
    end

    assign all_ready =  in_ready & layer1_ready & out_ready;

endmodule
