#include <stdarg.h>
#include "coremark.h"

#define COREMARK_PUTC_ADDR ((volatile ee_u32 *)0x80200040u)

static void putch(char c)
{
    *COREMARK_PUTC_ADDR = (ee_u32)(ee_u8)c;
}

static int puts_raw(const char *s)
{
    int n = 0;
    while (*s) {
        putch(*s++);
        n++;
    }
    return n;
}

static int print_unsigned(unsigned long value, unsigned base, int width, int zero_pad)
{
    char tmp[32];
    int pos = 0;
    int n = 0;

    if (value == 0) {
        tmp[pos++] = '0';
    } else {
        while (value != 0) {
            unsigned digit = (unsigned)(value % base);
            tmp[pos++] = (digit < 10) ? (char)('0' + digit)
                                      : (char)('a' + digit - 10);
            value /= base;
        }
    }

    while (pos < width) {
        putch(zero_pad ? '0' : ' ');
        n++;
        width--;
    }

    while (pos > 0) {
        putch(tmp[--pos]);
        n++;
    }
    return n;
}

static int print_signed(long value)
{
    if (value < 0) {
        putch('-');
        return 1 + print_unsigned((unsigned long)(-value), 10, 0, 0);
    }
    return print_unsigned((unsigned long)value, 10, 0, 0);
}

int ee_printf(const char *fmt, ...)
{
    va_list ap;
    int n = 0;

    va_start(ap, fmt);
    while (*fmt) {
        int long_arg = 0;
        int width = 0;
        int zero_pad = 0;

        if (*fmt != '%') {
            putch(*fmt++);
            n++;
            continue;
        }

        fmt++;
        if (*fmt == '0') {
            zero_pad = 1;
            fmt++;
        }
        while (*fmt >= '0' && *fmt <= '9') {
            width = width * 10 + (*fmt - '0');
            fmt++;
        }
        if (*fmt == 'l') {
            long_arg = 1;
            fmt++;
        }

        switch (*fmt) {
        case 'd':
        case 'i':
            n += long_arg ? print_signed(va_arg(ap, long))
                          : print_signed(va_arg(ap, int));
            break;
        case 'u':
            n += long_arg ? print_unsigned(va_arg(ap, unsigned long), 10, width, zero_pad)
                          : print_unsigned(va_arg(ap, unsigned int), 10, width, zero_pad);
            break;
        case 'x':
        case 'X':
            n += long_arg ? print_unsigned(va_arg(ap, unsigned long), 16, width, zero_pad)
                          : print_unsigned(va_arg(ap, unsigned int), 16, width, zero_pad);
            break;
        case 's': {
            const char *s = va_arg(ap, const char *);
            n += puts_raw(s ? s : "(null)");
            break;
        }
        case 'c':
            putch((char)va_arg(ap, int));
            n++;
            break;
        case '%':
            putch('%');
            n++;
            break;
        default:
            putch('%');
            if (*fmt) {
                putch(*fmt);
                n += 2;
            } else {
                n++;
            }
            break;
        }

        if (*fmt) {
            fmt++;
        }
    }
    va_end(ap);

    return n;
}
