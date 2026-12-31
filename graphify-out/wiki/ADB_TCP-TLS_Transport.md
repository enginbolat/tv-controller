# ADB TCP/TLS Transport

> 15 nodes · cohesion 0.26

## Key Concepts

- **AdbConnection** (14 connections) — `TvController/Core/Services/ADB/AdbConnection+Transport.swift`
- **.openSocket()** (7 connections) — `TvController/Core/Services/ADB/AdbConnection+Transport.swift`
- **.resume()** (7 connections) — `TvController/Core/Services/ADB/AdbConnection+Transport.swift`
- **.fail()** (6 connections) — `TvController/Core/Services/ADB/AdbConnection+Transport.swift`
- **.ingest()** (6 connections) — `TvController/Core/Services/ADB/AdbConnection+Transport.swift`
- **.receiveLoop()** (6 connections) — `TvController/Core/Services/ADB/AdbConnection+Transport.swift`
- **.log()** (5 connections) — `TvController/Core/Services/ADB/AdbConnection+Transport.swift`
- **.handle()** (4 connections) — `TvController/Core/Services/ADB/AdbConnection+Transport.swift`
- **.send()** (4 connections) — `TvController/Core/Services/ADB/AdbConnection+Transport.swift`
- **.awaitReady()** (3 connections) — `TvController/Core/Services/ADB/AdbConnection+Transport.swift`
- **Error** (2 connections)
- **NWConnection** (2 connections)
- **Data** (1 connections)
- **Result** (1 connections)
- **String** (1 connections)

## Relationships

- [AdbMessage](AdbMessage.md) (6 shared connections)
- [AdbStream](AdbStream.md) (3 shared connections)
- [TLS Framed Socket (Foundation)](TLS_Framed_Socket_Foundation.md) (1 shared connections)
- [ADB Handshake & Auth](ADB_Handshake_&_Auth.md) (1 shared connections)
- [RemoteFeature](RemoteFeature.md) (1 shared connections)
- [AdbMessageTests](AdbMessageTests.md) (1 shared connections)

## Source Files

- `TvController/Core/Services/ADB/AdbConnection+Transport.swift`

## Audit Trail

- EXTRACTED: 38 (93%)
- INFERRED: 3 (7%)
- AMBIGUOUS: 0 (0%)

---

*Part of the graphify knowledge wiki. See [index](index.md) to navigate.*