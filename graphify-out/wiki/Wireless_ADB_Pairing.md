# Wireless ADB Pairing

> 15 nodes · cohesion 0.30

## Key Concepts

- **AdbPairingClient** (16 connections) — `TvController/Core/Services/ADB/AdbPairingClient.swift`
- **.pair()** (12 connections) — `TvController/Core/Services/ADB/AdbPairingClient.swift`
- **.readPacket()** (7 connections) — `TvController/Core/Services/ADB/AdbPairingClient.swift`
- **NWConnection** (7 connections)
- **.readExactly()** (5 connections) — `TvController/Core/Services/ADB/AdbPairingClient.swift`
- **.sendPacket()** (5 connections) — `TvController/Core/Services/ADB/AdbPairingClient.swift`
- **Data** (5 connections)
- **.buildPeerInfo()** (4 connections) — `TvController/Core/Services/ADB/AdbPairingClient.swift`
- **.connect()** (4 connections) — `TvController/Core/Services/ADB/AdbPairingClient.swift`
- **.exportKeyingMaterial()** (4 connections) — `TvController/Core/Services/ADB/AdbPairingClient.swift`
- **.makeTLSConnection()** (4 connections) — `TvController/Core/Services/ADB/AdbPairingClient.swift`
- **.init()** (3 connections) — `TvController/Core/Services/ADB/AdbPairingClient.swift`
- **NWEndpoint** (2 connections)
- **Int** (1 connections)
- **SecIdentity** (1 connections)

## Relationships

- [AndroidPublicKey](AndroidPublicKey.md) (3 shared connections)
- [ADB RSA Keychain Key (AdbKey)](ADB_RSA_Keychain_Key_AdbKey.md) (2 shared connections)
- [Wireless ADB Pairing (PairingError)](Wireless_ADB_Pairing_PairingError.md) (2 shared connections)
- [ADB APK Manager](ADB_APK_Manager.md) (2 shared connections)
- [ADB RSA Keychain Key](ADB_RSA_Keychain_Key.md) (2 shared connections)
- [AdbStream](AdbStream.md) (2 shared connections)
- [TLS Framed Socket (Foundation)](TLS_Framed_Socket_Foundation.md) (1 shared connections)
- [RemoteFeature](RemoteFeature.md) (1 shared connections)
- [ADB SPAKE2 & AES-GCM](ADB_SPAKE2_&_AES-GCM.md) (1 shared connections)

## Source Files

- `TvController/Core/Services/ADB/AdbPairingClient.swift`

## Audit Trail

- EXTRACTED: 40 (83%)
- INFERRED: 8 (17%)
- AMBIGUOUS: 0 (0%)

---

*Part of the graphify knowledge wiki. See [index](index.md) to navigate.*