# Keychain Client Identity

> 22 nodes · cohesion 0.12

## Key Concepts

- **ClientIdentity** (21 connections) — `TvController/Core/Services/AndroidTVRemote/ClientIdentity.swift`
- **IdentityError** (10 connections) — `TvController/Core/Services/AndroidTVRemote/ClientIdentity.swift`
- **.loadOrCreate()** (6 connections) — `TvController/Core/Services/AndroidTVRemote/ClientIdentity.swift`
- **.createInKeychain()** (5 connections) — `TvController/Core/Services/AndroidTVRemote/ClientIdentity.swift`
- **.load()** (5 connections) — `TvController/Core/Services/AndroidTVRemote/ClientIdentity.swift`
- **.init()** (4 connections) — `TvController/Core/Services/AndroidTVRemote/AndroidTVController.swift`
- **.loadFromKeychain()** (4 connections) — `TvController/Core/Services/AndroidTVRemote/ClientIdentity.swift`
- **.init()** (4 connections) — `TvController/Core/Services/AndroidTVRemote/RemoteClient.swift`
- **SecCertificate** (2 connections)
- **.testExponentIs65537()** (2 connections) — `TvControllerTests/ClientIdentityTests.swift`
- **.testLoadsIdentityFromAppBundle()** (2 connections) — `TvControllerTests/ClientIdentityTests.swift`
- **.testModulusIs256BytesWithoutSignByte()** (2 connections) — `TvControllerTests/ClientIdentityTests.swift`
- **.testRejectsWrongPassphrase()** (2 connections) — `TvControllerTests/ClientIdentityTests.swift`
- **importFailed** (1 connections) — `TvController/Core/Services/AndroidTVRemote/ClientIdentity.swift`
- **keyGenerationFailed** (1 connections) — `TvController/Core/Services/AndroidTVRemote/ClientIdentity.swift`
- **missingBundleResource** (1 connections) — `TvController/Core/Services/AndroidTVRemote/ClientIdentity.swift`
- **noIdentityInArchive** (1 connections) — `TvController/Core/Services/AndroidTVRemote/ClientIdentity.swift`
- **OSStatus** (1 connections)
- **SecIdentity** (1 connections)
- **String** (1 connections)
- **Data** (1 connections)
- **NWEndpoint** (1 connections)

## Relationships

- [Keychain Client Identity (RSAPublicNumbers)](Keychain_Client_Identity_RSAPublicNumbers.md) (7 shared connections)
- [TVCertificateStore](TVCertificateStore.md) (3 shared connections)
- [Android TV Controller](Android_TV_Controller.md) (3 shared connections)
- [Polo Pairing Client](Polo_Pairing_Client.md) (3 shared connections)
- [TLS Framed Socket](TLS_Framed_Socket.md) (2 shared connections)
- [TV Pairing ViewModel](TV_Pairing_ViewModel.md) (2 shared connections)
- [Siri App Intents](Siri_App_Intents.md) (2 shared connections)
- [TVDiscovery](TVDiscovery.md) (1 shared connections)
- [X.509v3 DER Certificate](X.509v3_DER_Certificate.md) (1 shared connections)

## Source Files

- `TvController/Core/Services/AndroidTVRemote/AndroidTVController.swift`
- `TvController/Core/Services/AndroidTVRemote/ClientIdentity.swift`
- `TvController/Core/Services/AndroidTVRemote/RemoteClient.swift`
- `TvControllerTests/ClientIdentityTests.swift`

## Audit Trail

- EXTRACTED: 51 (100%)
- INFERRED: 0 (0%)
- AMBIGUOUS: 0 (0%)

---

*Part of the graphify knowledge wiki. See [index](index.md) to navigate.*