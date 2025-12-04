//`timescale 1ns / 1ns
//module spike_tb;

//  // ==============================
//  // Parameters
//  // ==============================
//  localparam INPUT_NUM  = 784;
//  localparam OUTPUT_NUM = 400;
//  localparam INIT_IMG = "D:/RTL_Pj/Spike/Spiker.srcs/sim_1/image0/image0.mem";

//  // ==============================
//  // Signals
//  // ==============================
//  logic clk_p = 0;
//  logic clk_n = 1;
//  logic reset_n;
//  logic start;
//  logic done;
//  logic load_done;
//  logic [7:0] output_nums [OUTPUT_NUM-1:0];
//  int max_idx = 0;
//  int max_val = 0;

//  // ==============================
//  // DUT (đã sửa dùng clk_p/clk_n)
//// ==============================
//  spiker_top #(
//    .INPUT_NUM   (INPUT_NUM), 
//    .OUTPUT_NUMS (OUTPUT_NUM),
//    .INIT_IMG    (INIT_IMG)
//  ) dut (
//    .clk_p     (clk_p),
//    .clk_n     (clk_n),
//    .reset_n   (reset_n),
//    .start     (start),
//    .done      (done),
//    .load_done (load_done)
//  );

//  assign output_nums = dut.output_nums;

//  // ==============================
//  // Clock generation (DIFF CLK)
//  // ==============================
//  always #4 clk_p = ~clk_p;
//  always @(*) clk_n = ~clk_p;

//  // ==============================
//  // Stimulus (GIỮ NGUYÊN 100%)
//// ==============================
//  initial begin
//    reset_n = 0;
//    start   = 0;

//    repeat (2) @(posedge clk_p);
//    reset_n = 1;
//    @(posedge clk_p);

//    $display("[TB] Loaded from BRAM at time %0t", $time);
//    wait(load_done == 1);
//    @(posedge clk_p);
//    $display("[TB] Data load completed at time %0t", $time);

//    start = 1;
//    @(posedge clk_p);
//    start = 1;

//    repeat(5) @(posedge clk_p);
//    while(!done) @(posedge clk_p);
//    $display("[INFO] Processing completed at time %0t", $time);

//    max_idx = 0;
//    max_val = 0;
//    for (int i = 0; i < OUTPUT_NUM; i++) begin
//      if (output_nums[i] > max_val) begin
//        max_val = output_nums[i];
//        max_idx = i;
//      end
//    end

//    $display("======================================");
//    $display(" Top Output Neuron Index = %d", max_idx);
//    $display(" Top Output Value        = %d", max_val);
//    $display("======================================");
    
////    while(done) @(posedge clk_p);
////    while(!done) @(posedge clk_p);
    
    
//    #100;
//    $finish;
//  end

//endmodule


`timescale 1ns/1ns
module spike_tb;

  // ============================
  // Parameters
  // ============================
  localparam INPUT_NUM  = 784;
  localparam OUTPUT_NUM = 400;
  localparam NUM_IMAGES = 10;

  // ============================
  // Signals
  // ============================
  logic clk_p = 0;
  logic clk_n = 1;
  logic reset_n;
  logic start;
  logic done;
  logic load_done;

  logic [7:0] output_nums [OUTPUT_NUM-1 : 0];

  int max_idx;
  int max_val;
  integer fout;   // file output
  // ============================
  // DUT
  // ============================
  spiker_top #(
    .INPUT_NUM   (INPUT_NUM),
    .OUTPUT_NUMS (OUTPUT_NUM)
  ) dut (
    .clk_p     (clk_p),
    .clk_n     (clk_n),
    .reset_n   (reset_n),
    .start     (start),
    .done      (done),
    .load_done (load_done)
  );

  assign output_nums = dut.output_nums;

  // ============================
  // Clock generation (DIFF)
  // ============================
  always #4 clk_p = ~clk_p;
  always @(*) clk_n = ~clk_p;

  // ============================
  // TASK: RUN 1 IMAGE
  // ============================
  task run_image(input string path,input int idx);
    begin
      // 1. Load dữ liệu ảnh
      dut.load_image(path);

      // 2. Reset DUT
      reset_n = 0;
      start   = 0;
      repeat(4) @(posedge clk_p);
      reset_n = 1;

      // 3. Chờ load_done
//      wait(load_done);
      while (!load_done) @(posedge clk_p);

      @(posedge clk_p);

      // 4. Start
      start = 1;
      @(posedge clk_p);
      start = 0;

      // 5. Chờ done = 1
//      wait(done);
      @(posedge clk_p);
      while (!done) @(posedge clk_p);
      // 6. Tìm output max
      max_idx = 0;
      max_val = 0;
      for (int j = 0; j < OUTPUT_NUM; j++) begin
        if (output_nums[j] > max_val) begin
          max_val = output_nums[j];
          max_idx = j;
        end
      end

      $display("IMG[%0d] => Output_max = %0d (value=%0d) at %0t ns",
               idx, max_idx, max_val, $time);
      // === GHI VÀO FILE ===
      $fdisplay(fout, "%0d", max_idx);
    end
  endtask


  // ============================
  // MAIN SIMULATION
  // ============================
  initial begin
    $display("===== START TESTBENCH =====");
    // mở file output
    fout = $fopen("D:/code_project/python/STDP_DC/out_rtl.txt", "a");
    if (!fout) begin
      $display("[ERROR] Cannot open output_pred.txt");
      $finish;
    end
    
    for (int i = 0; i < 1; i++) begin
      string img_path;
      img_path = $sformatf("D:/RTL_Pj/Spike/Spiker.srcs/sim_1/image9/image%0d.mem", i);

      run_image(img_path, i);
    end
    
    $fclose(fout);
    
//    $display("===== ALL IMAGES DONE =====");
    #100;
    $finish;
  end

endmodule
