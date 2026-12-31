import Foundation

/// Every user-facing string in the app, automatically switching between Turkish and English
/// based on the device's preferred language.
nonisolated enum L10n {
    private static var isTurkish: Bool {
        Locale.preferredLanguages.first?.lowercased().hasPrefix("tr") == true
    }

    private static func text(_ tr: String, en: String) -> String {
        isTurkish ? tr : en
    }

    enum Remote {
        static var room: String { text("Salon", en: "Living Room") }
        static var tvName: String { text("Demo TV", en: "Demo TV") }
        static var connected: String { text("Bağlı", en: "Connected") }
        static var disconnected: String { text("Kapalı", en: "Off") }
        static var connecting: String { text("Bağlanıyor", en: "Connecting") }
        static var powerOn: String { text("TV'yi aç", en: "Turn TV on") }
        static var powerOff: String { text("TV'yi kapat", en: "Turn TV off") }
        static let ok = "OK"
        static var okAccessibility: String { text("Tamam", en: "OK") }
        static var up: String { text("Yukarı", en: "Up") }
        static var down: String { text("Aşağı", en: "Down") }
        static var left: String { text("Sol", en: "Left") }
        static var right: String { text("Sağ", en: "Right") }
        static var back: String { text("Geri", en: "Back") }
        static var home: String { text("Ana Sayfa", en: "Home") }
        static var menu: String { text("Menü", en: "Menu") }
        static var volume: String { text("Ses", en: "Volume") }
        static var muted: String { text("Sessiz", en: "Muted") }
        /// Shown until the TV reports its level; the app never guesses a volume.
        static let volumeUnknown = "—"
        static var volumeDown: String { text("Sesi azalt", en: "Volume down") }
        static var volumeUp: String { text("Sesi artır", en: "Volume up") }
        static var mute: String { text("Sessize al", en: "Mute") }
    }

    enum Modes {
        static var keys: String { text("Tuşlar", en: "Remote") }
        static let touchpad = "Touchpad"
        static var apps: String { text("Uygulamalar", en: "Apps") }
    }

    enum Touchpad {
        static var hint: String {
            text("Sürükleyerek gezin, dokunarak seç", en: "Swipe to navigate, tap to select")
        }
    }

    enum Apps {
        static var searchPlaceholder: String { text("Uygulama ara", en: "Search apps") }
        static var clearSearch: String { text("Aramayı temizle", en: "Clear search") }
        static var recents: String { text("Son kullanılanlar", en: "Recently used") }
        static var all: String { text("Tüm uygulamalar", en: "All apps") }
        static var empty: String { text("Sonuç bulunamadı", en: "No results") }
        static var browser: String { text("Tarayıcı", en: "Browser") }
        static var files: String { text("Dosyalar", en: "Files") }
        static var gallery: String { text("Galeri", en: "Gallery") }
        static var settings: String { text("Ayarlar", en: "Settings") }
        static func launch(_ name: String) -> String {
            text("\(name) uygulamasını aç", en: "Open \(name)")
        }
    }

    enum Keyboard {
        static var title: String { text("Klavye", en: "Keyboard") }
        static var tvFieldActive: String { text("TV'de yazı alanı aktif", en: "TV text field active") }
        static var placeholder: String { text("TV'ye yaz", en: "Type on TV") }
        static var send: String { text("Metni gönder", en: "Send text") }
        static var errorUnsupported: String {
            text("TV klavye girişini (IME) desteklemiyor.", en: "TV does not support keyboard input (IME).")
        }
    }

    enum Pairing {
        static var title: String { text("TV Eşleştir", en: "Pair TV") }
        static var searching: String { text("TV aranıyor…", en: "Searching for TVs…") }
        static var noTVs: String { text("Ağda TV bulunamadı", en: "No TVs found on this Wi-Fi") }
        static var codePrompt: String {
            text("TV'de görünen 6 haneli kodu gir", en: "Enter the 6-character code shown on your TV")
        }
        static let codePlaceholder = "A1B2C3"
        static var pair: String { text("Eşleştir", en: "Pair") }
        static var cancel: String { text("Vazgeç", en: "Cancel") }
        static var connecting: String { text("TV'ye bağlanılıyor…", en: "Connecting to TV…") }
        static var forget: String { text("TV'yi unut", en: "Forget TV") }
        static var keepCurrent: String { text("Vazgeç, mevcut TV'de kal", en: "Keep current TV") }
        static var changeTV: String { text("TV değiştir", en: "Switch TV") }
        static var paired: String { text("Eşleştirildi", en: "Paired") }
        static var tryDemo: String { text("Demo Modunu Dene", en: "Try Demo Mode") }
        static func pairWith(_ name: String) -> String {
            text("\(name) ile eşleştir", en: "Pair with \(name)")
        }
        static var errorCodeLength: String {
            text("Kod 6 karakter olmalı.", en: "Code must be 6 characters.")
        }
        static var errorCodeHex: String {
            text("Kod yalnızca 0-9 ve A-F karakterleri içermeli.", en: "Code may only contain 0-9 and A-F.")
        }
        static var errorCodeMismatch: String {
            text("Kod doğrulanamadı. TV'deki kodu tekrar kontrol et.", en: "Code could not be verified. Check the code on your TV.")
        }
        static var errorConnectionClosed: String {
            text("TV ile bağlantı kapandı.", en: "Connection to TV was closed.")
        }
        static var errorFingerprintMismatch: String {
            text("TV'nin sertifikası değişmiş. Güvenlik için bağlantı kesildi; yeniden eşleştir.", en: "TV certificate changed. Disconnected for security; please pair again.")
        }
        static var errorNoServerCertificate: String {
            text("TV sertifikası alınamadı.", en: "Could not read TV certificate.")
        }
        static var errorTimeout: String {
            text("TV zamanında yanıt vermedi.", en: "TV did not respond in time.")
        }
        static var errorRejected: String {
            text("TV eşleştirmeyi reddetti.", en: "TV rejected pairing.")
        }
        static var errorUnresolved: String {
            text("TV'nin ağ adresi çözümlenemedi.", en: "Could not resolve TV address on the network.")
        }
        static var errorNotPaired: String {
            text("Bu TV ile eşleştirilmemiş. Önce eşleştir.", en: "Not paired with this TV. Pair first.")
        }
        static var errorKeysUnsupported: String {
            text(
                "TV tuş göndermeyi kabul etmiyor. TV'de Ayarlar > Uygulamalar > Android TV Remote Service > Depolama > Verileri temizle adımlarını dene.",
                en: "TV does not accept key input. Try clearing storage of Android TV Remote Service in TV Settings."
            )
        }
    }

    enum Adb {
        static var errorKey: String { text("ADB anahtarı hazırlanamadı.", en: "Could not prepare ADB key.") }
        static var errorClosed: String { text("TV ile ADB bağlantısı kapandı.", en: "ADB connection closed.") }
        static var errorRejected: String {
            text("TV hata ayıklama iznini reddetti. TV'deki kutuda \"İzin ver\" demelisin.", en: "TV rejected debugging authorization. Tap Allow on the TV dialog.")
        }
        static var errorTimeout: String { text("TV ADB üzerinden yanıt vermedi.", en: "TV did not respond over ADB.") }
        static var errorStreamRefused: String { text("TV isteği reddetti.", en: "TV refused the request.") }
        static func errorUnreachable(_ reason: String?) -> String {
            let detail = reason.map { " (\($0))" } ?? ""
            return text(
                "TV'ye ADB ile ulaşılamadı\(detail). TV açık mı ve aynı ağda mı?",
                en: "Could not reach TV over ADB\(detail). Is the TV on and on the same Wi-Fi?"
            )
        }
        static func errorPushRefused(_ message: String) -> String {
            text("TV dosyayı kabul etmedi: \(message)", en: "TV refused the file: \(message)")
        }
        static func errorPushUnexpected(_ id: String) -> String {
            text("TV beklenmeyen bir yanıt verdi: \(id)", en: "Unexpected TV response: \(id)")
        }
        static func errorDeviceReported(_ reason: String) -> String {
            text("TV reddetti: \(reason)", en: "TV reported an error: \(reason)")
        }
        static func errorUnexpectedOutput(_ textValue: String) -> String {
            text("Beklenmeyen yanıt: \(textValue)", en: "Unexpected output: \(textValue)")
        }
        static func errorInvalidPackage(_ name: String) -> String {
            text("Geçersiz paket adı: \(name)", en: "Invalid package name: \(name)")
        }
        static var errorNoOutput: String { text("TV hiçbir şey söylemedi.", en: "TV returned no output.") }
        static var theFile: String { text("dosya", en: "file") }
        static func errorPushIncomplete(sent: Int, expected: Int) -> String {
            text(
                "Dosya TV'ye eksik gitti: \(sent) / \(expected) bayt. Dosya iCloud'da ise önce telefona indir.",
                en: "Incomplete transfer: \(sent) / \(expected) bytes. Download the file from iCloud first."
            )
        }
        static var awaitingAuthorization: String {
            text("TV'de çıkan \"Hata ayıklamaya izin verilsin mi?\" kutusunda İzin ver'e bas.", en: "Tap Allow on the TV's debugging authorization prompt.")
        }
        static func errorKeySize(_ bits: Int) -> String {
            text("ADB yalnızca 2048 bit RSA anahtarı kabul ediyor (\(bits) bit bulundu).", en: "ADB requires a 2048-bit RSA key (found \(bits)-bit).")
        }
        static var errorPairingNotFound: String {
            text(
                "TV'de Kablosuz Hata Ayıklama eşleştirme ekranı bulunamadı. TV'de Ayarlar > Geliştirici Seçenekleri > Kablosuz Hata Ayıklama > Eşleştirme koduyla cihaz eşleştir ekranını aç.",
                en: "Wireless Debugging pairing screen not found. Open Settings > Developer Options > Wireless Debugging > Pair device with pairing code on your TV."
            )
        }
        static var errorPairingCode: String {
            text("Eşleştirme kodu 6 haneli bir sayı olmalı.", en: "Pairing code must be a 6-digit number.")
        }
        static var errorPairingCodeWrong: String {
            text("Eşleştirme kodu doğrulanamadı. TV'deki 6 haneli kodu kontrol edip tekrar dene.", en: "Could not verify pairing code. Check the 6-digit code on your TV.")
        }
        static var errorPairingFailed: String {
            text("Kablosuz hata ayıklama eşleştirmesi tamamlanamadı.", en: "Wireless debugging pairing failed.")
        }
    }

    enum Apk {
        static var title: String { text("Uygulama Yönetimi", en: "App Manager") }
        static var pickButton: String { text("Telefondan APK Seç", en: "Install APK from Files") }
        static var pairWirelessButton: String { text("Kablosuz Hata Ayıklama Eşleştir", en: "Pair Wireless Debugging") }
        static var pairWirelessTitle: String { text("Kablosuz Hata Ayıklama", en: "Wireless Debugging") }
        static var pairWirelessPrompt: String {
            text(
                "TV'de Geliştirici Seçenekleri > Kablosuz Hata Ayıklama > Eşleştirme koduyla cihaz eşleştir ekranındaki 6 haneli kodu gir.",
                en: "Enter the 6-digit code shown under Developer Options > Wireless Debugging > Pair device with pairing code on your TV."
            )
        }
        static let pairWirelessPlaceholder = "123456"
        static var pairWirelessConfirm: String { text("Eşleştir", en: "Pair") }
        static var pairingWireless: String { text("Kablosuz hata ayıklama eşleştiriliyor…", en: "Pairing wireless debugging…") }
        static var pairedWireless: String { text("Kablosuz hata ayıklama eşleştirildi.", en: "Wireless debugging paired.") }
        static var installedSection: String { text("TV'de kurulu uygulamalar", en: "Installed apps on TV") }
        static var empty: String { text("TV'de kullanıcı tarafından kurulmuş uygulama yok.", en: "No user-installed apps on TV.") }
        static var loading: String { text("Liste alınıyor…", en: "Loading list…") }
        static var uninstall: String { text("Kaldır", en: "Uninstall") }
        static var refresh: String { text("Yenile", en: "Refresh") }
        static var cancel: String { text("Vazgeç", en: "Cancel") }

        static var installTitle: String { text("Bu APK kurulsun mu?", en: "Install this APK?") }
        static func installMessage(_ file: String) -> String {
            text(
                "\(file) televizyona kurulacak. Yalnızca kaynağına güvendiğin dosyaları kur.",
                en: "\(file) will be installed on your TV. Only install files from trusted sources."
            )
        }
        static var installConfirm: String { text("Kur", en: "Install") }

        static var uninstallTitle: String { text("Uygulama kaldırılsın mı?", en: "Uninstall app?") }
        static func uninstallMessage(_ name: String) -> String {
            text(
                "\(name) televizyondan kaldırılacak. Uygulamanın verileri de silinir.",
                en: "\(name) and its data will be removed from your TV."
            )
        }
        static var uninstallConfirm: String { text("Kaldır", en: "Uninstall") }

        static func pushing(_ percent: Int) -> String { text("Gönderiliyor… %\(percent)", en: "Uploading… \(percent)%") }
        static var installingOnTV: String { text("TV'ye kuruluyor…", en: "Installing on TV…") }
        static func removing(_ name: String) -> String { text("\(name) kaldırılıyor…", en: "Removing \(name)…") }
        static func installed(_ file: String) -> String { text("\(file) kuruldu.", en: "Installed \(file).") }
        static func uninstalled(_ name: String) -> String { text("\(name) kaldırıldı.", en: "Uninstalled \(name).") }
        static func errorNotAnApk(_ file: String) -> String { text("\(file) bir APK dosyası değil.", en: "\(file) is not an APK file.") }
        static var successTitle: String { text("Tamam", en: "Done") }
        static var close: String { text("Kapat", en: "Close") }
        static var listFailed: String {
            text(
                "TV'deki uygulama listesi alınamadı. APK kurmayı yine de deneyebilirsin.",
                en: "Could not load the installed app list. You can still pair or install an APK."
            )
        }
    }

    enum Siri {
        static var errorNoPairedTV: String {
            text(
                "Henüz eşleştirilmiş bir TV yok. Önce TvController uygulamasından TV'ni eşleştir.",
                en: "No TV is paired yet. Open TvController to pair your TV first."
            )
        }
    }

    enum Error {
        static var title: String { text("Hata", en: "Error") }
        static var dismiss: String { text("Tamam", en: "OK") }
        static var notConnected: String { text("TV bağlantısı yok.", en: "Not connected to TV.") }
        static func appNotLaunchable(_ name: String) -> String {
            text("\(name) için açılış bağlantısı tanımlı değil.", en: "No launch link is configured for \(name).")
        }
        static func volumeOutOfRange(_ value: Int) -> String {
            text(
                "Ses seviyesi \(AppConstants.minVolume)-\(AppConstants.maxVolume) aralığında olmalı (\(value) verildi).",
                en: "Volume must be between \(AppConstants.minVolume) and \(AppConstants.maxVolume) (got \(value))."
            )
        }
    }
}
