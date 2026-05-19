import sys

def coe_to_bin(coe_file, bin_file):
    with open(coe_file, 'r') as f:
        lines = f.readlines()
    
    # 跳过 header（通常包含 memory_initialization_radix=16 等）
    # 假设数据从 data_radix 之后的行开始
    data = []
    for line in lines:
        line = line.strip().replace(',', '').replace(';', '')
        if line and not line.startswith('memory_initialization'):
            # 将每个 hex 字符串转为 bytes
            data.extend(bytes.fromhex(line.zfill(8))) # 假设是 32 位数据

    with open(bin_file, 'wb') as f:
        f.write(bytes(data))

if __name__ == "__main__":
    coe_to_bin(sys.argv[1], sys.argv[2])