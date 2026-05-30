// ==============================================================================
// test_compress.c - 数据压缩算法测试
// 测试重点：Run-Length Encoding 状态机、大量条件分支、
//          Huffman 编码的移位打包、字节级操作 (SB/LB)、
//          位打包/解包、查表遍历
// ==============================================================================

#include <stdint.h>

#pragma GCC push_options
#pragma GCC optimize ("O0")

// ==========================================
// 1. Run-Length Encoding (RLE) 编码
// ==========================================
// 返回编码后的长度
int rle_encode(const uint8_t* input, int in_len, uint8_t* output) {
    int out_pos = 0;
    int i = 0;

    while (i < in_len) {
        uint8_t current = input[i];
        int count = 1;

        // 计数连续相同字节 (最多 255)
        while (i + count < in_len && input[i + count] == current && count < 255) {
            count++;
        }

        output[out_pos++] = count;
        output[out_pos++] = current;
        i += count;
    }

    return out_pos;
}

// RLE 解码
int rle_decode(const uint8_t* input, int in_len, uint8_t* output) {
    int out_pos = 0;

    for (int i = 0; i < in_len; i += 2) {
        uint8_t count = input[i];
        uint8_t value = input[i + 1];
        for (int j = 0; j < count; j++) {
            output[out_pos++] = value;
        }
    }

    return out_pos;
}

int test_rle() {
    uint8_t input[] = {
        0xAA, 0xAA, 0xAA, 0xAA, 0xAA,  // 5 个 0xAA
        0xBB, 0xBB,                      // 2 个 0xBB
        0xCC,                            // 1 个 0xCC
        0xDD, 0xDD, 0xDD                 // 3 个 0xDD
    };
    int in_len = 11;

    uint8_t encoded[64];
    int enc_len = rle_encode(input, in_len, encoded);

    // 编码后: [5, 0xAA, 2, 0xBB, 1, 0xCC, 3, 0xDD]
    if (enc_len != 8) return 0;
    if (encoded[0] != 5 || encoded[1] != 0xAA) return 0;
    if (encoded[2] != 2 || encoded[3] != 0xBB) return 0;
    if (encoded[4] != 1 || encoded[5] != 0xCC) return 0;
    if (encoded[6] != 3 || encoded[7] != 0xDD) return 0;

    // 解码回去
    uint8_t decoded[64];
    int dec_len = rle_decode(encoded, enc_len, decoded);

    if (dec_len != in_len) return 0;
    for (int i = 0; i < in_len; i++) {
        if (decoded[i] != input[i]) return 0;
    }

    return 1;
}

// ==========================================
// 2. Delta 编码 (差分编码)
// ==========================================
void delta_encode(int32_t* data, int len) {
    int32_t prev = 0;
    for (int i = 0; i < len; i++) {
        int32_t current = data[i];
        data[i] = current - prev;
        prev = current;
    }
}

void delta_decode(int32_t* data, int len) {
    int32_t sum = 0;
    for (int i = 0; i < len; i++) {
        sum += data[i];
        data[i] = sum;
    }
}

int test_delta() {
    int32_t original[] = { 100, 105, 110, 120, 115, 130, 125, 140 };
    int len = 8;
    int32_t encoded[8];

    for (int i = 0; i < len; i++) encoded[i] = original[i];

    // 编码
    delta_encode(encoded, len);
    // 期望: 100, 5, 5, 10, -5, 15, -5, 15
    if (encoded[0] != 100) return 0;
    if (encoded[1] != 5)   return 0;
    if (encoded[3] != 10)  return 0;
    if (encoded[4] != -5)  return 0;

    // 解码
    delta_decode(encoded, len);
    for (int i = 0; i < len; i++) {
        if (encoded[i] != original[i]) return 0;
    }

    return 1;
}

// ==========================================
// 3. Zigzag 编码 (有符号整数 -> 无符号整数)
// ==========================================
uint32_t zigzag_encode(int32_t n) {
    // (n << 1) ^ (n >> 31)
    return ((uint32_t)n << 1) ^ ((uint32_t)(n >> 31));
}

int32_t zigzag_decode(uint32_t n) {
    // (n >> 1) ^ -(n & 1)
    return (int32_t)((n >> 1) ^ -(int32_t)(n & 1));
}

int test_zigzag() {
    // 0 -> 0
    if (zigzag_encode(0) != 0) return 0;
    if (zigzag_decode(0) != 0) return 0;

    // -1 -> 1
    if (zigzag_encode(-1) != 1) return 0;
    if (zigzag_decode(1) != -1) return 0;

    // 1 -> 2
    if (zigzag_encode(1) != 2) return 0;
    if (zigzag_decode(2) != 1) return 0;

    // -2 -> 3
    if (zigzag_encode(-2) != 3) return 0;
    if (zigzag_decode(3) != -2) return 0;

    // 2 -> 4
    if (zigzag_encode(2) != 4) return 0;
    if (zigzag_decode(4) != 2) return 0;

    // 往返测试
    for (int32_t v = -100; v <= 100; v++) {
        uint32_t zz = zigzag_encode(v);
        int32_t back = zigzag_decode(zz);
        if (back != v) return 0;
    }

    return 1;
}

// ==========================================
// 4. Base64 编码 (简化版，只处理几个字符)
// ==========================================
static const char b64_chars[] =
    "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";

int base64_encode_len(int raw_len) {
    return ((raw_len + 2) / 3) * 4;
}

void base64_encode(const uint8_t* input, int in_len, char* output) {
    int out_pos = 0;
    int i = 0;

    while (i < in_len) {
        uint32_t triple = 0;
        int remaining = in_len - i;

        // 取 3 个字节
        triple |= (uint32_t)input[i] << 16;
        if (i + 1 < in_len) triple |= (uint32_t)input[i + 1] << 8;
        if (i + 2 < in_len) triple |= (uint32_t)input[i + 2];

        // 输出 4 个字符
        output[out_pos++] = b64_chars[(triple >> 18) & 0x3F];
        output[out_pos++] = b64_chars[(triple >> 12) & 0x3F];

        if (remaining >= 2) {
            output[out_pos++] = b64_chars[(triple >> 6) & 0x3F];
        } else {
            output[out_pos++] = '=';
        }

        if (remaining >= 3) {
            output[out_pos++] = b64_chars[triple & 0x3F];
        } else {
            output[out_pos++] = '=';
        }

        i += 3;
    }
}

int test_base64() {
    // "Man" -> "TWFu"
    uint8_t input1[] = { 'M', 'a', 'n' };
    char output1[8];
    base64_encode(input1, 3, output1);

    if (output1[0] != 'T' || output1[1] != 'W' ||
        output1[2] != 'F' || output1[3] != 'u') return 0;

    // "Ma" -> "TWE="
    uint8_t input2[] = { 'M', 'a' };
    char output2[8];
    base64_encode(input2, 2, output2);

    if (output2[0] != 'T' || output2[1] != 'W' ||
        output2[2] != 'E' || output2[3] != '=') return 0;

    // "M" -> "TQ=="
    uint8_t input3[] = { 'M' };
    char output3[8];
    base64_encode(input3, 1, output3);

    if (output3[0] != 'T' || output3[1] != 'Q' ||
        output3[2] != '=' || output3[3] != '=') return 0;

    return 1;
}

// ==========================================
// 主函数
// ==========================================
int main() {
    int passed = 1;

    if (!test_rle())     passed = 0;
    if (!test_delta())   passed = 0;
    if (!test_zigzag())  passed = 0;
    if (!test_base64())  passed = 0;

    if (passed) {
        __asm__ volatile ("li gp, 1");
    } else {
        __asm__ volatile ("li gp, 2");
    }

    __asm__ volatile (
        "li a7, 93\n"
        "li a0, 0\n"
        "ecall"
    );

    while(1);
    return 0;
}

#pragma GCC pop_options
