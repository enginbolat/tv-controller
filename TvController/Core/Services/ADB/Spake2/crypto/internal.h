#ifndef TVCONTROLLER_BSSL_CRYPTO_INTERNAL_H
#define TVCONTROLLER_BSSL_CRYPTO_INTERNAL_H

#include <assert.h>
#include <stddef.h>
#include <stdint.h>
#include <string.h>

#include <openssl/base.h>
#include <openssl/mem.h>

#define OPENSSL_ARRAY_SIZE(array) (sizeof(array) / sizeof((array)[0]))
#define OPENSSL_STATIC_ASSERT(cond, msg) _Static_assert(cond, msg)

#if defined(__SIZEOF_INT128__)
typedef __uint128_t uint128_t;
typedef __int128_t int128_t;
#define BORINGSSL_HAS_UINT128 1
#endif

static inline void OPENSSL_memcpy(void *dst, const void *src, size_t n) {
    if (n > 0) { memcpy(dst, src, n); }
}

static inline void OPENSSL_memmove(void *dst, const void *src, size_t n) {
    if (n > 0) { memmove(dst, src, n); }
}

static inline void OPENSSL_memset(void *dst, int c, size_t n) {
    if (n > 0) { memset(dst, c, n); }
}

static inline void constant_time_conditional_memxor(void *dst, const void *src, size_t n,
                                                    uint8_t b) {
    uint8_t *out = (uint8_t *)dst;
    const uint8_t *in = (const uint8_t *)src;
    for (size_t i = 0; i < n; i++) {
        out[i] ^= b & in[i];
    }
}

static inline int constant_time_declassify_int(int v) {
    return v;
}

static inline uint64_t CRYPTO_load_u64_le(const void *in) {
    uint64_t v;
    memcpy(&v, in, sizeof(v));
    return v;
}

static inline void CRYPTO_store_u64_le(void *out, uint64_t v) {
    memcpy(out, &v, sizeof(v));
}

static inline uint32_t CRYPTO_load_u32_le(const void *in) {
    uint32_t v;
    memcpy(&v, in, sizeof(v));
    return v;
}

static inline void CRYPTO_store_u32_le(void *out, uint32_t v) {
    memcpy(out, &v, sizeof(v));
}

typedef uint8_t crypto_word_t_u8;

static inline uint8_t constant_time_msb_8(uint8_t a) {
    return (uint8_t)(0 - (a >> 7));
}

static inline uint8_t constant_time_is_zero_8(uint8_t a) {
    return constant_time_msb_8((uint8_t)(~a & (a - 1)));
}

static inline uint8_t constant_time_eq_8(uint8_t a, uint8_t b) {
    return constant_time_is_zero_8((uint8_t)(a ^ b));
}

static inline uint32_t constant_time_msb_w(uint32_t a) {
    return 0u - (a >> 31);
}

static inline uint32_t constant_time_is_zero_w(uint32_t a) {
    return constant_time_msb_w(~a & (a - 1));
}

static inline uint32_t constant_time_eq_w(uint32_t a, uint32_t b) {
    return constant_time_is_zero_w(a ^ b);
}

static inline uint8_t constant_time_select_8(uint8_t mask, uint8_t a, uint8_t b) {
    return (uint8_t)((mask & a) | (~mask & b));
}

static inline void value_barrier_u8_noop(void) {}
static inline uint8_t value_barrier_u8(uint8_t a) {
    __asm__("" : "+r"(a));
    return a;
}

static inline uint32_t value_barrier_u32(uint32_t a) {
    __asm__("" : "+r"(a));
    return a;
}

static inline uint64_t value_barrier_u64(uint64_t a) {
    __asm__("" : "+r"(a));
    return a;
}

#define CONSTTIME_SECRET(x, y) ((void)(x), (void)(y))
#define CONSTTIME_DECLASSIFY(x, y) ((void)(x), (void)(y))
#define declassify_assert(cond) assert(cond)

static inline int boringssl_fips_break_test(const char *test) {
    (void)test;
    return 0;
}

#endif
