# TvController

A native iOS remote control, keyboard, and wireless APK manager for **Android TV / Google TV** on your local network — built with SwiftUI, `Network.framework`, `AppIntents`, and zero third-party packages except Apple's `SwiftProtobuf`.

![Platform](https://img.shields.io/badge/platform-iOS%2017%2B-black?logo=apple)
![Swift](https://img.shields.io/badge/Swift-5%2B%20%7C%20SwiftUI-orange?logo=swift)
![Protocol](https://img.shields.io/badge/Android%20TV-Remote%20v2%20%2B%20ADB%20TLS-3DDC84?logo=android)
![License](https://img.shields.io/badge/license-MIT-blue)

<p>
  <a href="https://apps.apple.com/app/id6854810927">
    <img src="https://tools.applemediaservices.com/api/badges/download-on-the-app-store/black/en-us?size=250x83" alt="Download on the App Store" height="44">
  </a>
</p>

> **App Store vs. Open-Source Build:** The App Store edition includes the full Remote, Touchpad, TV Keyboard, App Launcher, Demo Mode, and Siri Shortcuts. The **Wireless ADB / APK Manager** is excluded from App Store releases (`APP_STORE_BUILD`) and is available only when building from source — [see why below](#app-store-vs-open-source-build).

---

## Features

- **Native Android TV Remote v2**
  - Automatic Bonjour (`_androidtvremote2._tcp`) discovery on the local network.
  - 6-digit hexadecimal PIN pairing with SHA-256 certificate pinning stored in the iOS Keychain.
  - Automatic per-device RSA-2048 X.509v3 client identity generated in the Keychain on first launch.
  - Background grace period and automatic reconnection using remembered IP addresses (even when the TV is in standby).
- **Full Remote Controls**
  - D-Pad, OK, Back, Home, Menu, Power toggle, Volume +/-, Mute, and live TV volume readout.
  - **Long-press support** (`START_LONG` / `END_LONG`) on volume and directional keys for smooth continuous scrolling and volume ramping.
  - **Foreground app awareness** showing the currently active TV app in the header.
  - **Touchpad mode** translating swipes and taps into responsive D-Pad navigation.
- **TV Keyboard (IME)**
  - Sends text directly into Android TV text fields via `remote_ime_batch_edit`.
  - Tracks TV text-field focus state (`remote_ime_show_request`) and highlights when an input field is active on the TV.
- **App Launcher**
  - Quick launch for YouTube, Netflix, Prime Video, Disney+, Spotify, YouTube Music, and Play Store via Android TV deep links, with search and recents.
- **Computer-Free Wireless APK Manager (ADB over TLS — Open-Source Build Only)**
  - Native Android 11+ Wireless Debugging pairing (`_adb-tls-pairing._tcp`) directly from iPhone using TLS 1.3, RFC 5705 exported keying material, vendored BoringSSL **SPAKE25519**, and AES-128-GCM.
  - Automatic TLS connection (`_adb-tls-connect._tcp`) with plain-TCP port `5555` fallback.
  - List user-installed packages, push & install `.apk` files directly from iOS Files with progress tracking, and uninstall apps.
- **Siri & Shortcuts (`AppIntents`)**
  - Control your TV hands-free even when the app is closed: turn TV on/off, adjust volume, mute, open TV apps, send remote keys, or type text on the TV.

---

## App Store vs. Open-Source Build

| Feature | App Store (`Release`) | Build from Source (`Debug`) |
| --- | :---: | :---: |
| Android TV Remote v2 (Discovery, Pairing, Keychain Pinning) | ✅ | ✅ |
| Remote Controls, Long-Press, Foreground App, Touchpad | ✅ | ✅ |
| TV Keyboard (IME) & Focus Detection | ✅ | ✅ |
| Quick App Launcher & Search | ✅ | ✅ |
| Siri & Apple Shortcuts (`AppIntents`) | ✅ | ✅ |
| Offline Demo Mode | ✅ | ✅ |
| Wireless ADB Pairing & APK Install / Uninstall | ❌ | ✅ |

### Why APK installation is not included in the App Store version

1. **App Store Review Guidelines (Developer Protocols & Sideloading):** Apple's App Store Review process restricts apps that expose third-party app sideloading (`.apk` installation) or private developer debugging protocols (ADB) to end users.
2. **Export Compliance (Custom Cryptography):** Android 11+ Wireless Debugging pairing requires BoringSSL's SPAKE25519 / Curve25519 implementation (`spake25519.c`, `curve25519.c`). Compiling the App Store `Release` configuration with `APP_STORE_BUILD` strips the entire ADB + BoringSSL stack at compile/link time (`DEAD_CODE_STRIPPING = YES`) and uses [`Config/Info-AppStore.plist`](Config/Info-AppStore.plist) so the App Store binary uses **only standard Apple OS TLS** (`ITSAppUsesNonExemptEncryption = false`).
3. **Want the full Wireless APK Manager?** Clone this repo and run the **Debug** configuration from Xcode on your iPhone — the full ADB over TLS stack and APK Manager are enabled automatically.

---

## Requirements

- **Xcode 16+** (Swift 5 / SwiftUI, iOS 17+ SDK)
- **iPhone** running **iOS 17+** on the same Wi-Fi network as your Android TV / Google TV
- An **Android TV / Google TV** device with *Android TV Remote Service* enabled (built-in on Android TV devices)

---

## Getting Started

### 1. Clone the repository

```bash
git clone https://github.com/enginbolat/tv-controller.git
cd tv-controller
```

### 2. Configure signing in Xcode

1. Open `TvController.xcodeproj` in Xcode.
2. Select the **TvController** target → **Signing & Capabilities**.
3. Choose your **Team** and set a unique **Bundle Identifier** (e.g. `com.yourname.TvController`).
4. Build and run on your iPhone (`⌘R`).

> **Local Network Permission:** On first launch, allow Local Network access so iOS can discover your TV via Bonjour (`_androidtvremote2._tcp`, `_adb-tls-pairing._tcp`, `_adb-tls-connect._tcp`).

### 3. (Optional) Generate a local `client.p12` certificate

By default, TvController automatically generates a unique 2048-bit RSA keypair and self-signed X.509v3 certificate in the iOS Keychain on first launch — **no manual certificate setup is required to run the app**.

If you want to run `ClientIdentityTests` or test the legacy bundled PKCS#12 path, generate a local (git-ignored) `client.p12` with the included script:

```bash
./scripts/generate-cert.sh
```

This creates `TvController/Resources/client.p12` (matching `ClientIdentity.passphrase = "tvcontroller"` and `CN = TvController`). See [`docs/CERTIFICATE.md`](docs/CERTIFICATE.md) for details.

---

## Wireless ADB Setup (No Computer Required)

To install or uninstall `.apk` files directly from your iPhone:

1. On your Android TV, enable **Developer Options** (*Settings → System → About → tap Build 7 times*).
2. Go to **Settings → System → Developer Options → Wireless Debugging** and turn it **On**.
3. Select **Pair device with pairing code** to display the 6-digit pairing code.
4. In TvController, open **Apps → APK Manager**, tap **Pair Wireless Debugging**, and enter the 6-digit code.
5. Once paired, TvController automatically discovers `_adb-tls-connect._tcp` and connects over TLS — even after TV restarts.

---

## Siri & Shortcuts

TvController registers App Shortcuts via `AppIntents`. After running the app once and pairing your TV, you can say:

- *"Hey Siri, turn on the TV with TvController"*
- *"Hey Siri, turn off the TV with TvController"*
- *"Hey Siri, turn up TV volume with TvController"*
- *"Hey Siri, mute the TV with TvController"*
- *"Hey Siri, open YouTube on TV with TvController"*
- *"Hey Siri, type on TV with TvController"*

> **Tip:** To trigger commands without saying *"with TvController"*, create a personal Shortcut in the iOS **Shortcuts** app wrapping any TvController action under your preferred phrase.

---

## Architecture

TvController follows a strict protocol-oriented **MVVM** architecture:

```text
TvController/
├── App/                      # Entry point, dependency container, root navigation
├── Components/               # Reusable SwiftUI controls (DPad, RemoteButton, ModeSwitcher, ...)
├── Core/
│   ├── Constants/            # AppConstants, L10n, Icons (zero magic values in views)
│   ├── Theme/                # Design tokens (colors, typography, spacing, radii)
│   └── Services/
│       ├── AndroidTVRemote/  # TLS framing, Polo pairing, RemoteClient, Keychain X.509 generator
│       ├── ADB/              # ADB protocol, Sync push, Package service, TLS pairing + BoringSSL SPAKE25519
│       └── Siri/             # AppIntents, AppShortcutsProvider, background TV executor
├── Features/                 # Pairing, Remote, Touchpad, Apps, Apk (View + @Observable ViewModel)
└── Models/                   # Shared domain contract (RemoteKey, TVEvent, TVApp, ...)
scripts/
└── generate-cert.sh          # Optional local PKCS#12 generator for tests
docs/                         # Protocol & implementation notes
```

### Protocol & Security Highlights

- **Certificate Pinning:** During pairing, the TV's TLS certificate SHA-256 fingerprint is saved to the Keychain and verified on every subsequent remote session.
- **Pure-Swift X.509v3 DER Encoder:** [`SelfSignedCertificate.swift`](TvController/Core/Services/AndroidTVRemote/SelfSignedCertificate.swift) generates compliant RSA-2048 self-signed certificates using Apple's Security framework without OpenSSL.
- **Vendored BoringSSL SPAKE25519:** Unmodified BoringSSL `spake25519.c` and `curve25519.c` backed by Apple CommonCrypto (`CC_SHA512`) and `SecRandomCopyBytes`, matching AOSP's `pairing_auth.cpp` byte-for-byte.

---

## Contributing

Contributions, bug reports, and protocol improvements are welcome!

1. Fork the repository and create a feature branch.
2. Keep views free of magic numbers/strings (use `Theme.*`, `L10n.*`, `Icons.*`, `AppConstants.*`).
3. Verify your changes build cleanly for iOS Simulator and iOS Device before opening a PR.

---

## License

This project is licensed under the **MIT License** — see [`LICENSE`](LICENSE) for details.  
Third-party attributions and licenses are listed in [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
