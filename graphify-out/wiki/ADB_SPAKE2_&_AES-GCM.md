# ADB SPAKE2 & AES-GCM

> 24 nodes · cohesion 0.12

## Key Concepts

- **AdbPairingAuth** (15 connections) — `TvController/Core/Services/ADB/AdbPairingAuth.swift`
- **AuthError** (9 connections) — `TvController/Core/Services/ADB/AdbPairingAuth.swift`
- **.makeNonce()** (5 connections) — `TvController/Core/Services/ADB/AdbPairingAuth.swift`
- **Data** (5 connections)
- **Role** (4 connections) — `TvController/Core/Services/ADB/AdbPairingAuth.swift`
- **AdbPairingAuthTests** (4 connections) — `TvControllerTests/AdbPairingAuthTests.swift`
- **.decrypt()** (3 connections) — `TvController/Core/Services/ADB/AdbPairingAuth.swift`
- **.encrypt()** (3 connections) — `TvController/Core/Services/ADB/AdbPairingAuth.swift`
- **.init()** (3 connections) — `TvController/Core/Services/ADB/AdbPairingAuth.swift`
- **.initCipher()** (2 connections) — `TvController/Core/Services/ADB/AdbPairingAuth.swift`
- **UInt64** (2 connections)
- **.testClientAndServerAgreeAndExchangeEncryptedMessages()** (2 connections) — `TvControllerTests/AdbPairingAuthTests.swift`
- **.testWrongPasswordFailsDecryption()** (2 connections) — `TvControllerTests/AdbPairingAuthTests.swift`
- **OpaquePointer** (1 connections)
- **SymmetricKey** (1 connections)
- **cipherNotInitialized** (1 connections) — `TvController/Core/Services/ADB/AdbPairingAuth.swift`
- **contextCreationFailed** (1 connections) — `TvController/Core/Services/ADB/AdbPairingAuth.swift`
- **decryptionFailed** (1 connections) — `TvController/Core/Services/ADB/AdbPairingAuth.swift`
- **encryptionFailed** (1 connections) — `TvController/Core/Services/ADB/AdbPairingAuth.swift`
- **invalidPeerMessage** (1 connections) — `TvController/Core/Services/ADB/AdbPairingAuth.swift`
- **messageGenerationFailed** (1 connections) — `TvController/Core/Services/ADB/AdbPairingAuth.swift`
- **.deinit()** (1 connections) — `TvController/Core/Services/ADB/AdbPairingAuth.swift`
- **client** (1 connections) — `TvController/Core/Services/ADB/AdbPairingAuth.swift`
- **server** (1 connections) — `TvController/Core/Services/ADB/AdbPairingAuth.swift`

## Relationships

- [SelfSignedCertificateTests](SelfSignedCertificateTests.md) (2 shared connections)
- [TLS Framed Socket (Foundation)](TLS_Framed_Socket_Foundation.md) (1 shared connections)
- [Wireless ADB Pairing](Wireless_ADB_Pairing.md) (1 shared connections)
- [ADB Handshake & Auth (Equatable)](ADB_Handshake_&_Auth_Equatable.md) (1 shared connections)
- [TVCertificateStore](TVCertificateStore.md) (1 shared connections)

## Source Files

- `TvController/Core/Services/ADB/AdbPairingAuth.swift`
- `TvControllerTests/AdbPairingAuthTests.swift`

## Audit Trail

- EXTRACTED: 35 (92%)
- INFERRED: 3 (8%)
- AMBIGUOUS: 0 (0%)

---

*Part of the graphify knowledge wiki. See [index](index.md) to navigate.*