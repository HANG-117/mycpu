#include <stddef.h>

void *memcpy(void *dst, const void *src, size_t n)
{
    unsigned char *d = (unsigned char *)dst;
    const unsigned char *s = (const unsigned char *)src;

    while (n--)
    {
        *d++ = *s++;
    }

    return dst;
}

void *memmove(void *dst, const void *src, size_t n)
{
    unsigned char *d = (unsigned char *)dst;
    const unsigned char *s = (const unsigned char *)src;

    if (d > s && d < s + n)
    {
        d += n;
        s += n;
        while (n--)
        {
            *--d = *--s;
        }
    }
    else
    {
        while (n--)
        {
            *d++ = *s++;
        }
    }

    return dst;
}

void *memset(void *dst, int c, size_t n)
{
    unsigned char *d = (unsigned char *)dst;

    while (n--)
    {
        *d++ = (unsigned char)c;
    }

    return dst;
}

int memcmp(const void *lhs, const void *rhs, size_t n)
{
    const unsigned char *l = (const unsigned char *)lhs;
    const unsigned char *r = (const unsigned char *)rhs;

    while (n--)
    {
        if (*l != *r)
        {
            return (int)*l - (int)*r;
        }
        l++;
        r++;
    }

    return 0;
}

size_t strlen(const char *s)
{
    const char *p = s;

    while (*p)
    {
        p++;
    }

    return (size_t)(p - s);
}

char *strcpy(char *dst, const char *src)
{
    char *ret = dst;

    while ((*dst++ = *src++) != '\0')
    {
    }

    return ret;
}

char *strncpy(char *dst, const char *src, size_t n)
{
    char *ret = dst;

    while (n && *src)
    {
        *dst++ = *src++;
        n--;
    }
    while (n)
    {
        *dst++ = '\0';
        n--;
    }

    return ret;
}

char *strcat(char *dst, const char *src)
{
    strcpy(dst + strlen(dst), src);
    return dst;
}

int strcmp(const char *lhs, const char *rhs)
{
    while (*lhs && *lhs == *rhs)
    {
        lhs++;
        rhs++;
    }

    return (int)(unsigned char)*lhs - (int)(unsigned char)*rhs;
}

int strncmp(const char *lhs, const char *rhs, size_t n)
{
    if (n == 0)
    {
        return 0;
    }

    while (--n && *lhs && *lhs == *rhs)
    {
        lhs++;
        rhs++;
    }

    return (int)(unsigned char)*lhs - (int)(unsigned char)*rhs;
}

char *strstr(const char *haystack, const char *needle)
{
    const char *h;
    const char *n;

    if (!needle[0])
    {
        return (char *)haystack;
    }

    while (*haystack)
    {
        h = haystack;
        n = needle;
        while (*h && *n && *h == *n)
        {
            h++;
            n++;
        }
        if (!*n)
        {
            return (char *)haystack;
        }
        haystack++;
    }

    return (char *)0;
}
