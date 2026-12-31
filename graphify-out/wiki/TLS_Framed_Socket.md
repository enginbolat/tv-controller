# TLS Framed Socket

> 66 nodes · cohesion 0.06

## Key Concepts

- **TLSConnection** (36 connections) — `TvController/Core/Services/AndroidTVRemote/TLSConnection.swift`
- **MessageFramingDecoder** (13 connections) — `TvController/Core/Services/AndroidTVRemote/MessageFraming.swift`
- **.append()** (11 connections) — `TvController/Core/Services/AndroidTVRemote/MessageFraming.swift`
- **MessageFramingTests** (10 connections) — `TvControllerTests/MessageFramingTests.swift`
- **MessageFraming** (7 connections) — `TvController/Core/Services/AndroidTVRemote/MessageFraming.swift`
- **.encode()** (7 connections) — `TvController/Core/Services/AndroidTVRemote/MessageFraming.swift`
- **FramingError** (7 connections) — `TvController/Core/Services/AndroidTVRemote/MessageFraming.swift`
- **.accept()** (7 connections) — `TvController/Core/Services/AndroidTVRemote/TLSConnection+Security.swift`
- **ConnectionError** (7 connections) — `TvController/Core/Services/AndroidTVRemote/TLSConnection.swift`
- **.varint()** (6 connections) — `TvController/Core/Services/AndroidTVRemote/MessageFraming.swift`
- **Data** (6 connections)
- **.connect()** (6 connections) — `TvController/Core/Services/AndroidTVRemote/TLSConnection.swift`
- **.ingest()** (6 connections) — `TvController/Core/Services/AndroidTVRemote/TLSConnection.swift`
- **.receiveLoop()** (6 connections) — `TvController/Core/Services/AndroidTVRemote/TLSConnection.swift`
- **.readVarint()** (5 connections) — `TvController/Core/Services/AndroidTVRemote/MessageFraming.swift`
- **.fingerprint()** (5 connections) — `TvController/Core/Services/AndroidTVRemote/TLSConnection+Security.swift`
- **.makeTLSOptions()** (5 connections) — `TvController/Core/Services/AndroidTVRemote/TLSConnection+Security.swift`
- **.fail()** (5 connections) — `TvController/Core/Services/AndroidTVRemote/TLSConnection.swift`
- **.log()** (5 connections) — `TvController/Core/Services/AndroidTVRemote/TLSConnection.swift`
- **.receive()** (5 connections) — `TvController/Core/Services/AndroidTVRemote/TLSConnection.swift`
- **.payload()** (5 connections) — `TvControllerTests/MessageFramingTests.swift`
- **.testMessageSplitAcrossThreeChunks()** (5 connections) — `TvControllerTests/MessageFramingTests.swift`
- **.testRoundTripForInterestingLengths()** (5 connections) — `TvControllerTests/MessageFramingTests.swift`
- **Data** (4 connections)
- **UInt64** (4 connections)
- *... and 41 more nodes in this community*

## Relationships

- [Polo Pairing Client](Polo_Pairing_Client.md) (6 shared connections)
- [Android TV Controller](Android_TV_Controller.md) (4 shared connections)
- [TLS Framed Socket (Foundation)](TLS_Framed_Socket_Foundation.md) (3 shared connections)
- [Keychain Client Identity](Keychain_Client_Identity.md) (2 shared connections)
- [SelfSignedCertificateTests](SelfSignedCertificateTests.md) (2 shared connections)
- [AndroidPublicKey](AndroidPublicKey.md) (1 shared connections)
- [ADB Handshake & Auth (Equatable)](ADB_Handshake_&_Auth_Equatable.md) (1 shared connections)
- [TVCertificateStore](TVCertificateStore.md) (1 shared connections)
- [RemoteFeature](RemoteFeature.md) (1 shared connections)

## Source Files

- `TvController/Core/Services/AndroidTVRemote/MessageFraming.swift`
- `TvController/Core/Services/AndroidTVRemote/TLSConnection+Security.swift`
- `TvController/Core/Services/AndroidTVRemote/TLSConnection.swift`
- `TvControllerTests/MessageFramingTests.swift`

## Audit Trail

- EXTRACTED: 123 (85%)
- INFERRED: 22 (15%)
- AMBIGUOUS: 0 (0%)

---

*Part of the graphify knowledge wiki. See [index](index.md) to navigate.*