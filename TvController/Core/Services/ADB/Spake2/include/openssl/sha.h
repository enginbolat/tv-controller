#ifndef TVCONTROLLER_BSSL_SHA_H
#define TVCONTROLLER_BSSL_SHA_H

#include <CommonCrypto/CommonDigest.h>
#include <stddef.h>
#include <stdint.h>

#define SHA512_DIGEST_LENGTH CC_SHA512_DIGEST_LENGTH
typedef CC_SHA512_CTX SHA512_CTX;

static inline int SHA512_Init(SHA512_CTX *ctx) {
    return CC_SHA512_Init(ctx);
}

static inline int SHA512_Update(SHA512_CTX *ctx, const void *data, size_t len) {
    return CC_SHA512_Update(ctx, data, (CC_LONG)len);
}

static inline int SHA512_Final(uint8_t *out, SHA512_CTX *ctx) {
    return CC_SHA512_Final(out, ctx);
}

static inline uint8_t *SHA512(const uint8_t *data, size_t len, uint8_t *out) {
    return CC_SHA512(data, (CC_LONG)len, out);
}

#endif
