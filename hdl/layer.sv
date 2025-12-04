`timescale 1ns / 1ps
module layer
#(
    parameter EXC_IN_NUM = 784,
    parameter NEURON_NUM = 400,
    parameter ADDR_WIDTH = 10,
    parameter NEURON_W = 16,
    parameter WEIGHT_W = 8,
    parameter WEIGHT_INH_W = 12,
    parameter SHIFT = 10,
    parameter V_TH = 4160,
    parameter V_REST = 320,
    parameter INH_WEIGHT = 480
)
(
    input  logic                     clk,
    input  logic                     reset_n,
    input  logic                     start,
    input  logic [EXC_IN_NUM-1:0]    exc_spikes,

    output logic                     layer_ready,
    output logic [NEURON_NUM-1:0]    out_spikes,
    output logic                     load_done  
);

    // ==============================
    // Internal wires
    // ==============================
    logic exc_spike, inh_spike;
    logic [ADDR_WIDTH-1:0] exc_addr, inh_addr;
    logic exc_en, inh_en;

    logic [WEIGHT_W-1:0] exc_weights [NEURON_NUM-1:0];
    logic [WEIGHT_INH_W-1:0] inh_weights [NEURON_NUM-1:0];
    logic [NEURON_W-1:0] v_th_array [NEURON_NUM-1:0];

    logic [NEURON_NUM-1:0] neuron_ready;
    logic neurons_ready;

    logic [ADDR_WIDTH-1:0] vth_load_counter, vth_load_counter_d;
    
//    (* mark_debug = "true" *) wire [NEURON_W-1:0] v_mem_debug;
//    (* mark_debug = "true" *) wire [1:0] update_sel_debug;

    assign neurons_ready = &neuron_ready;
    
    // ==============================
    // Spike Controller
    // ==============================
    spike_ctrl #(
        .EXC_IN_NUM (EXC_IN_NUM),
        .INH_IN_NUM (NEURON_NUM),
        .ADDR_WIDTH (ADDR_WIDTH)
    ) u_spike_ctrl (
        .clk           (clk),
        .reset_n       (reset_n),
        .start         (start),
        .neurons_ready (neurons_ready),
        .exc_spikes    (exc_spikes),
        .inh_spikes    (out_spikes), 
        .exc_spike     (exc_spike),
        .inh_spike     (inh_spike),
        .exc_addr      (exc_addr),
        .inh_addr      (inh_addr),
        .exc_en        (exc_en),
        .inh_en        (inh_en),
        .ready         (layer_ready)
    );

    // ==============================
    // Excitatory Weights
    // ==============================
    genvar n;
    generate
        for (n = 0; n < NEURON_NUM; n++) begin : GEN_BRAMS
            bram #(
                .ADDR_WIDTH (ADDR_WIDTH),
                .DATA_WIDTH (WEIGHT_W),
                .INIT_FILE  ($sformatf("D:/RTL_Pj/Spike/Spiker.srcs/sources_1/bram_mem/exc/neuron_%0d_input.mem", n))
            ) u_exc_weight_bram (
                .clk   (clk),
                .we    (1'b0),
                .addr  (exc_addr),
                .din   ('0),
                .dout  (exc_weights[n])
            );

            always_ff @(posedge clk) begin
                inh_weights[n] <= (inh_addr == n[ADDR_WIDTH-1:0]) ? '0 : INH_WEIGHT;
            end
        end
    endgenerate

    // ==============================
    // Threshold BRAM
    // ==============================
    logic [NEURON_W-1:0] vth_data;
    bram #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(NEURON_W),
        .INIT_FILE("D:/RTL_Pj/Spike/Spiker.srcs/sources_1/bram_mem/threshold/theta_A.mem")
    ) u_vth_bram (
        .clk(clk),
        .we(1'b0),
        .addr(vth_load_counter),
        .din('0),
        .dout(vth_data)
    );

    // ==============================
    // Load v_th_array từ BRAM
    // ==============================
    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            vth_load_counter <= 0;
            vth_load_counter_d <= 0;
            load_done <= 0;
        end else begin
            vth_load_counter_d <= vth_load_counter;
    
            if (!load_done) begin
                
                v_th_array[vth_load_counter_d] <= vth_data;
    
                if (vth_load_counter < NEURON_NUM)
                    vth_load_counter <= vth_load_counter + 1;
                else
                    load_done <= 1;
            end
        end
    end
    
//    initial begin
//        $readmemh("D:/RTL_Pj/Spike/Spiker.srcs/sources_1/bram_mem/threshold/theta_A.mem", v_th_array);
//    end

    // ==============================
    // Neurons
    // ==============================
    generate
        for (n = 0; n < NEURON_NUM; n++) begin : GEN_NEURON
//            assign inh_weight_sel = (inh_addr == n[ADDR_WIDTH-1:0]) ? '0 : INH_WEIGHT;
            
            neuron #(
                .WEIGHT_W (WEIGHT_W),
                .NEURON_W (NEURON_W),
                .SHIFT    (SHIFT),
                .V_TH     (V_TH),
                .V_REST   (V_REST)
            ) u_neuron (
                .clk         (clk),
                .reset_n     (reset_n),
                .exc_en      (exc_en),
                .inh_en      (inh_en),
                .exc_spike   (exc_spike),
                .inh_spike   (inh_spike),
                .exc_weight  (exc_weights[n]), 
                .inh_weight  (inh_weights[n]),     
                .spike_out   (out_spikes[n]),
                .neuron_ready(neuron_ready[n]),
                .v_th        (v_th_array[n])
            );
        end
    endgenerate
    
//    assign v_mem_debug = GEN_NEURON[147].u_neuron.u_neuron_dp.v_mem;
//    assign update_sel_debug = GEN_NEURON[147].u_neuron.update_sel;

endmodule
