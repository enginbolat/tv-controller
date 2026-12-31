#ifndef TVCONTROLLER_BSSL_MEM_H
#define TVCONTROLLER_BSSL_MEM_H

#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

static inline void *OPENSSL_malloc(size_t size) { return malloc(size); }
static inline void *OPENSSL_zalloc(size_t size) { return calloc(1, size); }
static inline void OPENSSL_free(void *ptr) { free(ptr); }

static inline void OPENSSL_cleanse(void *ptr, size_t len) {
    if (ptr && len > 0) {
        memset_s(ptr, len, 0, len);
    }
}

static inline int CRYPTO_memcmp(const void *in_a, const void *in_b, size_t len) {
    const volatile uint8_t *a = (const volatile uint8_t *)in_a;
    const volatile uint8_t *b = (const volatile uint8_t *)in_b;
    uint8_t diff = 0;
    for (size_t i = 0; i < len; i++) {
        diff |= a[i] ^ b[i];
    }
    return diff;
}

#endif
