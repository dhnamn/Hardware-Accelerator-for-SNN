# #### Create 400 file mem 


# import numpy as np
# import os

# def float_to_fixed_unsigned(value, int_bits=2, frac_bits=6):
#     """Chuyển số thực dương sang định dạng fixed-point không dấu."""
#     scaled = round(value / 20 * (2 ** frac_bits))
#     max_val = (1 << (int_bits + frac_bits)) - 1
#     return int(min(max(scaled, 0), max_val))


# def generate_mem_files(weight_path, dest_path_in, dest_path_inh, num_neurons=400, num_inputs=784):
#     """
#     Sinh ra nhiều file .mem riêng lẻ:
#       - dest_path_in/neuron_<id>_input.mem: trọng số input→neuron
#       - dest_path_inh/neuron_<id>_inh.mem: trọng số neuron→neuron
#     Lưu dữ liệu dạng HEX (uppercase, 8-bit thấp)
#     """
#     # === Tạo thư mục đích nếu chưa có ===
#     os.makedirs(dest_path_in, exist_ok=True)
#     os.makedirs(dest_path_inh, exist_ok=True)

#     # === Đọc file npy chứa [input_id, neuron_id, weight] ===
#     data = np.load(weight_path)
#     assert data.shape[1] == 3, "File npy phải có 3 cột: input_id, neuron_id, weight"

#     # === Gom trọng số theo neuron ===
#     weights_by_neuron = [[] for _ in range(num_neurons)]
#     for inp, neu, w in data:
#         fixed_w = float_to_fixed_unsigned(w)
#         weights_by_neuron[int(neu)].append(fixed_w)

#     # === Ghi ra file .mem cho từng neuron (input → neuron) ===
#     for n in range(num_neurons):
#         filename = os.path.join(dest_path_in, f"neuron_{n}_input.mem")
#         with open(filename, "w") as f:
#             for w in weights_by_neuron[n]:
#                 # Chỉ ghi 8 bit thấp, dạng HEX 2 ký tự
#                 f.write(f"{(w & 0xFF):02X}\n")
#         print(f" Created {filename} ({len(weights_by_neuron[n])} values)")

#     # === Ghi ra file .mem cho kết nối ức chế (inh → neuron) ===
#     for n in range(num_neurons):
#         filename = os.path.join(dest_path_inh, f"neuron_{n}_inh.mem")
#         with open(filename, "w") as f:
#             for m in range(num_neurons):
#                 w = 0 if n == m else 15 * (2 ** 5)  # self=0, others=15
#                 f.write(f"{(w & 0xFF):02X}\n")  # cũng chỉ 8 bit thấp
#         print(f" Created {filename} ({num_neurons} values)")


# # ==============================
# # Example usage
# # ==============================
# generate_mem_files(
#     weight_path="./old_weight/XeAe.npy",
#     dest_path_in="D:/RTL_Pj/Spike/Spiker.srcs/sources_1/bram_mem/exc",
#     dest_path_inh="D:/RTL_Pj/Spike/Spiker.srcs/sources_1/bram_mem/inh",
#     num_neurons=400,
#     num_inputs=784
# )





###  Create 2 file mem 

import numpy as np
import os

def float_to_fixed_unsigned(value, int_bits=3, frac_bits=6):
    """Chuyển số thực dương sang định dạng fixed-point không dấu."""
    scaled = round(value / 20 * (2 ** frac_bits))
    max_val = (1 << (int_bits + frac_bits)) - 1
    return int(min(max(scaled, 0), max_val))

def generate_mem_files(weight_path, dest_exc_path, dest_inh_path, num_neurons=400, num_inputs=784):
    """
    Sinh ra 2 file:
      - exc.mem: trọng số input → neuron (784 * 400 dòng)
      - inh.mem: trọng số neuron → neuron (400 * 400 dòng)
    """
    # === Tạo thư mục đích nếu cần ===
    os.makedirs(os.path.dirname(dest_exc_path), exist_ok=True)
    os.makedirs(os.path.dirname(dest_inh_path), exist_ok=True)

    # === Đọc file npy chứa [input_id, neuron_id, weight] ===
    data = np.load(weight_path)
    assert data.shape[1] == 3, "File npy phải có 3 cột: input_id, neuron_id, weight"

    # === Tạo ma trận exc [num_inputs x num_neurons] ===
    exc_weights = np.zeros((num_inputs, num_neurons), dtype=int)
    for inp, neu, w in data:
        exc_weights[int(inp), int(neu)] = float_to_fixed_unsigned(w)

    # === Ghi file EXC ===
    with open(dest_exc_path, "w") as f_exc:
        for i in range(num_inputs):
            for n in range(num_neurons):
                f_exc.write(f"{exc_weights[i, n]}\n")
    print(f" Created {dest_exc_path} ({num_inputs*num_neurons} values)")

    # === Ghi file INH (giả lập: self=0, others=15/2) ===
    with open(dest_inh_path, "w") as f_inh:
        for i in range(num_neurons):
            for j in range(num_neurons):
                w = 0 if i == j else (15*(2 ** 5))
                f_inh.write(f"{w}\n")
    print(f" Created {dest_inh_path} ({num_neurons*num_neurons} values)")

# ==============================
# Example usage
# ==============================
generate_mem_files(
    weight_path="./old_weight/XeAe.npy",
    dest_exc_path="D:/RTL_Pj/Spike/Spiker.srcs/sim_1/exc.mem",
    dest_inh_path="D:/RTL_Pj/Spike/Spiker.srcs/sim_1/inh.mem",
    num_neurons=400,
    num_inputs=784
)


# ##### Create input image mem


# import numpy as np
# from PIL import Image
# import os

# # Thư mục chứa ảnh đầu vào và thư mục lưu file mem
# src_dir = "D:/code_project/python/STDP/MNIST/testing/9"
# dest_dir = "D:/RTL_Pj/Spike/Spiker.srcs/sim_1/image9"
# os.makedirs(dest_dir, exist_ok=True)

# # Lấy danh sách ảnh PNG trong thư mục
# image_files = sorted([f for f in os.listdir(src_dir) if f.endswith(".png")])

# # Giới hạn 10 ảnh đầu tiên
# for idx, img_name in enumerate(image_files[:10]):
#     img_path = os.path.join(src_dir, img_name)
#     img = Image.open(img_path).convert("L").resize((28, 28))
#     pixels = np.array(img).flatten()

#     mem_path = os.path.join(dest_dir, f"image{idx}.mem")
#     with open(mem_path, "w") as f:
#         for val in pixels:
#             f.write(f"{val:02X}\n")  # ghi dạng HEX 2 ký tự
#     print(f" Created {mem_path} with {len(pixels)} pixels (HEX format)")




# import numpy as np
# import os

# # ====== Cấu hình ======
# old_path = r"D:/code_project/python/STDP_DC/old_weight/theta_A.npy"
# new_path = r"D:/code_project/python/STDP_DC/old_weight/theta_A_adapt.npy"
# mem_path = r"D:/RTL_Pj/Spike/Spiker.srcs/sources_1/bram_mem/threshold/theta_A.mem"

# # ====== Đọc file cũ ======
# if not os.path.exists(old_path):
#     raise FileNotFoundError(f"Không tìm thấy file: {old_path}")

# v_th_old = np.load(old_path)

# # ====== Scale và làm tròn ======
# scale_factor = 1000 * (2 ** 6)  # V -> mV -> 6 bit fraction
# v_th_new = np.round(v_th_old * scale_factor).astype(np.int32)

# # ====== Lưu file npy mới ======
# np.save(new_path, v_th_new)
# print(f"Đã tạo file NPY mới: {new_path}")
# print(f"Số lượng phần tử: {len(v_th_new)}")

# # ====== Tạo file .mem ======
# v_th_uint16 = v_th_new.astype(np.uint16)
# with open(mem_path, "w") as f:
#     for value in v_th_uint16:
#         f.write(f"{value & 0xFFF:03x}\n")  # 3 ký tự hex, 12 bit

# print(f"Đã tạo file MEM: {mem_path}")

