# Privacy Policy — TvController

**Last updated:** December 31, 2026

TvController is a local-network remote control app for Android TV and Google TV devices. Your privacy is respected by design:

## Data Collection
TvController **does not collect, store, transmit, or share** any personal data, analytics, diagnostics, or usage metrics. There are no third-party SDKs, no advertisements, no trackers, and no remote servers.

## Local Network Access
TvController uses iOS Local Network permissions solely to discover and communicate with Android TV / Google TV devices on your home Wi-Fi network (via Bonjour and TLS). All communication stays strictly between your iPhone and your TV on your local network.

## On-Device Storage
- **iOS Keychain:** Stores your device's locally generated TLS client certificate and your paired TV's certificate fingerprint so connections stay encrypted and verified.
- **UserDefaults:** Stores only the name and last known local IP address of your paired TV so the app can reconnect quickly.

This data never leaves your device and is deleted when you forget the TV or uninstall the app.

## Contact
For questions or support, please open an issue at:  
https://github.com/enginbolat/tv-controller/issues
