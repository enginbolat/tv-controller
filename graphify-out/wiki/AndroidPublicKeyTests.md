# AndroidPublicKeyTests

> 24 nodes · cohesion 0.13

## Key Concepts

- **AndroidPublicKeyTests** (13 connections) — `TvControllerTests/AndroidPublicKeyTests.swift`
- **.encode()** (7 connections) — `TvController/Core/Services/ADB/AndroidPublicKey.swift`
- **.authPayload()** (6 connections) — `TvController/Core/Services/ADB/AndroidPublicKey.swift`
- **.montgomeryRR()** (6 connections) — `TvController/Core/Services/ADB/AndroidPublicKey.swift`
- **.n0inv()** (6 connections) — `TvController/Core/Services/ADB/AndroidPublicKey.swift`
- **AndroidPublicKey** (5 connections) — `TvController/Core/Services/ADB/AndroidPublicKey.swift`
- **AndroidPublicKey.swift** (4 connections) — `TvController/Core/Services/ADB/AndroidPublicKey.swift`
- **Data** (4 connections)
- **.appendLittleEndian()** (3 connections) — `TvController/Core/Services/ADB/AndroidPublicKey.swift`
- **.value** (3 connections) — `TvController/Core/Services/AndroidTVRemote/Generated/remotemessage.pb.swift`
- **Data** (2 connections) — `TvController/Core/Services/ADB/AndroidPublicKey.swift`
- **UInt32** (2 connections)
- **.testAuthPayloadIsBase64PlusLabelPlusNUL()** (2 connections) — `TvControllerTests/AndroidPublicKeyTests.swift`
- **.testEncodedBlobLayout()** (2 connections) — `TvControllerTests/AndroidPublicKeyTests.swift`
- **.testMontgomeryRR()** (2 connections) — `TvControllerTests/AndroidPublicKeyTests.swift`
- **.testMontgomeryRRIsAlwaysBelowTheModulus()** (2 connections) — `TvControllerTests/AndroidPublicKeyTests.swift`
- **.testN0inv()** (2 connections) — `TvControllerTests/AndroidPublicKeyTests.swift`
- **.testN0invIsTheNegatedInverse()** (2 connections) — `TvControllerTests/AndroidPublicKeyTests.swift`
- **.testRejectsKeySizeOtherThan2048()** (2 connections) — `TvControllerTests/AndroidPublicKeyTests.swift`
- **String** (1 connections)
- **.modulus** (1 connections) — `TvControllerTests/AndroidPublicKeyTests.swift`
- **.testModulusFixtureIs2048Bits()** (1 connections) — `TvControllerTests/AndroidPublicKeyTests.swift`
- **Data** (1 connections)
- **UInt32** (1 connections)

## Relationships

- [Remote Protobuf: Remote Error](Remote_Protobuf-_Remote_Error.md) (2 shared connections)
- [SelfSignedCertificateTests](SelfSignedCertificateTests.md) (2 shared connections)
- [TLS Framed Socket (Foundation)](TLS_Framed_Socket_Foundation.md) (1 shared connections)
- [AndroidPublicKey](AndroidPublicKey.md) (1 shared connections)
- [ADB RSA Keychain Key](ADB_RSA_Keychain_Key.md) (1 shared connections)
- [AdbMessageTests](AdbMessageTests.md) (1 shared connections)

## Source Files

- `TvController/Core/Services/ADB/AndroidPublicKey.swift`
- `TvController/Core/Services/AndroidTVRemote/Generated/remotemessage.pb.swift`
- `TvControllerTests/AndroidPublicKeyTests.swift`

## Audit Trail

- EXTRACTED: 42 (95%)
- INFERRED: 2 (5%)
- AMBIGUOUS: 0 (0%)

---

*Part of the graphify knowledge wiki. See [index](index.md) to navigate.*