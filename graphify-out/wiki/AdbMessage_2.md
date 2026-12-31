# AdbMessage

> God node · 29 connections · `TvController/Core/Services/ADB/AdbMessage.swift`

**Community:** [AdbMessage](AdbMessage.md)

## Connections by Relation

### calls
- .write() `INFERRED`
- .close() `INFERRED`
- .testPacketSplitAcrossThreeChunks() `INFERRED`
- .testRoundTripForEmptySmallAndMaximumPayloads() `INFERRED`
- .testSeveralPacketsInOneChunkWithTrailingPartial() `INFERRED`
- .testBadMagicThrows() `INFERRED`
- .testOversizedPayloadThrows() `INFERRED`
- .testEncodedHeaderMatchesTheWireFormat() `INFERRED`
- .testPayloadStringStopsAtNUL() `INFERRED`

### contains
- DecodeError `EXTRACTED`
- AdbMessage.swift `EXTRACTED`

### implements
- Equatable `EXTRACTED`

### method
- .encoded() `EXTRACTED`
- .checksum() `EXTRACTED`
- .init() `EXTRACTED`
- .payloadString `EXTRACTED`

### references
- AdbConnection `EXTRACTED`
- AdbCommand `EXTRACTED`
- .append() `EXTRACTED`
- .resume() `EXTRACTED`
- .nextMessage() `EXTRACTED`
- UInt32 `EXTRACTED`
- .route() `EXTRACTED`
- .log() `EXTRACTED`
- Data `EXTRACTED`
- .send() `EXTRACTED`
- .awaitPacket() `EXTRACTED`
- .takeBuffered() `EXTRACTED`
- String `EXTRACTED`

---

*Part of the graphify knowledge wiki. See [index](index.md) to navigate.*