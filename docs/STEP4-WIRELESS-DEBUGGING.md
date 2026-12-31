# Step 4 — Pair over wireless debugging, without a computer

> [!NOTE]
> **Open-Source (`Debug`) build only.** Wireless ADB pairing and vendored BoringSSL SPAKE25519 are compiled out of App Store `Release` builds (`APP_STORE_BUILD`) so the App Store binary ships with zero custom cryptography and only standard Apple OS TLS. See [`README.md`](../README.md#app-store-vs-open-source-build) for details.

Goal: the phone pairs with the TV by itself. Today a Mac has to run `adb pair`
once and `adb tcpip 5555` after every TV restart, which makes the APK feature
useless to anyone who does not own the development machine.

## Why the cheap routes are closed

Measured on the development TV, not assumed:

- Port 5555 is not open by default. The TV offers only Android 11+ wireless
  debugging, advertised as `_adb-tls-connect._tcp`.
- `adb tcpip 5555` opens it, but does not survive a restart.
- Making it survive is blocked. Both `setprop persist.adb.tcp.port 5555` and
  `setprop service.adb.tcp.port 5555` fail from the shell user: "Failed to set
  property". Only `adb tcpip` itself may set it.
- `adb_enabled` and `adb_wifi_enabled` are already 1, so there is no setting
  left to flip.

So the only way to drop the computer is to speak wireless debugging.

## What that replaces, and what it keeps

Pairing happens once; afterwards the TV accepts a TLS connection on the port
it advertises, and port 5555 stops mattering entirely, which also retires the
restart problem.

Everything above the connection survives: the packet layer, stream
multiplexing, the sync service and the package commands all run unchanged over
TLS instead of plain TCP. Only `AdbConnection`'s connect-and-authenticate step
is replaced.

## The dependency this needs, and the rule it breaks

From `packages/modules/adb/pairing_auth/pairing_auth.cpp`: the exchange is
SPAKE2 over Curve25519 with the identities `"adb pair client"` and
`"adb pair server"`, followed by AES-128-GCM for the messages that carry the
public keys.

This is BoringSSL's own SPAKE2, not the one in the RFC draft. It has its own
embedded M and N tables and its own key derivation, so it cannot be written
from a specification — it can only be matched against that implementation.
CryptoKit does not help: it exposes X25519 key agreement and Ed25519
signatures, not the group arithmetic SPAKE2 needs.

**Decision (Engin, agreed):** vendor BoringSSL's `spake25519.c` and
`curve25519.c` rather than porting roughly two thousand lines of curve
arithmetic to Swift with no test vectors to check against.

This is an agreed exception to two rules in AGENTS.md, which still read as
written and should be updated when this step starts:

- "No third-party packages, except Apple's `SwiftProtobuf`." BoringSSL's two
  files are ISC licensed and are compiled into the app, not fetched as a
  package.
- "Never edit `project.pbxproj`." A C target and a bridging header cannot be
  added any other way.

## Tasks

### Task 1 — Vendor the C

Add `spake25519.c`, `curve25519.c` and their headers under a C target, keep
their licence headers intact, and expose `SPAKE2_CTX` to Swift through a
bridging header. Do not edit the vendored sources.

Done when: the project builds for device and simulator, and a Swift test
drives a SPAKE2 exchange between two local contexts and agrees on a key.

### Task 2 — Pairing transport

The pairing port is advertised as `_adb-tls-pairing._tcp`, and only while the
TV is showing its pairing screen. Connect with TLS, then exchange the pairing
packets: a header of version, type and payload length, then the SPAKE2
messages, then an AES-128-GCM encrypted exchange of peer info.

Read the framing from `pairing_connection.cpp` rather than guessing it.

Done when: the TV's pairing dialog accepts the six digit code from the phone
and reports success.

### Task 3 — Connect with the paired identity

Connect to `_adb-tls-connect._tcp` over TLS presenting the key the pairing
established, then hand the socket to the existing packet layer.

Done when: the package list loads with no computer involved and no port 5555.

### Task 4 — Retire the workaround

Remove the `adb tcpip 5555` instructions and the plain-TCP connect path once
the TLS path has worked for a while, and update AGENTS.md for the exception
above.

## Until then

The APK screen only works on a TV that someone has already run `adb tcpip
5555` against, and only until that TV restarts. It reports that it cannot
reach the TV, which is accurate but cannot be acted on from the phone.
