# Graph Report - tv-controller  (2027-01-01)

## Corpus Check
- 109 files · ~106,142 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 9 file(s) not represented in the graph (top: .plist 3, (none) 2, .pbxproj 1)

## Summary
- 2192 nodes · 4288 edges · 106 communities (81 shown, 25 thin omitted)
- Extraction: 91% EXTRACTED · 9% INFERRED · 0% AMBIGUOUS · INFERRED: 405 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- Remote Protobuf: Remote KeyCode
- Android TV Controller
- Siri App Intents
- TLS Framed Socket
- AdbStream
- README Docs
- Remote Protobuf: Remote Message
- ADB APK Package Service
- SPAKE25519 PAKE Engine
- Curve25519 Field Arithmetic: fe
- Remote ViewModel
- X.509v3 DER Certificate
- Apps Launcher ViewModel
- Remote Protobuf: Sendable
- Curve25519 Field Arithmetic: x25519_ge_sca
- TV Pairing ViewModel
- TVEvent
- EN/TR Localization
- EN/TR Localization (String)
- AdbMessage
- Polo Pairing Protobuf: Polo OuterMessage
- TLS Framed Socket (Foundation)
- ADB Handshake & Auth
- ADB SPAKE2 & AES-GCM
- AdbMessageTests
- AndroidPublicKeyTests
- EN/TR Localization (Apk)
- TV Pairing UI
- Fiat Curve25519 32-bit
- Keychain Client Identity
- internal.h
- Curve25519 Field Arithmetic: curve25519.c
- Polo Pairing Protobuf: polo.pb
- Remote Protobuf: SwiftProtobuf
- EN/TR Localization (Remote)
- APK Manager ViewModel
- RemoteKey
- MockApkManager
- DPadView
- Fiat Curve25519 64-bit
- ADB RSA Keychain Key
- Remote Protobuf: Remote Configure
- ConnectionState
- EN/TR Localization (L10n)
- EN/TR Localization (Adb)
- Keychain Client Identity (RSAPublicNumbers)
- Remote Protobuf: Remote Error
- MockTVController
- TVControlling
- ADB APK Manager
- Remote Protobuf: Remote EditInfo
- TVCertificateStore
- sha.h
- ADB TCP/TLS Transport
- Wireless ADB Pairing
- RemoteFeature
- Polo Pairing Client
- ContentView
- SelfSignedCertificateTests
- ModeSwitcherView
- Remote Protobuf: _StorageClass
- Design System Tokens
- Touchpad Screen UI
- ADB Handshake & Auth (Equatable)
- Root Session Coordinator
- internal.h (spake2_ctx_st)
- Polo Pairing Protobuf: Encoding
- Polo Pairing Protobuf: Polo PairingRequest
- Remote Protobuf: Remote Direction
- APK Manager UI
- Design System Tokens (Fonts)
- EN/TR Localization (Apps)
- Polo Pairing Protobuf: Polo Configuration
- PairingSecret
- PairingSecretTests
- TVEndpointResolver
- RemoteButtonView
- ApkManaging
- Polo Pairing Protobuf: Polo Options
- Polo Pairing Protobuf: Polo SecretAck
- Remote Screen UI
- BackgroundGrace
- Wireless ADB Pairing (PairingError)
- Polo Pairing Protobuf: Polo PairingRequest (Po
- Polo Pairing Protobuf: Polo Secret
- App Constants & Timeouts
- ADB RSA Keychain Key (AdbKey)
- Wireless ADB Bonjour
- AppDependencies
- TVDiscovery
- NWEndpointHost+Text
- APK Manager ViewModel (Phase)
- AndroidPublicKey
- Polo Pairing Protobuf: Polo ConfigurationA
- Remote Protobuf: Remote SetVolumeLevel
- Remote Protobuf: Remote VoicePayload
- Touchpad Gesture Engine
- Remote Protobuf: Remote PingRequest
- Remote Protobuf: Remote ResetPreferredAudi
- Remote Protobuf: Remote SetActive
- Design System Tokens (Color)
- TextFieldContext
- internal.h (spake2_state_t)
- generate-cert.sh
- Icons

## God Nodes (most connected - your core abstractions)
1. `Remote_RemoteKeyCode` - 317 edges
2. `Remote_RemoteMessage` - 89 edges
3. `SwiftProtobuf` - 46 edges
4. `Polo_Wire_Protobuf_OuterMessage` - 45 edges
5. `AndroidTVController` - 42 edges
6. `TLSConnection` - 36 edges
7. `RemoteKey` - 36 edges
8. `Apk` - 31 edges
9. `RemoteClient` - 30 edges
10. `AdbMessage` - 29 edges

## Surprising Connections (you probably didn't know these)
- `Cardinal Silver Directional Chevrons` --semantically_similar_to--> `DPadArrowButton`  [INFERRED] [semantically similar]
  TvController/Assets.xcassets/AppIcon.appiconset/1024.png → TvController/Components/DPadView.swift
- `Circular D-Pad Remote Motif` --semantically_similar_to--> `DPadView`  [INFERRED] [semantically similar]
  TvController/Assets.xcassets/AppIcon.appiconset/1024.png → TvController/Components/DPadView.swift
- `TvController 1024pt App Icon` --conceptually_related_to--> `TvControllerApp`  [INFERRED]
  TvController/Assets.xcassets/AppIcon.appiconset/1024.png → TvController/App/TvControllerApp.swift
- `Dark Charcoal & Matte Black Visual Identity` --conceptually_related_to--> `Theme`  [INFERRED]
  TvController/Assets.xcassets/AppIcon.appiconset/1024.png → TvController/Core/Theme/Theme.swift
- `Circular D-Pad Remote Motif` --conceptually_related_to--> `RemoteView`  [INFERRED]
  TvController/Assets.xcassets/AppIcon.appiconset/1024.png → TvController/Features/Remote/RemoteView.swift

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **Android TV Remote v2 Discovery, Polo Pairing, and Pinned TLS Session Flow** — docs_step2_android_tv_remote_tvdiscovery, docs_step2_android_tv_remote_clientidentity, docs_step2_android_tv_remote_pairingclient, docs_step2_android_tv_remote_messageframing, docs_step2_android_tv_remote_remoteclient, docs_step2_android_tv_remote_androidtvcontroller [EXTRACTED 1.00]
- **ADB Packet Multiplexing, Chunked Sync Push, and Package Installation Pipeline** — docs_step3_adb_apk_adbkey, docs_step3_adb_apk_adbmessage, docs_step3_adb_apk_adbconnection, docs_step3_adb_apk_adbsync, docs_step3_adb_apk_adbpackageservice [EXTRACTED 1.00]
- **Android 11+ Wireless Debugging SPAKE25519 TLS Pairing and App Store Build Stripping** — docs_step4_wireless_debugging_spake25519, third_party_notices_boringssl, docs_step4_wireless_debugging_tls_pairing_transport, docs_step4_wireless_debugging_tls_connect, readme_app_store_build [EXTRACTED 1.00]

## Communities (106 total, 25 thin omitted)

### Community 0 - "Remote Protobuf: Remote KeyCode"
Cohesion: 0.01
Nodes (308): Remote_RemoteKeyCode, keycode0, keycode1, keycode11, keycode12, keycode2, keycode3, keycode3DMode (+300 more)

### Community 1 - "Android TV Controller"
Cohesion: 0.05
Nodes (14): AndroidTVController, RemoteClient, Update, currentApp, started, textFieldFocus, volume, RemoteFeature (+6 more)

### Community 2 - "Siri App Intents"
Cohesion: 0.05
Nodes (40): AppIntents, TvControllerApp, SiriTVError, .errorDescription, noPairedTV, unknownApp, SiriTVExecutor, DecreaseTVVolumeIntent (+32 more)

### Community 3 - "TLS Framed Socket"
Cohesion: 0.06
Nodes (16): MessageFraming, FramingError, malformedVarint, messageTooLarge, MessageFramingDecoder, .bufferedByteCount, TLSConnection, ConnectionError (+8 more)

### Community 4 - "AdbStream"
Cohesion: 0.07
Nodes (9): AdbConnection, AdbStream, AdbStreamReader, AdbSync, SyncError, deviceRefused, truncated, unexpectedResponse (+1 more)

### Community 5 - "README Docs"
Cohesion: 0.08
Nodes (31): raw-design HTML Reference Screens & Dark Theme Palette, TVControlling Protocol & MockTVController Contract, Bundled client.p12 PKCS#12 Identity, AndroidTVController Service Adapter, ClientIdentity SecIdentity & RSAPublicNumbers Loader, MessageFraming Varint Length-Prefixed Protobuf Codec, PairingClient Polo TLS Pairing & Fingerprint Pinning, RemoteClient Pinned TLS Session & Key Injector (+23 more)

### Community 6 - "Remote Protobuf: Remote Message"
Cohesion: 0.07
Nodes (19): Remote_RemoteMessage, .hasRemoteAdjustVolumeLevel, .hasRemoteAppLinkLaunchRequest, .hasRemoteConfigure, .hasRemoteError, .hasRemoteImeBatchEdit, .hasRemoteImeKeyInject, .hasRemoteImeShowRequest (+11 more)

### Community 7 - "ADB APK Package Service"
Cohesion: 0.10
Nodes (7): AdbPackageService, PackageError, deviceReported, invalidPackageName, pushIncomplete, unexpectedOutput, AdbPackageServiceTests

### Community 8 - "SPAKE25519 PAKE Engine"
Cohesion: 0.11
Nodes (17): left_shift_3(), scalar_add(), scalar_cmov(), scalar_double(), SPAKE2_CTX_free(), SPAKE2_CTX_new(), SPAKE2_generate_msg(), bn_add_words() (+9 more)

### Community 9 - "Curve25519 Field Arithmetic: fe"
Cohesion: 0.15
Nodes (33): fe_carry(), fe_cmov(), fe_copy(), fe_copy_lt(), fe_cswap(), fe_frombytes(), fe_invert(), fe_isnegative() (+25 more)

### Community 10 - "Remote ViewModel"
Cohesion: 0.10
Nodes (13): .body, .navigationRow, .volumeRow, RemoteMode, apps, .id, keys, .title (+5 more)

### Community 11 - "X.509v3 DER Certificate"
Cohesion: 0.17
Nodes (6): DER, SelfSignedCertificate, GenerationError, invalidCertificateData, publicKeyExtractionFailed, signingFailed

### Community 12 - "Apps Launcher ViewModel"
Cohesion: 0.10
Nodes (8): AppsView, .body, .columns, AppsViewModel, .filteredApps, .content, TVApp, .id

### Community 13 - "Remote Protobuf: Sendable"
Cohesion: 0.09
Nodes (12): Remote_RemoteAppInfo, Remote_RemoteImeKeyInject, .appInfo, .hasAppInfo, .hasTextFieldStatus, .textFieldStatus, Remote_RemoteImeShowRequest, .hasRemoteTextFieldStatus (+4 more)

### Community 14 - "Curve25519 Field Arithmetic: x25519_ge_sca"
Cohesion: 0.25
Nodes (28): cmov(), cmov_cached(), fe_add(), fe_mul_tll(), fe_sub(), ge_double_scalarmult_vartime(), ge_madd(), ge_msub() (+20 more)

### Community 15 - "TV Pairing ViewModel"
Cohesion: 0.11
Nodes (12): DiscoveredTV, .id, PairingViewModel, .canSubmitCode, .emptyMessage, .isSearching, Step, connecting (+4 more)

### Community 16 - "TVEvent"
Cohesion: 0.09
Nodes (19): RemoteCommand, .id, launchApp, moveCursor, sendText, setVolume, tapCursor, voiceSearch (+11 more)

### Community 17 - "EN/TR Localization"
Cohesion: 0.15
Nodes (24): Pairing, .cancel, .changeTV, .codePrompt, .connecting, .errorCodeHex, .errorCodeLength, .errorCodeMismatch (+16 more)

### Community 18 - "EN/TR Localization (String)"
Cohesion: 0.12
Nodes (7): Error, .dismiss, .notConnected, .title, .errorDescription, .errorDescription, .statusRow

### Community 19 - "AdbMessage"
Cohesion: 0.12
Nodes (13): AdbCommand, auth, close, connect, .name, okay, open, startTLS (+5 more)

### Community 20 - "Polo Pairing Protobuf: Polo OuterMessage"
Cohesion: 0.08
Nodes (13): Polo_Wire_Protobuf_OuterMessage, .hasConfiguration, .hasConfigurationAck, .hasOptions, .hasPairingRequest, .hasPairingRequestAck, .hasProtocolVersion, .hasSecret (+5 more)

### Community 21 - "TLS Framed Socket (Foundation)"
Cohesion: 0.18
Nodes (6): CryptoKit, Foundation, Network, OSLog, Security, AdbAuth

### Community 22 - "ADB Handshake & Auth"
Cohesion: 0.11
Nodes (7): AdbConnection, State, authenticating, awaitingAuthorization, connected, connecting, idle

### Community 23 - "ADB SPAKE2 & AES-GCM"
Cohesion: 0.12
Nodes (12): AdbPairingAuth, AuthError, cipherNotInitialized, contextCreationFailed, decryptionFailed, encryptionFailed, invalidPeerMessage, messageGenerationFailed (+4 more)

### Community 24 - "AdbMessageTests"
Cohesion: 0.15
Nodes (4): AdbConstants, AdbMessageDecoder, .bufferedByteCount, AdbMessageTests

### Community 25 - "AndroidPublicKeyTests"
Cohesion: 0.13
Nodes (5): AndroidPublicKey, Data, .value, AndroidPublicKeyTests, .modulus

### Community 26 - "EN/TR Localization (Apk)"
Cohesion: 0.09
Nodes (23): Apk, .cancel, .close, .empty, .installConfirm, .installedSection, .installingOnTV, .installTitle (+15 more)

### Community 27 - "TV Pairing UI"
Cohesion: 0.18
Nodes (9): .currentTV, .body, PairingView, .cancelButton, .codeBinding, .content, Current, .errorBinding (+1 more)

### Community 28 - "Fiat Curve25519 32-bit"
Cohesion: 0.28
Nodes (17): fiat_25519_add(), fiat_25519_addcarryx_u25(), fiat_25519_addcarryx_u26(), fiat_25519_carry(), fiat_25519_carry_mul(), fiat_25519_carry_scmul_121666(), fiat_25519_carry_square(), fiat_25519_cmovznz_u32() (+9 more)

### Community 29 - "Keychain Client Identity"
Cohesion: 0.12
Nodes (6): ClientIdentity, IdentityError, importFailed, keyGenerationFailed, missingBundleResource, noIdentityInArchive

### Community 30 - "internal.h"
Cohesion: 0.13
Nodes (10): fe_frombytes_strict(), table_select(), constant_time_conditional_memxor(), constant_time_eq_8(), constant_time_eq_w(), constant_time_is_zero_8(), constant_time_is_zero_w(), constant_time_msb_8() (+2 more)

### Community 31 - "Curve25519 Field Arithmetic: curve25519.c"
Cohesion: 0.18
Nodes (18): ED25519_keypair(), ED25519_keypair_from_seed(), fe_0(), fe_1(), fe_loose_0(), fe_loose_1(), ge_cached_0(), ge_p2_0() (+10 more)

### Community 32 - "Polo Pairing Protobuf: polo.pb"
Cohesion: 0.10
Nodes (16): FoundationEssentials, EncodingType, alphanumeric, hexadecimal, numeric, qrcode, unknown, RoleType (+8 more)

### Community 33 - "Remote Protobuf: SwiftProtobuf"
Cohesion: 0.12
Nodes (11): SwiftProtobuf, _GeneratedWithProtocGenSwiftVersion, _2, _GeneratedWithProtocGenSwiftVersion, _2, Remote_RemoteAppLinkLaunchRequest, .remoteAppLinkLaunchRequest, .remoteSetPreferredAudioDevice (+3 more)

### Community 34 - "EN/TR Localization (Remote)"
Cohesion: 0.10
Nodes (21): Remote, .back, .connected, .connecting, .disconnected, .down, .home, .left (+13 more)

### Community 35 - "APK Manager ViewModel"
Cohesion: 0.15
Nodes (4): ApkViewModel, .isBusy, .isLoadingList, UniformTypeIdentifiers

### Community 36 - "RemoteKey"
Cohesion: 0.10
Nodes (17): .keyCode, RemoteKey, back, clear, down, enter, home, .id (+9 more)

### Community 37 - "MockApkManager"
Cohesion: 0.14
Nodes (5): MockApkManager, InstalledPackage, .displayName, .id, .isRecognised

### Community 38 - "DPadView"
Cohesion: 0.13
Nodes (13): DPadArrowButton, DPadView, .arrowOffset, .arrowSide, .okDiameter, .keysMode, Direction, down (+5 more)

### Community 39 - "Fiat Curve25519 64-bit"
Cohesion: 0.29
Nodes (15): fiat_25519_add(), fiat_25519_addcarryx_u51(), fiat_25519_carry(), fiat_25519_carry_mul(), fiat_25519_carry_scmul_121666(), fiat_25519_carry_square(), fiat_25519_cmovznz_u64(), fiat_25519_from_bytes() (+7 more)

### Community 40 - "ADB RSA Keychain Key"
Cohesion: 0.14
Nodes (8): AdbKeyError, .errorDescription, generationFailed, keychain, noPublicKey, signingFailed, unexpectedTokenLength, unsupportedKeySize

### Community 41 - "Remote Protobuf: Remote Configure"
Cohesion: 0.12
Nodes (7): Remote_RemoteConfigure, .deviceInfo, .hasDeviceInfo, Remote_RemoteDeviceInfo, .remoteConfigure, .remoteVoiceBegin, Remote_RemoteVoiceBegin

### Community 42 - "ConnectionState"
Cohesion: 0.12
Nodes (10): ConnectionPill, .body, TVRow, .body, ConnectionState, connected, connecting, disconnected (+2 more)

### Community 43 - "EN/TR Localization (L10n)"
Cohesion: 0.12
Nodes (15): L10n, .isTurkish, Keyboard, .errorUnsupported, .placeholder, .send, .title, .tvFieldActive (+7 more)

### Community 44 - "EN/TR Localization (Adb)"
Cohesion: 0.12
Nodes (14): Adb, .awaitingAuthorization, .errorClosed, .errorKey, .errorNoOutput, .errorPairingCode, .errorPairingCodeWrong, .errorPairingFailed (+6 more)

### Community 45 - "Keychain Client Identity (RSAPublicNumbers)"
Cohesion: 0.20
Nodes (6): DERReader, RSAPublicNumbers, Error, malformedDER, noPublicKey, ClientIdentityTests

### Community 46 - "Remote Protobuf: Remote Error"
Cohesion: 0.15
Nodes (7): Remote_RemoteError, .hasMessage, .message, _StorageClass, .remoteError, .remoteStart, Remote_RemoteStart

### Community 48 - "TVControlling"
Cohesion: 0.14
Nodes (6): CursorDelta, PowerState, off, on, .toggled, TVControlling

### Community 50 - "Remote Protobuf: Remote EditInfo"
Cohesion: 0.13
Nodes (6): Remote_RemoteEditInfo, .hasTextFieldStatus, .textFieldStatus, Remote_RemoteImeBatchEdit, Remote_RemoteImeObject, .remoteImeBatchEdit

### Community 51 - "TVCertificateStore"
Cohesion: 0.24
Nodes (3): TVCertificateStore, StoreError, keychain

### Community 52 - "sha.h"
Cohesion: 0.20
Nodes (11): ED25519_sign(), ED25519_verify(), X25519(), x25519_scalar_mult(), update_with_length_prefix(), constant_time_declassify_int(), CRYPTO_memcmp(), SHA512() (+3 more)

### Community 55 - "RemoteFeature"
Cohesion: 0.15
Nodes (8): RemoteError, .errorDescription, imeUnsupported, keysUnsupported, notPaired, TimeoutError, .errorDescription, withTimeout()

### Community 57 - "ContentView"
Cohesion: 0.15
Nodes (5): SwiftUI, .body, ContentView, .body, KnownTVApps

### Community 58 - "SelfSignedCertificateTests"
Cohesion: 0.23
Nodes (3): TvController, SelfSignedCertificateTests, XCTest

### Community 59 - "ModeSwitcherView"
Cohesion: 0.21
Nodes (9): ModeSwitcherPreview, .body, ModeSwitcherView, .body, SearchField, .body, SearchFieldPreview, .body (+1 more)

### Community 60 - "Remote Protobuf: _StorageClass"
Cohesion: 0.15
Nodes (5): Remote_RemoteAdjustVolumeLevel, .remoteAdjustVolumeLevel, .remotePingResponse, _StorageClass, Remote_RemotePingResponse

### Community 61 - "Design System Tokens"
Cohesion: 0.19
Nodes (10): TvController 1024pt App Icon, Cardinal Silver Directional Chevrons, Circular D-Pad Remote Motif, Warm Orange Center Select Disc, Theme, Colors, Opacity, Radius (+2 more)

### Community 62 - "Touchpad Screen UI"
Cohesion: 0.29
Nodes (4): .touchpadMode, TouchpadView, .body, TouchpadViewModel

### Community 63 - "ADB Handshake & Auth (Equatable)"
Cohesion: 0.17
Nodes (11): AdbError, authorizationRejected, closed, .errorDescription, streamRefused, timedOut, unreachable, DecodeError (+3 more)

### Community 64 - "Root Session Coordinator"
Cohesion: 0.20
Nodes (6): RootView, .closeAction, .content, .errorBinding, .forgetAction, .message

### Community 65 - "internal.h (spake2_ctx_st)"
Cohesion: 0.17
Nodes (12): spake2_ctx_st, disable_password_scalar_hack, my_msg, my_name, my_name_len, my_role, password_hash, password_scalar (+4 more)

### Community 66 - "Polo Pairing Protobuf: Encoding"
Cohesion: 0.17
Nodes (6): Encoding, .hasSymbolLength, .hasType, .isInitialized, .symbolLength, .type

### Community 67 - "Polo Pairing Protobuf: Polo PairingRequest"
Cohesion: 0.17
Nodes (7): .pairingRequest, Polo_Wire_Protobuf_PairingRequest, .clientName, .hasClientName, .hasServiceName, .isInitialized, .serviceName

### Community 68 - "Remote Protobuf: Remote Direction"
Cohesion: 0.17
Nodes (9): Remote_RemoteDirection, endLong, .rawValue, short, startLong, unknownDirection, UNRECOGNIZED, Remote_RemoteKeyInject (+1 more)

### Community 69 - "APK Manager UI"
Cohesion: 0.24
Nodes (6): ApkView, .body, .installedList, .pickButton, .retryRow, .manageButton

### Community 70 - "Design System Tokens (Fonts)"
Cohesion: 0.25
Nodes (5): .body, .content, Fonts, .body, .header

### Community 71 - "EN/TR Localization (Apps)"
Cohesion: 0.18
Nodes (10): Apps, .all, .browser, .clearSearch, .empty, .files, .gallery, .recents (+2 more)

### Community 72 - "Polo Pairing Protobuf: Polo Configuration"
Cohesion: 0.18
Nodes (6): Polo_Wire_Protobuf_Configuration, .clientRole, .hasClientRole, .hasEncoding, .isInitialized, .configuration

### Community 73 - "PairingSecret"
Cohesion: 0.22
Nodes (8): Data, .hexString, PairingSecret, PairingError, codeMismatch, codeNotHex, codeWrongLength, .errorDescription

### Community 74 - "PairingSecretTests"
Cohesion: 0.25
Nodes (3): PairingSecretTests, .client, .server

### Community 75 - "TVEndpointResolver"
Cohesion: 0.22
Nodes (5): TVEndpointResolver, ResolveError, .errorDescription, unresolved, Resumed

### Community 76 - "RemoteButtonView"
Cohesion: 0.20
Nodes (3): RemoteButtonView, .body, .holdGesture

### Community 78 - "Polo Pairing Protobuf: Polo Options"
Cohesion: 0.20
Nodes (6): .encoding, Polo_Wire_Protobuf_Options, .hasPreferredRole, .isInitialized, .preferredRole, .options

### Community 79 - "Polo Pairing Protobuf: Polo SecretAck"
Cohesion: 0.20
Nodes (5): .secretAck, Polo_Wire_Protobuf_SecretAck, .hasSecret, .isInitialized, .secret

### Community 80 - "Remote Screen UI"
Cohesion: 0.24
Nodes (3): RemoteView, .errorBinding, .textInput

### Community 81 - "BackgroundGrace"
Cohesion: 0.31
Nodes (3): .body, BackgroundGrace, UIKit

### Community 82 - "Wireless ADB Pairing (PairingError)"
Cohesion: 0.22
Nodes (8): PairingError, authenticationFailed, connectionClosed, .errorDescription, invalidCode, protocolMismatch, serviceNotFound, tlsExportFailed

### Community 83 - "Polo Pairing Protobuf: Polo PairingRequest (Po"
Cohesion: 0.22
Nodes (4): .pairingRequestAck, Polo_Wire_Protobuf_PairingRequestAck, .hasServerName, .serverName

### Community 84 - "Polo Pairing Protobuf: Polo Secret"
Cohesion: 0.22
Nodes (5): .secret, Polo_Wire_Protobuf_Secret, .hasSecret, .isInitialized, .secret

### Community 91 - "APK Manager ViewModel (Phase)"
Cohesion: 0.29
Nodes (6): Phase, idle, installing, loading, pairingWireless, uninstalling

### Community 102 - "internal.h (spake2_state_t)"
Cohesion: 0.50
Nodes (4): spake2_state_t, spake2_state_init, spake2_state_key_generated, spake2_state_msg_generated

## Knowledge Gaps
- **620 isolated node(s):** `.closeAction`, `.forgetAction`, `.message`, `.errorBinding`, `.okDiameter` (+615 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 939 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **25 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Remote_RemoteKeyCode` connect `Remote Protobuf: Remote KeyCode` to `Remote Protobuf: SwiftProtobuf`, `Android TV Controller`, `Remote Protobuf: Remote Direction`, `RemoteKey`, `Remote Protobuf: Int`?**
  _High betweenness centrality (0.323) - this node is a cross-community bridge._
- **What connects `.closeAction`, `.forgetAction`, `.message` to the rest of the system?**
  _620 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Remote Protobuf: Remote KeyCode` be split into smaller, more focused modules?**
  _Cohesion score 0.006493506493506494 - nodes in this community are weakly interconnected._
- **Why does `Foundation` connect `TLS Framed Socket (Foundation)` to `Android TV Controller`, `Siri App Intents`, `TLS Framed Socket`, `AdbStream`, `ADB APK Package Service`, `Remote ViewModel`, `Apps Launcher ViewModel`, `TVEvent`, `AdbMessage`, `AdbMessageTests`, `AndroidPublicKeyTests`, `Polo Pairing Protobuf: polo.pb`, `Remote Protobuf: SwiftProtobuf`, `APK Manager ViewModel`, `RemoteKey`, `MockApkManager`, `ConnectionState`, `EN/TR Localization (L10n)`, `Keychain Client Identity (RSAPublicNumbers)`, `TVControlling`, `RemoteFeature`, `PairingSecret`, `TVEndpointResolver`, `ApkManaging`, `App Constants & Timeouts`, `Touchpad Gesture Engine`, `TextFieldContext`, `Icons`?**
  _High betweenness centrality (0.265) - this node is a cross-community bridge._
- **Should `Android TV Controller` be split into smaller, more focused modules?**
  _Cohesion score 0.05225225225225225 - nodes in this community are weakly interconnected._
- **Why does `RemoteKey` connect `RemoteKey` to `Remote Protobuf: Remote KeyCode`, `Android TV Controller`, `Siri App Intents`, `DPadView`, `Remote ViewModel`, `MockTVController`, `TVControlling`, `TVEvent`, `Touchpad Screen UI`?**
  _High betweenness centrality (0.176) - this node is a cross-community bridge._
- **Should `Siri App Intents` be split into smaller, more focused modules?**
  _Cohesion score 0.05029838022165388 - nodes in this community are weakly interconnected._