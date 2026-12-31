#ifndef TVCONTROLLER_BSSL_RAND_H
#define TVCONTROLLER_BSSL_RAND_H

#include <Security/SecRandom.h>
#include <stddef.h>
#include <stdint.h>

static inline int RAND_bytes(uint8_t *buf, size_t len) {
    return SecRandomCopyBytes(kSecRandomDefault, len, buf) == errSecSuccess ? 1 : 0;
}

#endif
