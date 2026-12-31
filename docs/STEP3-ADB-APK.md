# Step 3 — Install and uninstall APKs over ADB

> [!NOTE]
> **Open-Source (`Debug`) build only.** This feature is excluded from App Store `Release` builds (`APP_STORE_BUILD`) to comply with App Store Review Guidelines and Export Compliance. See [`README.md`](../README.md#app-store-vs-open-source-build) for details.

Goal: pick an `.apk` on the phone and install it on the TV, and uninstall an
app that is already there. The remote, touchpad, apps and keyboard screens are
untouched by this work.

## Why this cannot reuse Step 2

The Android TV Remote v2 protocol has no notion of packages. `remotemessage.proto`
carries no install or uninstall message; `package_name` appears only in the voice
and device-info messages, and `RemoteAppLinkLaunchRequest` merely opens an app that
is already installed. Installing requires ADB, which is a different protocol on a
different port with different authentication. Nothing from
`Core/Services/AndroidTVRemote/` is reused except the project's own conventions.

## Ground rules for this step

- `TVControlling` is the remote-control contract and does not grow an install
  method. APK work gets its own protocol, `ApkManaging`, and its own mock.
- Everything lives under `Core/Services/ADB/` and `Features/Apk/`. Nothing in
  `Core/Services/AndroidTVRemote/` is edited.
- Log every ADB packet: direction, command, arg0, arg1, payload length, and the
  hex of the first 32 bytes. `Logger(subsystem: AppConstants.logSubsystem, category: "ADB")`.
- The APK is pushed in chunks. Never read a whole APK into memory; they run to
  hundreds of megabytes.
- Installing software on a device is destructive and hard to undo. Every install
  and every uninstall is confirmed by the user first, naming the package.
- Do one task at a time, in order. Build after each one.

## Task 0 — prove the TV accepts ADB — done

The TV used for development (a 4K Android TV, Android 14, API 34) offers only
Android 11+ wireless debugging: `_adb-tls-connect._tcp` is advertised over mDNS
and port 5555 refuses connections. Talking to that directly would mean
implementing SPAKE2, which is not worth it.

Classic ADB can be switched on instead, and that is the path this plan takes:

```sh
adb pair <TV_IP>:<pairing port> <code>   # once; the pairing screen shows both
adb connect <TV_IP>:<port from `adb mdns services`>
adb tcpip 5555                           # adbd restarts listening on 5555
```

Verified afterwards over plain 5555: `pm` and `cmd` are both present,
`/data/local/tmp` is writable, and `pm list packages -3` returns nine
third-party packages.

`adb tcpip` does not survive a reboot, so step three has to be repeated after
the TV restarts. Pairing itself is remembered.

The phone generates its own key, so the TV will not recognise it and will show
the "Allow debugging?" dialog the first time the app connects. Task 3 treats
that as a state the UI reports.

## Task 1 — Packet layer

`AdbMessage.swift`: the 24-byte header (command, arg0, arg1, data_length,
data_checksum, magic = command XOR 0xFFFFFFFF), all little-endian, plus the
payload. Write an encoder and a streaming decoder that accepts arbitrary chunks,
exactly as `MessageFramingDecoder` does for the remote protocol.

The checksum is a plain sum of the payload bytes, not a CRC despite the field
name. Modern `adbd` ignores it; send it correct, do not enforce it on receive.

Done when: unit tests cover a round trip for empty, small and maximum payloads,
a packet split across three chunks including mid-header, a rejected bad magic,
and the checksum of a known payload.

## Task 2 — Client key

`AdbKey.swift`: an RSA 2048 key kept in the Keychain, generated on first use.
Two things are needed from it:

- a signature over the 20-byte AUTH token, PKCS#1 v1.5 with the SHA-1 DigestInfo
  prefix, which is what `SecKeyCreateSignature` with
  `.rsaSignatureDigestPKCS1v15SHA1` produces;
- the public key in Android's own format, which is not DER: a packed little-endian
  struct of `modulus_size_words = 64`, `n0inv`, `rr[64]`, `n[64]`, `exponent`,
  base64-encoded and followed by a space, a user@host label and a NUL.

`n0inv` is `-n⁻¹ mod 2³²` and needs only 32-bit arithmetic. `rr` is `2⁴⁰⁹⁶ mod n`
and needs a modular reduction over 2048-bit values; shift-and-subtract is fine,
it runs once.

Done when: tests pin `n0inv` and `rr` for a fixed modulus against values computed
independently, and a signature verifies against the public key.

## Task 3 — Connect and authenticate

`AdbConnection.swift`: TCP to port 5555, send `CNXN` with version 0x01000001,
max payload 256 KiB and the `host::features=` banner. Answer `AUTH TOKEN` with
`AUTH SIGNATURE`; if the TV asks again, send `AUTH RSAPUBLICKEY`, which makes it
show the authorisation dialog. Treat that dialog as a first-class state: the UI
has to tell the user to look at the TV and accept.

Done when: connecting to the TV reaches `CNXN` from the device and the banner is
logged, and a second connection authenticates without a dialog.

## Task 4 — Streams

ADB multiplexes: `OPEN` a service with a local id, the device replies `OKAY` with
its remote id, then `WRTE` both ways, each acknowledged by `OKAY`, ending in `CLSE`.
Wrap one stream as an `AsyncSequence` of `Data`.

Done when: `shell:echo hello` returns "hello" and the stream closes cleanly, and
two concurrent streams do not interleave their payloads.

## Task 5 — Pushing a file

`AdbSync.swift`: open the `sync:` service, then `SEND` with "path,mode", `DATA`
chunks of at most 64 KiB read lazily off disk, `DONE` with an mtime, and expect
`OKAY`. Report progress as a fraction.

Done when: a file pushed to `/data/local/tmp/` matches the local one by size and
SHA-256, verified over `shell:sha256sum`, and progress reaches 1.0.

## Task 6 — Packages

`AdbPackageService.swift` on top of the stream layer:

- list third-party packages with `shell:pm list packages -3`;
- install by pushing to `/data/local/tmp/<uuid>.apk`, running
  `shell:pm install -r <path>`, then deleting the staged file whether or not the
  install succeeded;
- uninstall with `shell:pm uninstall <package>`.

`pm` reports failures as `Failure [REASON]` on stdout with a zero exit status, so
parse the output rather than trusting the exit code.

Done when: a known APK installs, appears in the list, and uninstalls again, and a
deliberately corrupt APK surfaces the TV's own failure reason.

## Task 7 — Contract and mock

`ApkManaging.swift` with `installedPackages()`, `install(_:progress:)` and
`uninstall(_:)`, plus `MockApkManager` that returns sample packages and fake
progress so previews work without a TV. Mirrors how `TVControlling` and
`MockTVController` are arranged.

## Task 8 — UI

`Features/Apk/`: a screen listing installed packages with an uninstall action,
and a file importer for the APK. `.apk` has no registered uniform type, so
declare one from the filename extension. Show push progress, the install result,
and the "accept the dialog on your TV" state from Task 3. Confirm before both
installing and uninstalling. Theme, `L10n` and `Icons` rules from AGENTS.md apply.

## Task 9 — Wire it up

Add the ADB service to `AppDependencies` next to the TV controller, keeping the
mock for previews, and reach the new screen from the existing navigation.
