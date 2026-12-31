# sha.h

> 15 nodes · cohesion 0.20

## Key Concepts

- **ED25519_verify()** (13 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/curve25519.c`
- **ED25519_sign()** (9 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/curve25519.c`
- **sha.h** (9 connections) — `TvController/Core/Services/ADB/Spake2/include/openssl/sha.h`
- **SHA512_Final()** (5 connections) — `TvController/Core/Services/ADB/Spake2/include/openssl/sha.h`
- **SHA512_Init()** (5 connections) — `TvController/Core/Services/ADB/Spake2/include/openssl/sha.h`
- **SHA512_Update()** (5 connections) — `TvController/Core/Services/ADB/Spake2/include/openssl/sha.h`
- **X25519()** (4 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/curve25519.c`
- **update_with_length_prefix()** (4 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/spake25519.c`
- **CRYPTO_memcmp()** (4 connections) — `TvController/Core/Services/ADB/Spake2/include/openssl/mem.h`
- **SHA512()** (4 connections) — `TvController/Core/Services/ADB/Spake2/include/openssl/sha.h`
- **x25519_scalar_mult()** (3 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/curve25519.c`
- **SHA512_CTX** (3 connections)
- **constant_time_declassify_int()** (2 connections) — `TvController/Core/Services/ADB/Spake2/crypto/internal.h`
- **commondigest** (1 connections)
- **SHA512_CTX** (1 connections)

## Relationships

- [Curve25519 Field Arithmetic: curve25519.c](Curve25519_Field_Arithmetic-_curve25519.c.md) (9 shared connections)
- [Curve25519 Field Arithmetic: fe](Curve25519_Field_Arithmetic-_fe.md) (8 shared connections)
- [SPAKE25519 PAKE Engine](SPAKE25519_PAKE_Engine.md) (6 shared connections)
- [Curve25519 Field Arithmetic: x25519_ge_sca](Curve25519_Field_Arithmetic-_x25519_ge_sca.md) (5 shared connections)
- [internal.h](internal.h.md) (2 shared connections)

## Source Files

- `TvController/Core/Services/ADB/Spake2/crypto/curve25519/curve25519.c`
- `TvController/Core/Services/ADB/Spake2/crypto/curve25519/spake25519.c`
- `TvController/Core/Services/ADB/Spake2/crypto/internal.h`
- `TvController/Core/Services/ADB/Spake2/include/openssl/mem.h`
- `TvController/Core/Services/ADB/Spake2/include/openssl/sha.h`

## Audit Trail

- EXTRACTED: 33 (65%)
- INFERRED: 18 (35%)
- AMBIGUOUS: 0 (0%)

---

*Part of the graphify knowledge wiki. See [index](index.md) to navigate.*