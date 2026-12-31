import Foundation

nonisolated enum AppConstants {
    // Volume
    static let minVolume = 0
    static let maxVolume = 100
    static let defaultVolume = 24
    static let volumeStep = 1

    // Networking
    static let timeoutInSeconds = 30
    static let retryAttempts = 3
    static let logSubsystem = "dev.enginbolat.TvController"
    static let remotePort: UInt16 = 6466
    static let pairingPort: UInt16 = 6467
    static let bonjourServiceType = "_androidtvremote2._tcp"
    static let keychainService = "dev.enginbolat.TvController.tv-fingerprints"
    static let clientIdentityLabel = "dev.enginbolat.TvController.client-identity"
    static let clientIdentityKeyTag = "dev.enginbolat.TvController.client-identity-key"
    /// Name of the TV this install is paired with. The fingerprint itself lives in the
    /// keychain; this is only which TV to look for.
    static let pairedTVNameKey = "pairedTVName"
    /// Prefix for the last address a TV answered on, per TV name. Remembered across
    /// launches because a TV in standby may stop advertising over Bonjour while still
    /// listening, and that is exactly when we need to reach it to switch it on.
    static let lastKnownHostKeyPrefix = "lastKnownHost."
    /// Name shown on the TV while pairing. Must match the client certificate's common name.
    static let clientName = "TvController"
    /// The reference sends this as the pairing service name.
    static let pairingServiceName = "atvremote"
    /// Every pairing step is answered by the device itself, so this never waits on a human.
    static let pairingTimeout: Duration = .seconds(10)
    static let pairingProtocolVersion: UInt32 = 2
    /// The TV shows a 6 symbol hexadecimal code.
    static let pairingCodeSymbolLength: UInt32 = 6
    /// The only characters the pairing code field accepts; anything else is a typo.
    static let pairingCodeAlphabet = "0123456789ABCDEF"
    /// Name iOS shows for the grace period that keeps a session alive across a quick
    /// switch to another app.
    static let backgroundTaskName = "TVRemoteSession"
    /// How long to wait for the paired TV to show up in Bonjour results.
    static let discoveryTimeout: Duration = .seconds(10)
    static let discoveryPollInterval: Duration = .milliseconds(250)
    /// Ceiling on the key presses one volume change may send, so a bad target cannot
    /// turn into a flood of presses.
    static let maxVolumeSteps = 10
    /// How long to wait for the TV's `remote_start` before giving up on a session.
    static let remoteStartTimeout: Duration = .seconds(10)
    /// The TV pings every 5 seconds when idle and drops a connection after 3 unanswered
    /// pings, so silence for this long means the session is already dead.
    /// (`reference/androidtvremote2/src/androidtvremote2/remote.py`: `_async_idle_disconnect`)
    static let remoteIdleTimeout: Duration = .seconds(16)
    /// Device info the client reports in `remote_configure`. The two unknown values are
    /// what the reference sends; the protocol has no documentation for them.
    static let remoteAppVersion = "1.0.0"
    static let remoteDeviceInfoUnknown1: Int32 = 1
    static let remoteDeviceInfoUnknown2 = "1"
    /// Guard against a corrupt length prefix claiming an absurd message size.
    static let maxMessageLength = 1 << 20
    /// Bytes of each message logged as hex.
    static let logHexPrefixLength = 32
    /// Reading the package list has to give up rather than leave the screen waiting.
    static let packageListTimeout: Duration = .seconds(25)

    // Behaviour
    static let recentHistoryLimit = 4
    static let mockLatency: Duration = .milliseconds(80)
    static let modeChangeAnimationDuration: TimeInterval = 0.22
    static let cursorReturnAnimationDuration: TimeInterval = 0.2
    /// Drag distance under which a touchpad gesture counts as a tap, in points.
    static let touchpadTapSlop: CGFloat = 6
    /// Drag travel that produces one D-pad press. The protocol has no pointer, so the
    /// touchpad steps focus instead of moving a cursor.
    static let touchpadSwipeStep: CGFloat = 44
    /// Lines allowed for an app tile caption.
    static let appNameLineLimit = 1
    /// Hold duration before a remote key transitions from a short tap into a continuous press.
    static let longPressDelay: Duration = .milliseconds(300)
    /// Brief pause after a Siri background command so the TLS frame flushes before closing.
    static let siriFlushDelay: Duration = .milliseconds(150)
}
