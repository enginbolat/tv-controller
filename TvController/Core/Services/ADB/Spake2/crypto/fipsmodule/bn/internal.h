#ifndef TVCONTROLLER_BSSL_BN_INTERNAL_H
#define TVCONTROLLER_BSSL_BN_INTERNAL_H

#include <openssl/base.h>
#include <stddef.h>
#include <stdint.h>

#if defined(OPENSSL_64_BIT)
typedef uint64_t BN_ULONG;
typedef uint64_t crypto_word_t;
#define TOBN(hi, lo) ((BN_ULONG)(hi) << 32 | (BN_ULONG)(lo))
#else
typedef uint32_t BN_ULONG;
typedef uint32_t crypto_word_t;
#define TOBN(hi, lo) (lo), (hi)
#endif

static inline void bn_select_words(BN_ULONG *r, BN_ULONG mask, const BN_ULONG *a,
                                   const BN_ULONG *b, size_t num) {
    for (size_t i = 0; i < num; i++) {
        r[i] = (mask & a[i]) | (~mask & b[i]);
    }
}

static inline BN_ULONG bn_add_words(BN_ULONG *rp, const BN_ULONG *ap, const BN_ULONG *bp,
                                    size_t num) {
    BN_ULONG carry = 0;
    for (size_t i = 0; i < num; i++) {
        BN_ULONG a = ap[i];
        BN_ULONG b = bp[i];
        BN_ULONG sum = a + b;
        BN_ULONG c1 = sum < a ? 1 : 0;
        BN_ULONG sum2 = sum + carry;
        BN_ULONG c2 = sum2 < sum ? 1 : 0;
        rp[i] = sum2;
        carry = c1 | c2;
    }
    return carry;
}

#endif
