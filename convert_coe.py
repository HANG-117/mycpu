import os
import re
import glob

base_dir = os.path.expanduser("~/projects/mycpu--")
src_base = os.path.join(base_dir, "fpga_build", "import")

def coe_to_hex(coe_path, hex_path):
    if not os.path.exists(coe_path):
        return
    with open(coe_path, 'r') as f:
        lines = f.readlines()
    
    hex_data = []
    for line in lines:
        line = line.strip()
        # 跳过空行和 Vivado 的 memory_initialization 表头
        if not line or line.startswith("memory_"):
            continue
        # 删掉末尾的逗号和分号
        clean_line = re.sub(r'[,;]', '', line)
        if clean_line:
            hex_data.append(clean_line)
            
    with open(hex_path, 'w') as f:
        f.write("\n".join(hex_data) + "\n")
    print(f"✅ 生成成功: {os.path.basename(hex_path)}")

# 遍历 src0, src1, src2...
for src_dir in sorted(glob.glob(os.path.join(src_base, "src*"))):
    folder_name = os.path.basename(src_dir)
    # 提取文件夹名字里的数字 (比如 src1 提取出 1)
    num_str = "".join(filter(str.isdigit, folder_name))
    if not num_str: continue

    irom_coe = os.path.join(src_dir, "irom.coe")
    dram_coe = os.path.join(src_dir, "dram.coe")

    inst_hex = os.path.join(base_dir, f"inst{num_str}.hex")
    data_hex = os.path.join(base_dir, f"data{num_str}.hex")

    coe_to_hex(irom_coe, inst_hex)
    coe_to_hex(dram_coe, data_hex)

print("\n🎉 所有 COE 文件已成功转换为纯 Hex 机器码！")
