# AdbMessage

> 25 nodes · cohesion 0.12

## Key Concepts

- **AdbMessage** (29 connections) — `TvController/Core/Services/ADB/AdbMessage.swift`
- **AdbCommand** (16 connections) — `TvController/Core/Services/ADB/AdbMessage.swift`
- **.nextMessage()** (7 connections) — `TvController/Core/Services/ADB/AdbConnection+Transport.swift`
- **UInt32** (6 connections)
- **.checksum()** (5 connections) — `TvController/Core/Services/ADB/AdbMessage.swift`
- **.awaitPacket()** (4 connections) — `TvController/Core/Services/ADB/AdbConnection+Transport.swift`
- **.takeBuffered()** (4 connections) — `TvController/Core/Services/ADB/AdbConnection+Transport.swift`
- **AdbMessage.swift** (4 connections) — `TvController/Core/Services/ADB/AdbMessage.swift`
- **.init()** (4 connections) — `TvController/Core/Services/ADB/AdbMessage.swift`
- **Data** (4 connections)
- **.appendLittleEndian()** (3 connections) — `TvController/Core/Services/ADB/AdbMessage.swift`
- **Data** (2 connections) — `TvController/Core/Services/ADB/AdbMessage.swift`
- **String** (2 connections)
- **.testChecksumSumsBytes()** (2 connections) — `TvControllerTests/AdbMessageTests.swift`
- **Duration** (1 connections)
- **auth** (1 connections) — `TvController/Core/Services/ADB/AdbMessage.swift`
- **close** (1 connections) — `TvController/Core/Services/ADB/AdbMessage.swift`
- **connect** (1 connections) — `TvController/Core/Services/ADB/AdbMessage.swift`
- **.name** (1 connections) — `TvController/Core/Services/ADB/AdbMessage.swift`
- **okay** (1 connections) — `TvController/Core/Services/ADB/AdbMessage.swift`
- **open** (1 connections) — `TvController/Core/Services/ADB/AdbMessage.swift`
- **startTLS** (1 connections) — `TvController/Core/Services/ADB/AdbMessage.swift`
- **sync** (1 connections) — `TvController/Core/Services/ADB/AdbMessage.swift`
- **write** (1 connections) — `TvController/Core/Services/ADB/AdbMessage.swift`
- **.payloadString** (1 connections) — `TvController/Core/Services/ADB/AdbMessage.swift`

## Relationships

- [AdbMessageTests](AdbMessageTests.md) (14 shared connections)
- [ADB TCP/TLS Transport](ADB_TCP-TLS_Transport.md) (6 shared connections)
- [AdbStream](AdbStream.md) (3 shared connections)
- [ADB Handshake & Auth (Equatable)](ADB_Handshake_&_Auth_Equatable.md) (3 shared connections)
- [ADB Handshake & Auth](ADB_Handshake_&_Auth.md) (2 shared connections)
- [RemoteFeature](RemoteFeature.md) (1 shared connections)
- [TLS Framed Socket (Foundation)](TLS_Framed_Socket_Foundation.md) (1 shared connections)
- [Remote ViewModel](Remote_ViewModel.md) (1 shared connections)

## Source Files

- `TvController/Core/Services/ADB/AdbConnection+Transport.swift`
- `TvController/Core/Services/ADB/AdbMessage.swift`
- `TvControllerTests/AdbMessageTests.swift`

## Audit Trail

- EXTRACTED: 54 (81%)
- INFERRED: 13 (19%)
- AMBIGUOUS: 0 (0%)

---

*Part of the graphify knowledge wiki. See [index](index.md) to navigate.*