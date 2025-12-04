import numpy as np
import os

# ================================================================
# Constants
# ================================================================
INPUT_NUM = 784
LAYER_NUM = 1
OUTPUT_NUM = 400

# ================================================================
# Function soft_spike_fast (vectorized)
# ================================================================
def soft_spike_fast(input_nums, layer_desc, exc_weight, inh_weight, v_th):
    TIME_STEPS = 350
    v_rest = 320    # 5 * 2^6
    shift = 10

    # Bảng LFSR 
    lfsr_table = np.array([
        75,151,46,92,184,112,224,192,129,3,6,12,25,50,100,201,146,36,73,147,38,77,155,55,110,220,
        185,114,228,200,144,32,65,130,5,10,21,43,86,173,91,182,109,218,181,107,214,172,89,178,101,
        203,150,44,88,176,97,195,135,15,31,62,125,251,246,237,219,183,111,222,189,122,245,235,215,
        174,93,186,116,232,209,162,68,136,16,33,67,134,13,27,54,108,216,177,99,199,143,30,60,121,
        243,231,206,156,57,115,230,204,152,49,98,197,139,22,45,90,180,105,210,164,72,145,34,69,138,
        20,41,82,165,74,149,42,84,169,83,167,78,157,59,119,238,221,187,118,236,217,179,103,207,158,
        61,123,247,239,223,191,126,253,250,244,233,211,166,76,153,51,102,205,154,53,106,212,168,81,
        163,70,140,24,48,96,193,131,7,14,29,58,117,234,213,170,85,171,87,175,95,190,124,249,242,229,
        202,148,40,80,161,66,132,9,19,39,79,159,63,127,255,254,252,248,240,225,194,133,11,23,47,94,
        188,120,241,227,198,141,26,52,104,208,160,64,128,1,2,4,8,17,35,71,142,28,56,113,226,196,137,
        18, 37
    ], dtype=np.uint8)

    outN = layer_desc[-1]
    v_mem = np.zeros(outN, dtype=np.int32)
    spikes_prev = np.zeros(outN, dtype=bool)
    spike_count = np.zeros(outN, dtype=np.int32)

    input_nums = np.array(input_nums, dtype=np.uint8)
    exc_weight = np.array(exc_weight, dtype=np.int32)
    inh_weight = np.array(inh_weight, dtype=np.int32)

    # --- Đảm bảo v_th là mảng vector có cùng kích thước ---
    v_th = np.array(v_th, dtype=np.int32)
    if v_th.size != outN:
        raise ValueError(f"v_th length mismatch: expected {outN}, got {v_th.size}")
    
    for t in range(TIME_STEPS):
        # print(f"\n===== TIME STEP {t} =====")

        # === 2) Leak (luôn leak) ===
        old_v = v_mem.copy()
        v_mem -= (v_mem >> shift)
        v_mem = np.maximum(v_mem, 0)
        # if not np.array_equal(v_mem, old_v):
            # print("Leak update -> v_mem:", v_mem[200])

        # === 3) Excitation ===
        input_spikes = input_nums > lfsr_table[t % len(lfsr_table)]
        if np.any(input_spikes):
            total_exc = exc_weight[input_spikes].sum(axis=0)
            old_v = v_mem.copy()
            v_mem = np.minimum(v_mem + total_exc, 4095)
            # print("Exc update -> v_mem:", v_mem[200])

        # === 4) Inhibition ===
        if np.any(spikes_prev):
            total_inh = inh_weight[spikes_prev].sum(axis=0)
            old_v = v_mem.copy()
            v_mem = np.maximum(v_mem - total_inh, 0)
            # print("Inh update -> v_mem:", v_mem[200])
        
        # === 1) Spike check đầu chu kỳ ===
        spikes = v_mem >= v_th
        spike_count += spikes.astype(np.int32)

        # Reset v_mem nếu spike
        if np.any(spikes):
            v_mem[spikes] = v_rest
            # print("Reset do spike -> v_mem:", v_mem[200])
            # if t == 130: print(np.where(spikes == 1)[0])

        # === 5) Lưu spike cho cycle kế tiếp ===
        spikes_prev = spikes


    # ==========================================================
    # === Check spike lần CUỐI sau khi kết thúc mô phỏng ========
    # ==========================================================

    spikes_final = v_mem >= v_th
    spike_count += spikes_final.astype(np.int32)

    # Reset cuối cùng
    v_mem[spikes_final] = v_rest

    # === Xuất output ===
    output_nums = (spike_count * 255 // TIME_STEPS).astype(np.int32)
    return output_nums.tolist()

    

    # for t in range(TIME_STEPS):
    #     input_spikes = input_nums > lfsr_table[t % len(lfsr_table)]

    #     v_mem -= v_mem >> shift
    #     v_mem = np.maximum(v_mem, 0)

    #     if np.any(input_spikes):
    #         total_exc = exc_weight[input_spikes].sum(axis=0)
    #         v_mem = np.minimum(v_mem + total_exc, 4095)

    #     if np.any(spikes_prev):
    #         total_inh = inh_weight[spikes_prev].sum(axis=0)
    #         v_mem = np.maximum(v_mem - total_inh, 0)

    #     # --- Detect spikes dùng v_th vector ---
    #     spikes = v_mem > v_th
    #     v_mem[spikes] = v_rest
    #     spike_count += spikes.astype(np.int32)
    #     spikes_prev = spikes

    # output_nums = (spike_count * 255 // TIME_STEPS).astype(np.int32)
    return output_nums.tolist()

# ================================================================
# Function: check_result
# ================================================================
def check_result(output_nums):
    labels = [
        7,3,2,2,1,5,6,2,5,0,0,3,1,4,0,2,4,7,6,3,0,0,6,8,8,2,0,2,3,1,6,6,7,5,2,9,6,0,2,3, 
        7,2,0,3,4,3,6,2,2,2,2,8,6,6,2,6,4,7,4,0,0,8,9,8,8,2,8,6,8,9,2,3,9,2,8,1,6,7,7,6,
        3,5,9,8,9,6,3,6,0,4,4,1,6,2,4,6,9,3,0,5,7,0,3,3,8,3,8,1,6,8,9,9,3,2,6,5,0,3,7,1,
        5,6,0,0,9,2,2,5,8,3,7,8,0,6,9,0,3,9,4,4,0,4,9,4,4,8,4,0,9,3,2,7,3,3,0,9,9,0,7,0,
        9,6,5,0,9,8,1,4,7,7,3,2,7,8,7,1,2,7,2,4,8,3,0,1,7,9,5,8,4,5,7,6,7,2,6,5,2,9,0,6,
        0,0,9,2,8,3,0,3,0,4,4,0,8,6,6,3,9,0,8,7,8,5,2,0,4,6,9,9,2,3,9,8,6,1,3,5,6,6,9,8,
        5,3,3,2,1,9,3,6,5,2,0,8,8,9,5,0,8,3,3,1,5,1,5,0,8,2,5,9,9,4,0,2,1,3,9,6,8,5,7,7, 
        2,4,6,0,0,3,4,2,5,8,5,6,2,8,0,0,2,7,4,2,3,4,8,8,0,3,0,9,5,7,5,5,2,6,5,0,2,8,2,4,
        7,1,7,8,9,4,6,6,7,6,2,6,7,0,2,5,9,9,2,6,3,3,6,0,5,6,0,0,2,3,0,3,5,7,4,9,4,8,6,1, 
        3,5,8,1,4,0,1,0,5,0,4,8,0,9,7,3,0,5,1,5,4,7,0,3,2,7,3,3,2,1,7,0,9,0,2,3,8,9,1,8
    ]
    max_idx = int(np.argmax(output_nums))
    print(f"{max_idx}")
    # print(f"maxIdx: {max_idx}, Predicted label : {labels[max_idx]}")
    return labels[max_idx]

# ================================================================
# Function: run_image_batch
# ================================================================
def run_image_batch(exc_weight, inh_weight, v_th):
    layer_desc = [OUTPUT_NUM]
    correct_count = 0

    for digit in range(0, 10):
        correct_in_class = 0
        for img_idx in range(0,10):
            filename = f"D:/RTL_Pj/Spike/Spiker.srcs/sim_1/image{digit}/image{img_idx}.mem"
            if not os.path.exists(filename):
                raise FileNotFoundError(f"Cannot open file {filename}")

            with open(filename, "r") as f:
                input_nums = [int(line.strip(), 16) for line in f.readlines()[:INPUT_NUM]]

            output_nums = soft_spike_fast(input_nums, layer_desc, exc_weight, inh_weight, v_th)
            label = check_result(output_nums)
            if label == digit:
                correct_in_class += 1

        correct_count += correct_in_class
        # print(f"Image {digit}: {correct_in_class}/10 correct")

    print("===========================================")
    print(f"Total correct: {correct_count}/100")
    print(f"Accuracy: {correct_count:.2f}%")
    print("===========================================")

# ================================================================
# Main entry
# ================================================================
if __name__ == "__main__":
    exc_weight = np.zeros((INPUT_NUM, OUTPUT_NUM), dtype=int)
    inh_weight = np.zeros((OUTPUT_NUM, OUTPUT_NUM), dtype=int)

    with open("D:/RTL_Pj/Spike/Spiker.srcs/sim_1/exc.mem", "r") as f_exc:
        for i in range(INPUT_NUM):
            for n in range(OUTPUT_NUM):
                line = f_exc.readline()
                if not line:
                    raise ValueError(f"Cannot read exc.mem at {i},{n}")
                exc_weight[i][n] = int(line.strip(), 16)


    # with open("D:/RTL_Pj/Spike/Spiker.srcs/sim_1/inh.mem", "r") as f_inh:
    #     for i in range(OUTPUT_NUM):
    #         for n in range(OUTPUT_NUM):
    #             line = f_inh.readline()
    #             if not line:
    #                 raise ValueError(f"Cannot read inh.mem at {i},{n}")
    #             inh_weight[i][n] = int(line.strip(), 16)
    for i in range(OUTPUT_NUM):
        for n in range(OUTPUT_NUM):
            if i == n:
                inh_weight[i][n] = 0
            else:
                inh_weight[i][n] = 480


    # --- Đọc v_th từ file npy ---
    v_th_path = "D:/code_project/python/STDP_DC/old_weight/theta_A_adapt.npy"
    if not os.path.exists(v_th_path):
        raise FileNotFoundError(f"Cannot find file {v_th_path}")
    v_th = np.load(v_th_path)

    # --- Chạy batch test ---
    run_image_batch(exc_weight, inh_weight, v_th)
