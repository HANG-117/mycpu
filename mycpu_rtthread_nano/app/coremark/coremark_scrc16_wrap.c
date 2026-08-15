#include "coremark.h"

/*
 * Keep the upstream CoreMark sources untouched.  GNU ld's --wrap option
 * redirects the three public 16/32-bit CRC entry points here when the
 * SCRC16 benchmark variant is selected.
 */
static inline ee_u16 hw_scrc16(ee_u16 newval, ee_u16 old_crc)
{
    ee_u32 result;
    ee_u32 data = (ee_u32)newval;
    ee_u32 crc = (ee_u32)old_crc;

    __asm__ volatile (
        ".insn r 0x0b, 0, 0, %0, %1, %2"
        : "=r" (result)
        : "r" (data), "r" (crc)
    );
    return (ee_u16)result;
}

ee_u16 __wrap_crcu16(ee_u16 newval, ee_u16 crc)
{
    return hw_scrc16(newval, crc);
}

ee_u16 __wrap_crc16(ee_s16 newval, ee_u16 crc)
{
    return hw_scrc16((ee_u16)newval, crc);
}

ee_u16 __wrap_crcu32(ee_u32 newval, ee_u16 crc)
{
    crc = hw_scrc16((ee_u16)newval, crc);
    return hw_scrc16((ee_u16)(newval >> 16), crc);
}
