# Curve25519 Field Arithmetic: x25519_ge_sca

> 29 nodes · cohesion 0.25

## Key Concepts

- **x25519_ge_scalarmult_small_precomp()** (18 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/curve25519.c`
- **ge_p3** (16 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/internal.h`
- **ge_double_scalarmult_vartime()** (15 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/curve25519.c`
- **x25519_ge_scalarmult()** (15 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/curve25519.c`
- **fe_add()** (14 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/curve25519.c`
- **x25519_ge_add()** (14 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/curve25519.c`
- **x25519_ge_scalarmult_base()** (14 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/curve25519.c`
- **fe_sub()** (13 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/curve25519.c`
- **ge_p2_dbl()** (13 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/curve25519.c`
- **x25519_ge_p3_to_cached()** (13 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/curve25519.c`
- **curve25519/internal.h** (13 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/internal.h`
- **SPAKE2_process_msg()** (13 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/spake25519.c`
- **ge_madd()** (12 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/curve25519.c`
- **x25519_ge_sub()** (12 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/curve25519.c`
- **fe_mul_tll()** (11 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/curve25519.c`
- **ge_msub()** (10 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/curve25519.c`
- **x25519_ge_p1p1_to_p3()** (10 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/curve25519.c`
- **ge_p1p1** (10 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/internal.h`
- **X25519_public_from_private()** (9 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/curve25519.c`
- **x25519_ge_p1p1_to_p2()** (8 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/curve25519.c`
- **ge_p2** (8 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/internal.h`
- **ge_p3_dbl()** (7 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/curve25519.c`
- **ge_cached** (7 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/internal.h`
- **ge_p1p1_to_cached()** (6 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/curve25519.c`
- **ge_p3_0()** (6 connections) — `TvController/Core/Services/ADB/Spake2/crypto/curve25519/curve25519.c`
- *... and 4 more nodes in this community*

## Relationships

- [Curve25519 Field Arithmetic: fe](Curve25519_Field_Arithmetic-_fe.md) (46 shared connections)
- [Curve25519 Field Arithmetic: curve25519.c](Curve25519_Field_Arithmetic-_curve25519.c.md) (35 shared connections)
- [SPAKE25519 PAKE Engine](SPAKE25519_PAKE_Engine.md) (9 shared connections)
- [internal.h](internal.h.md) (7 shared connections)
- [sha.h](sha.h.md) (5 shared connections)
- [internal.h (spake2_state_t)](internal.h_spake2_state_t.md) (1 shared connections)
- [internal.h (spake2_ctx_st)](internal.h_spake2_ctx_st.md) (1 shared connections)

## Source Files

- `TvController/Core/Services/ADB/Spake2/crypto/curve25519/curve25519.c`
- `TvController/Core/Services/ADB/Spake2/crypto/curve25519/internal.h`
- `TvController/Core/Services/ADB/Spake2/crypto/curve25519/spake25519.c`

## Audit Trail

- EXTRACTED: 188 (91%)
- INFERRED: 18 (9%)
- AMBIGUOUS: 0 (0%)

---

*Part of the graphify knowledge wiki. See [index](index.md) to navigate.*