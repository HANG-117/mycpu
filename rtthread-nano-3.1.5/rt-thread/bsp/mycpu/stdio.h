#ifndef MYCPU_STUB_STDIO_H__
#define MYCPU_STUB_STDIO_H__

#include <stdarg.h>
#include <stddef.h>

int getchar(void);
int printf(const char *fmt, ...);
int snprintf(char *str, size_t size, const char *fmt, ...);
int vsnprintf(char *str, size_t size, const char *fmt, va_list args);

#endif
