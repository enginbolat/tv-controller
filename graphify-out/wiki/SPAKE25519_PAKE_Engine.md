# SPAKE25519 PAKE Engine

> 35 nodes · cohesion 0.11

## Key Concepts

- **spake25519.c** (19 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/spake25519.c`
- **SPAKE2_generate_msg()** (18 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/spake25519.c`
- **mem.h** (13 connections) — `TvController/Core/Services/ADB/Spake2/include/openssl/mem.h`
- **stdint** (9 connections)
- **stddef** (7 connections)
- **bytestring.h** (7 connections) — `TvController/Core/Services/ADB/Spake2/include/openssl/bytestring.h`
- **SPAKE2_CTX_new()** (6 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/spake25519.c`
- **bn/internal.h** (6 connections) — `TvController/Core/Services/ADB/Spake2/crypto/fipsmodule/bn/internal.h`
- **base.h** (6 connections) — `TvController/Core/Services/ADB/Spake2/include/openssl/base.h`
- **rand.h** (6 connections) — `TvController/Core/Services/ADB/Spake2/include/openssl/rand.h`
- **scalar_cmov()** (5 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/spake25519.c`
- **CBS_stow()** (5 connections) — `TvController/Core/Services/ADB/Spake2/include/openssl/bytestring.h`
- **curve25519.h** (5 connections) — `TvController/Core/Services/ADB/Spake2/include/openssl/curve25519.h`
- **SPAKE2_CTX** (4 connections)
- **scalar_add()** (4 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/spake25519.c`
- **scalar_double()** (4 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/spake25519.c`
- **SPAKE2_CTX_free()** (4 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/spake25519.c`
- **bn_add_words()** (4 connections) — `TvController/Core/Services/ADB/Spake2/crypto/fipsmodule/bn/internal.h`
- **scalar** (3 connections)
- **bn_select_words()** (3 connections) — `TvController/Core/Services/ADB/Spake2/crypto/fipsmodule/bn/internal.h`
- **CBS_init()** (3 connections) — `TvController/Core/Services/ADB/Spake2/include/openssl/bytestring.h`
- **spake2_role_t** (3 connections) — `TvController/Core/Services/ADB/Spake2/include/openssl/curve25519.h`
- **OPENSSL_free()** (3 connections) — `TvController/Core/Services/ADB/Spake2/include/openssl/mem.h`
- **BN_ULONG** (2 connections)
- **CBS** (2 connections)
- *... and 10 more nodes in this community*

## Relationships

- [Curve25519 Field Arithmetic: x25519_ge_sca](Curve25519_Field_Arithmetic-_x25519_ge_sca.md) (9 shared connections)
- [internal.h](internal.h.md) (7 shared connections)
- [sha.h](sha.h.md) (6 shared connections)
- [Curve25519 Field Arithmetic: curve25519.c](Curve25519_Field_Arithmetic-_curve25519.c.md) (6 shared connections)
- [Remote ViewModel](Remote_ViewModel.md) (3 shared connections)
- [Curve25519 Field Arithmetic: fe](Curve25519_Field_Arithmetic-_fe.md) (2 shared connections)
- [Fiat Curve25519 32-bit](Fiat_Curve25519_32-bit.md) (1 shared connections)
- [Fiat Curve25519 64-bit](Fiat_Curve25519_64-bit.md) (1 shared connections)

## Source Files

- `TvController/Core/Services/ADB/Spake2/crypto/curve25519/spake25519.c`
- `TvController/Core/Services/ADB/Spake2/crypto/fipsmodule/bn/internal.h`
- `TvController/Core/Services/ADB/Spake2/include/openssl/base.h`
- `TvController/Core/Services/ADB/Spake2/include/openssl/bytestring.h`
- `TvController/Core/Services/ADB/Spake2/include/openssl/curve25519.h`
- `TvController/Core/Services/ADB/Spake2/include/openssl/mem.h`
- `TvController/Core/Services/ADB/Spake2/include/openssl/rand.h`
- `TvController/TvController-Bridging-Header.h`

## Audit Trail

- EXTRACTED: 79 (79%)
- INFERRED: 21 (21%)
- AMBIGUOUS: 0 (0%)

---

*Part of the graphify knowledge wiki. See [index](index.md) to navigate.*