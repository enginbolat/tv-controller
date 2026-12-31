# Polo Pairing Client

> 14 nodes · cohesion 0.24

## Key Concepts

- **PairingClient** (17 connections) — `TvController/Core/Services/AndroidTVRemote/PairingClient.swift`
- **.finishPairing()** (10 connections) — `TvController/Core/Services/AndroidTVRemote/PairingClient.swift`
- **.pump()** (8 connections) — `TvController/Core/Services/AndroidTVRemote/PairingClient.swift`
- **.send()** (8 connections) — `TvController/Core/Services/AndroidTVRemote/TLSConnection.swift`
- **.init()** (5 connections) — `TvController/Core/Services/AndroidTVRemote/PairingClient.swift`
- **.startPairing()** (5 connections) — `TvController/Core/Services/AndroidTVRemote/PairingClient.swift`
- **Outer** (3 connections)
- **.publicKeyNumbers()** (3 connections) — `TvController/Core/Services/AndroidTVRemote/ClientIdentity.swift`
- **.serverPublicNumbers()** (3 connections) — `TvController/Core/Services/AndroidTVRemote/PairingClient.swift`
- **String** (3 connections)
- **.message()** (2 connections) — `TvController/Core/Services/AndroidTVRemote/PairingClient.swift`
- **.reply()** (2 connections) — `TvController/Core/Services/AndroidTVRemote/PairingClient.swift`
- **Bool** (1 connections)
- **NWEndpoint** (1 connections)

## Relationships

- [TV Pairing ViewModel](TV_Pairing_ViewModel.md) (7 shared connections)
- [TLS Framed Socket](TLS_Framed_Socket.md) (6 shared connections)
- [Keychain Client Identity](Keychain_Client_Identity.md) (3 shared connections)
- [TVCertificateStore](TVCertificateStore.md) (3 shared connections)
- [Keychain Client Identity (RSAPublicNumbers)](Keychain_Client_Identity_RSAPublicNumbers.md) (2 shared connections)
- [Android TV Controller](Android_TV_Controller.md) (2 shared connections)
- [TLS Framed Socket (Foundation)](TLS_Framed_Socket_Foundation.md) (1 shared connections)
- [PairingSecretTests](PairingSecretTests.md) (1 shared connections)
- [RemoteFeature](RemoteFeature.md) (1 shared connections)
- [Remote Protobuf: SwiftProtobuf](Remote_Protobuf-_SwiftProtobuf.md) (1 shared connections)

## Source Files

- `TvController/Core/Services/AndroidTVRemote/ClientIdentity.swift`
- `TvController/Core/Services/AndroidTVRemote/PairingClient.swift`
- `TvController/Core/Services/AndroidTVRemote/TLSConnection.swift`

## Audit Trail

- EXTRACTED: 37 (76%)
- INFERRED: 12 (24%)
- AMBIGUOUS: 0 (0%)

---

*Part of the graphify knowledge wiki. See [index](index.md) to navigate.*