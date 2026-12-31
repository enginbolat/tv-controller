import Foundation

/// Every user-facing string in the app.
nonisolated enum L10n {
    enum Remote {
        static let room = "Salon"
        static let tvName = "Next TV"
        static let connected = "Bağlı"
        static let disconnected = "Kapalı"
        static let connecting = "Bağlanıyor"
        static let powerOn = "TV'yi aç"
        static let powerOff = "TV'yi kapat"
        static let ok = "OK"
        static let okAccessibility = "Tamam"
        static let up = "Yukarı"
        static let down = "Aşağı"
        static let left = "Sol"
        static let right = "Sağ"
        static let back = "Geri"
        static let home = "Ana Sayfa"
        static let menu = "Menü"
        static let volume = "Ses"
        static let muted = "Sessiz"
        /// Shown until the TV reports its level; the app never guesses a volume.
        static let volumeUnknown = "—"
        static let volumeDown = "Sesi azalt"
        static let volumeUp = "Sesi artır"
        static let mute = "Sessize al"
    }

    enum Modes {
        static let keys = "Tuşlar"
        static let touchpad = "Touchpad"
        static let apps = "Uygulamalar"
    }

    enum Touchpad {
        static let hint = "Sürükleyerek gezin, dokunarak seç"
    }

    enum Apps {
        static let searchPlaceholder = "Uygulama ara"
        static let clearSearch = "Aramayı temizle"
        static let recents = "Son kullanılanlar"
        static let all = "Tüm uygulamalar"
        static let empty = "Sonuç bulunamadı"
        static func launch(_ name: String) -> String { "\(name) uygulamasını aç" }
    }

    enum Keyboard {
        static let title = "Klavye"
        static let tvFieldActive = "TV'de yazı alanı aktif"
        static let placeholder = "TV'ye yaz"
        static let send = "Metni gönder"
        static let errorUnsupported = "TV klavye girişini (IME) desteklemiyor."
    }

    enum Pairing {
        static let title = "TV Eşleştir"
        static let searching = "TV aranıyor…"
        static let noTVs = "Ağda TV bulunamadı"
        static let codePrompt = "TV'de görünen 6 haneli kodu gir"
        static let codePlaceholder = "A1B2C3"
        static let pair = "Eşleştir"
        static let cancel = "Vazgeç"
        static let connecting = "TV'ye bağlanılıyor…"
        static let forget = "TV'yi unut"
        static let keepCurrent = "Vazgeç, mevcut TV'de kal"
        static let changeTV = "TV değiştir"
        static let paired = "Eşleştirildi"
        static func pairWith(_ name: String) -> String { "\(name) ile eşleştir" }
        static let errorCodeLength = "Kod 6 karakter olmalı."
        static let errorCodeHex = "Kod yalnızca 0-9 ve A-F karakterleri içermeli."
        static let errorCodeMismatch = "Kod doğrulanamadı. TV'deki kodu tekrar kontrol et."
        static let errorConnectionClosed = "TV ile bağlantı kapandı."
        static let errorFingerprintMismatch = "TV'nin sertifikası değişmiş. Güvenlik için bağlantı kesildi; yeniden eşleştir."
        static let errorNoServerCertificate = "TV sertifikası alınamadı."
        static let errorTimeout = "TV zamanında yanıt vermedi."
        static let errorRejected = "TV eşleştirmeyi reddetti."
        static let errorUnresolved = "TV'nin ağ adresi çözümlenemedi."
        static let errorNotPaired = "Bu TV ile eşleştirilmemiş. Önce eşleştir."
        static let errorKeysUnsupported = "TV tuş göndermeyi kabul etmiyor. TV'de Ayarlar > Uygulamalar > Android TV Remote Service > Depolama > Verileri temizle adımlarını dene."
    }

    enum Adb {
        static let errorKey = "ADB anahtarı hazırlanamadı."
        static let errorClosed = "TV ile ADB bağlantısı kapandı."
        static let errorRejected = "TV hata ayıklama iznini reddetti. TV'deki kutuda \"İzin ver\" demelisin."
        static let errorTimeout = "TV ADB üzerinden yanıt vermedi."
        static let errorStreamRefused = "TV isteği reddetti."
        static func errorUnreachable(_ reason: String?) -> String {
            let detail = reason.map { " (\($0))" } ?? ""
            return "TV'ye ADB ile ulaşılamadı\(detail). TV açık mı ve aynı ağda mı?"
        }
        static func errorPushRefused(_ message: String) -> String { "TV dosyayı kabul etmedi: \(message)" }
        static func errorPushUnexpected(_ id: String) -> String { "TV beklenmeyen bir yanıt verdi: \(id)" }
        static func errorDeviceReported(_ reason: String) -> String { "TV reddetti: \(reason)" }
        static func errorUnexpectedOutput(_ text: String) -> String { "Beklenmeyen yanıt: \(text)" }
        static func errorInvalidPackage(_ name: String) -> String { "Geçersiz paket adı: \(name)" }
        static let errorNoOutput = "TV hiçbir şey söylemedi."
        static let theFile = "dosya"
        static func errorPushIncomplete(sent: Int, expected: Int) -> String {
            "Dosya TV'ye eksik gitti: \(sent) / \(expected) bayt. Dosya iCloud'da ise önce telefona indir."
        }
        static let awaitingAuthorization = "TV'de çıkan \"Hata ayıklamaya izin verilsin mi?\" kutusunda İzin ver'e bas."
        static func errorKeySize(_ bits: Int) -> String {
            "ADB yalnızca 2048 bit RSA anahtarı kabul ediyor (\(bits) bit bulundu)."
        }
        static let errorPairingNotFound = "TV'de Kablosuz Hata Ayıklama eşleştirme ekranı bulunamadı. TV'de Ayarlar > Geliştirici Seçenekleri > Kablosuz Hata Ayıklama > Eşleştirme koduyla cihaz eşleştir ekranını aç."
        static let errorPairingCode = "Eşleştirme kodu 6 haneli bir sayı olmalı."
        static let errorPairingCodeWrong = "Eşleştirme kodu doğrulanamadı. TV'deki 6 haneli kodu kontrol edip tekrar dene."
        static let errorPairingFailed = "Kablosuz hata ayıklama eşleştirmesi tamamlanamadı."
    }

    enum Apk {
        static let title = "Uygulama Yönetimi"
        static let pickButton = "Telefondan APK Seç"
        static let pairWirelessButton = "Kablosuz Hata Ayıklama Eşleştir"
        static let pairWirelessTitle = "Kablosuz Hata Ayıklama"
        static let pairWirelessPrompt = "TV'de Geliştirici Seçenekleri > Kablosuz Hata Ayıklama > Eşleştirme koduyla cihaz eşleştir ekranındaki 6 haneli kodu gir."
        static let pairWirelessPlaceholder = "123456"
        static let pairWirelessConfirm = "Eşleştir"
        static let pairingWireless = "Kablosuz hata ayıklama eşleştiriliyor…"
        static let pairedWireless = "Kablosuz hata ayıklama eşleştirildi."
        static let installedSection = "TV'de kurulu uygulamalar"
        static let empty = "TV'de kullanıcı tarafından kurulmuş uygulama yok."
        static let loading = "Liste alınıyor…"
        static let uninstall = "Kaldır"
        static let refresh = "Yenile"
        static let cancel = "Vazgeç"

        static let installTitle = "Bu APK kurulsun mu?"
        static func installMessage(_ file: String) -> String {
            "\(file) televizyona kurulacak. Yalnızca kaynağına güvendiğin dosyaları kur."
        }
        static let installConfirm = "Kur"

        static let uninstallTitle = "Uygulama kaldırılsın mı?"
        static func uninstallMessage(_ name: String) -> String {
            "\(name) televizyondan kaldırılacak. Uygulamanın verileri de silinir."
        }
        static let uninstallConfirm = "Kaldır"

        static func pushing(_ percent: Int) -> String { "Gönderiliyor… %\(percent)" }
        static let installingOnTV = "TV'ye kuruluyor…"
        static func removing(_ name: String) -> String { "\(name) kaldırılıyor…" }
        static func installed(_ file: String) -> String { "\(file) kuruldu." }
        static func uninstalled(_ name: String) -> String { "\(name) kaldırıldı." }
        static func errorNotAnApk(_ file: String) -> String { "\(file) bir APK dosyası değil." }
        static let successTitle = "Tamam"
        static let close = "Kapat"
        static let listFailed = "TV'deki uygulama listesi alınamadı. APK kurmayı yine de deneyebilirsin."
    }

    enum Siri {
        static let errorNoPairedTV = "No TV is paired yet. Open TvController to pair your TV first."
    }

    enum Error {
        static let title = "Hata"
        static let dismiss = "Tamam"
        static let notConnected = "TV bağlantısı yok."
        static func appNotLaunchable(_ name: String) -> String {
            "\(name) için açılış bağlantısı tanımlı değil."
        }
        static func volumeOutOfRange(_ value: Int) -> String {
            "Ses seviyesi \(AppConstants.minVolume)-\(AppConstants.maxVolume) aralığında olmalı (\(value) verildi)."
        }
    }
}
