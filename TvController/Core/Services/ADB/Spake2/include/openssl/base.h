#ifndef TVCONTROLLER_BSSL_BASE_H
#define TVCONTROLLER_BSSL_BASE_H

#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>

#define OPENSSL_EXPORT
#define OPENSSL_NO_ASM 1

#if defined(__LP64__) || defined(_WIN64)
#define OPENSSL_64_BIT 1
#else
#define OPENSSL_32_BIT 1
#endif

#if defined(__GNUC__) || defined(__clang__)
#define OPENSSL_INLINE static inline
#else
#define OPENSSL_INLINE static __inline
#endif

typedef struct spake2_ctx_st SPAKE2_CTX;

#endif
