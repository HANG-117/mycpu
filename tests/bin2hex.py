import sys

if len(sys.argv) != 3:
    print("用法: python bin2hex.py <input.bin> <output.hex>")
    sys.exit(1)

with open(sys.argv[1], 'rb') as f_in, open(sys.argv[2], 'w') as f_out:
    while True:
        # 每次读取 4 个字节 (32-bit)
        chunk = f_in.read(4)
        if not chunk:
            break
        # 如果最后不足 4 字节，用 0 补齐
        if len(chunk) < 4:
            chunk += b'\x00' * (4 - len(chunk))
        
        # 将 4 字节转换为小端模式的 32 位十六进制字符串
        # RISC-V 是小端架构，内存中的 13 01 01 00 会变成 0x00010113
        val = int.from_bytes(chunk, byteorder='little')
        f_out.write(f"{val:08x}\n")