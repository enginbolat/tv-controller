# AdbMessageTests

> 24 nodes · cohesion 0.15

## Key Concepts

- **AdbMessageDecoder** (15 connections) — `TvController/Core/Services/ADB/AdbMessageDecoder.swift`
- **.append()** (14 connections) — `TvController/Core/Services/ADB/AdbMessageDecoder.swift`
- **AdbMessageTests** (12 connections) — `TvControllerTests/AdbMessageTests.swift`
- **.encoded()** (8 connections) — `TvController/Core/Services/ADB/AdbMessage.swift`
- **.testPacketSplitAcrossThreeChunks()** (5 connections) — `TvControllerTests/AdbMessageTests.swift`
- **.testRoundTripForEmptySmallAndMaximumPayloads()** (5 connections) — `TvControllerTests/AdbMessageTests.swift`
- **.testSeveralPacketsInOneChunkWithTrailingPartial()** (5 connections) — `TvControllerTests/AdbMessageTests.swift`
- **AdbConstants** (4 connections) — `TvController/Core/Services/ADB/AdbMessageDecoder.swift`
- **.readUInt32()** (4 connections) — `TvController/Core/Services/ADB/AdbMessageDecoder.swift`
- **UInt32** (4 connections)
- **.testBadMagicThrows()** (4 connections) — `TvControllerTests/AdbMessageTests.swift`
- **.testOversizedPayloadThrows()** (4 connections) — `TvControllerTests/AdbMessageTests.swift`
- **AdbMessageDecoder.swift** (3 connections) — `TvController/Core/Services/ADB/AdbMessageDecoder.swift`
- **.testEncodedHeaderMatchesTheWireFormat()** (3 connections) — `TvControllerTests/AdbMessageTests.swift`
- **.testUnknownCommandThrows()** (3 connections) — `TvControllerTests/AdbMessageTests.swift`
- **.init()** (2 connections) — `TvController/Core/Services/ADB/AdbMessageDecoder.swift`
- **Int** (2 connections)
- **.testPayloadStringStopsAtNUL()** (2 connections) — `TvControllerTests/AdbMessageTests.swift`
- **.bufferedByteCount** (1 connections) — `TvController/Core/Services/ADB/AdbMessageDecoder.swift`
- **.reset()** (1 connections) — `TvController/Core/Services/ADB/AdbMessageDecoder.swift`
- **Data** (1 connections)
- **Duration** (1 connections)
- **UInt16** (1 connections)
- **.testCommandWordsSpellTheirNames()** (1 connections) — `TvControllerTests/AdbMessageTests.swift`

## Relationships

- [AdbMessage](AdbMessage.md) (14 shared connections)
- [SelfSignedCertificateTests](SelfSignedCertificateTests.md) (2 shared connections)
- [ADB TCP/TLS Transport](ADB_TCP-TLS_Transport.md) (1 shared connections)
- [TLS Framed Socket (Foundation)](TLS_Framed_Socket_Foundation.md) (1 shared connections)
- [ADB Handshake & Auth](ADB_Handshake_&_Auth.md) (1 shared connections)
- [ADB Handshake & Auth (Equatable)](ADB_Handshake_&_Auth_Equatable.md) (1 shared connections)
- [AndroidPublicKeyTests](AndroidPublicKeyTests.md) (1 shared connections)

## Source Files

- `TvController/Core/Services/ADB/AdbMessage.swift`
- `TvController/Core/Services/ADB/AdbMessageDecoder.swift`
- `TvControllerTests/AdbMessageTests.swift`

## Audit Trail

- EXTRACTED: 35 (56%)
- INFERRED: 28 (44%)
- AMBIGUOUS: 0 (0%)

---

*Part of the graphify knowledge wiki. See [index](index.md) to navigate.*