# PairingSecretTests

> 11 nodes · cohesion 0.25

## Key Concepts

- **PairingSecretTests** (11 connections) — `TvControllerTests/PairingSecretTests.swift`
- **.compute()** (10 connections) — `TvController/Core/Services/AndroidTVRemote/PairingSecret.swift`
- **.testAcceptsLowercaseCode()** (2 connections) — `TvControllerTests/PairingSecretTests.swift`
- **.testDigestMatchesReferenceImplementation()** (2 connections) — `TvControllerTests/PairingSecretTests.swift`
- **.testRejectsCodeWithWrongChecksumByte()** (2 connections) — `TvControllerTests/PairingSecretTests.swift`
- **.testRejectsNonHex()** (2 connections) — `TvControllerTests/PairingSecretTests.swift`
- **.testRejectsWrongLength()** (2 connections) — `TvControllerTests/PairingSecretTests.swift`
- **Data** (1 connections)
- **.client** (1 connections) — `TvControllerTests/PairingSecretTests.swift`
- **.server** (1 connections) — `TvControllerTests/PairingSecretTests.swift`
- **.testHexRoundTrip()** (1 connections) — `TvControllerTests/PairingSecretTests.swift`

## Relationships

- [Keychain Client Identity (RSAPublicNumbers)](Keychain_Client_Identity_RSAPublicNumbers.md) (2 shared connections)
- [PairingSecret](PairingSecret.md) (2 shared connections)
- [SelfSignedCertificateTests](SelfSignedCertificateTests.md) (2 shared connections)
- [Polo Pairing Client](Polo_Pairing_Client.md) (1 shared connections)

## Source Files

- `TvController/Core/Services/AndroidTVRemote/PairingSecret.swift`
- `TvControllerTests/PairingSecretTests.swift`

## Audit Trail

- EXTRACTED: 21 (100%)
- INFERRED: 0 (0%)
- AMBIGUOUS: 0 (0%)

---

*Part of the graphify knowledge wiki. See [index](index.md) to navigate.*