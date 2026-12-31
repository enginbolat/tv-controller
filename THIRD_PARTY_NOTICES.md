# Third-Party Notices

TvController incorporates or references the following open-source components:

---

## 1. BoringSSL (`spake25519`, `curve25519`)

- **Files:** `TvController/Core/Services/ADB/Spake2/crypto/curve25519/*`, `TvController/Core/Services/ADB/Spake2/include/openssl/curve25519.h`
- **Source:** https://boringssl.googlesource.com/boringssl/
- **License:** Apache License 2.0 / ISC License (Copyright The BoringSSL Authors)

Used unmodified for Android 11+ Wireless Debugging SPAKE25519 pairing authentication.

---

## 2. fiat-crypto (`curve25519_64.h`, `curve25519_32.h`)

- **Files:** `TvController/Core/Services/ADB/Spake2/third_party/fiat/*`
- **Source:** https://github.com/mit-plv/fiat-crypto (via BoringSSL)
- **License:** MIT License / Apache License 2.0 / BSD-1-Clause

Verified Curve25519 field arithmetic headers included by BoringSSL's `curve25519.c`.

---

## 3. SwiftProtobuf

- **Package:** https://github.com/apple/swift-protobuf
- **License:** Apache License 2.0 (Copyright Apple Inc. and the SwiftProtobuf project authors)

Used to encode and decode Android TV Remote Protocol v2 (`polo.proto`, `remotemessage.proto`) messages.

---

## 4. androidtvremote2 (Protocol Reference)

- **Directory:** `reference/androidtvremote2/` (reference only; not compiled into the app)
- **Source:** https://github.com/tronikos/androidtvremote2
- **License:** Apache License 2.0

Used as a protocol reference for the Android TV Remote v2 pairing and remote session handshake.

---

## 5. Android Open Source Project — ADB (Protocol Reference)

- **Source:** https://android.googlesource.com/platform/packages/modules/adb/
- **License:** Apache License 2.0

Used as a protocol reference for ADB packet framing, sync file transfer, and Android 11+ wireless debugging pairing (`pairing_connection.cpp`, `pairing_auth.cpp`, `aes_128_gcm.cpp`).
