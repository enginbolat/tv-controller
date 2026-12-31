# Step 2 — Android TV Remote protocol v2

Goal: the Remote screen controls the real TV (D-pad, OK, back, home, menu, volume, mute, power) and shows the real volume. Touchpad, Apps and Keyboard stay on the mock.

## Ground rules for this step
- The protocol has no official docs. The ONLY source of truth is the working Python library in `reference/androidtvremote2/`. Port its logic; do not invent message fields, ordering or hash inputs. When unsure, read the reference again.
- Log every message sent and received: direction, message type, byte count, and hex of the first 32 bytes. Use `Logger(subsystem: AppConstants.logSubsystem, category: "AndroidTVRemote")`. These logs are how we debug.
- Never accept a TV certificate blindly in the remote session: after pairing, store the TV certificate's SHA-256 fingerprint and require it on later connections.
- Do one task at a time, in order. Build after each one.

## Task 0 — (Engin) prove the TV speaks the protocol
Run the reference library's demo from Python, pair once, send a key. If this fails, stop: nothing below will work.

## Task 1 — Protobuf
Generate Swift from `reference/androidtvremote2/src/androidtvremote2/*.proto` with `protoc --swift_out=TVRemote/Core/Services/AndroidTVRemote/Generated`. Do not edit generated files.
Done when: the project builds with the generated files and the `SwiftProtobuf` package.

## Task 2 — Message framing
`MessageFraming.swift`: every message on the wire is a varint length prefix followed by the protobuf bytes. Write `encode(_ data: Data) -> Data` and a streaming decoder that accepts arbitrary chunks and returns complete messages.
Done when: unit tests pass for lengths 0, 1, 127, 128, 300, 16384, and for a message split across 3 chunks.

## Task 3 — Client identity
`ClientIdentity.swift`: load `client.p12` from the app bundle into a `SecIdentity`. Expose the client certificate and a function that returns the RSA public key modulus and exponent bytes exactly as the reference uses them.
Done when: a unit test loads the identity and the modulus is 256 bytes (2048-bit key, check leading-zero handling against the reference).

## Task 4 — Discovery
`TVDiscovery.swift`: `NWBrowser` for the Bonjour service type the reference uses. Publish found TVs (name + endpoint).
Done when: running on the phone lists the TV.

## Task 5 — Pairing
`PairingClient.swift`: TLS connection to the pairing port with the client identity, the same message sequence as the reference pairing code, and the secret hash computed exactly like the reference. Capture the TV certificate from the TLS handshake (needed for the hash and for the fingerprint).
Done when: the TV shows a code, entering it on the phone succeeds, and the TV fingerprint is saved.

## Task 6 — Pairing UI
`Features/Pairing/`: list discovered TVs, tap to start pairing, enter the code, show errors. Follow AGENTS.md theme rules; reuse existing components.

## Task 7 — Remote session
`RemoteClient.swift`: TLS connection to the remote port, handshake like the reference, key injection (short press; long press start/end for volume hold), reply to every ping, and parse volume info.
Done when: D-pad moves focus on the TV and the connection stays open for 5 minutes idle.

## Task 8 — Wire it up
`AndroidTVController.swift` implements `TVControlling`: keys and volume go to `RemoteClient`; pointer, apps and text log "not supported yet". Switch `AppDependencies` to it, keep the mock for previews.
Done when: the Remote screen works end to end on the phone.
