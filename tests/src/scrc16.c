typedef unsigned char  uint8_t;
typedef unsigned short uint16_t;
typedef unsigned int   uint32_t;

static uint16_t crc8_ref(uint8_t data, uint16_t crc)
{
    uint32_t bit;
    for (bit = 0; bit < 8; ++bit) {
        uint32_t mix = ((data >> bit) & 1u) ^ (crc & 1u);
        crc >>= 1;
        if (mix) crc ^= 0xa001u;
    }
    return crc;
}

static uint16_t scrc16_ref(uint16_t data, uint16_t crc)
{
    crc = crc8_ref((uint8_t)data, crc);
    return crc8_ref((uint8_t)(data >> 8), crc);
}

static uint32_t scrc16(uint32_t data, uint32_t crc)
{
    uint32_t result;
    __asm__ volatile (
        ".insn r 0x0b, 0, 0, %0, %1, %2"
        : "=r" (result)
        : "r" (data), "r" (crc)
    );
    return result;
}

static volatile uint32_t load_data_source = 0x0000a55au;
static volatile uint32_t load_crc_source  = 0x00001357u;

int main(void)
{
    static const uint16_t data[] = {
        0x0000u, 0x0001u, 0x1234u, 0x8000u,
        0xffffu, 0xbeefu, 0xa55au, 0x5aa5u
    };
    static const uint16_t seeds[] = {
        0x0000u, 0xffffu, 0x18f2u, 0x1357u,
        0x2468u, 0xc64eu, 0x8001u, 0x7ffeu
    };
    uint32_t i;
    int passed = 1;

    for (i = 0; i < sizeof(data) / sizeof(data[0]); ++i) {
        uint32_t got = scrc16(data[i], seeds[i]);
        uint32_t expected = scrc16_ref(data[i], seeds[i]);
        if (got != expected) passed = 0;
    }

    /* Two adjacent dependent SCRC16 instructions exercise EX2 -> EX1 bypass. */
    {
        uint32_t got;
        uint32_t first = 0x1234u;
        uint32_t second = 0xbeefu;
        uint32_t seed = 0x18f2u;
        uint32_t expected = scrc16_ref(
            (uint16_t)second,
            scrc16_ref((uint16_t)first, (uint16_t)seed)
        );

        __asm__ volatile (
            ".insn r 0x0b, 0, 0, %0, %1, %2\n\t"
            ".insn r 0x0b, 0, 0, %0, %3, %0"
            : "=&r" (got)
            : "r" (first), "r" (seed), "r" (second)
        );
        if (got != expected) passed = 0;
    }

    /* Exercise an immediately dependent Load -> SCRC16(rs1) pair. */
    {
        uint32_t got;
        uint32_t seed = 0x18f2u;
        uint32_t expected = scrc16_ref((uint16_t)load_data_source,
                                       (uint16_t)seed);

        __asm__ volatile (
            "lw %0, 0(%2)\n\t"
            ".insn r 0x0b, 0, 0, %0, %0, %1"
            : "=&r" (got)
            : "r" (seed), "r" (&load_data_source)
            : "memory"
        );
        if (got != expected) passed = 0;
    }

    /*
     * Put one independent instruction between Load and SCRC16(rs2).  When
     * SCRC16 reaches EX1, the producer is in EX/MEM; this is the exact timing
     * case that must wait for the registered MEM/WB value.
     */
    {
        uint32_t got;
        uint32_t loaded_crc;
        uint32_t newval = 0xbeefu;
        uint32_t expected = scrc16_ref((uint16_t)newval,
                                       (uint16_t)load_crc_source);

        __asm__ volatile (
            "lw %1, 0(%3)\n\t"
            "addi x0, x0, 0\n\t"
            ".insn r 0x0b, 0, 0, %0, %2, %1"
            : "=&r" (got), "=&r" (loaded_crc)
            : "r" (newval), "r" (&load_crc_source)
            : "memory"
        );
        if (got != expected) passed = 0;
    }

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

    for (;;) { }
}
