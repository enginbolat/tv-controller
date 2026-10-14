import Foundation
import OSLog

/// Installing, uninstalling and listing packages, on top of the stream layer.
@MainActor
struct AdbPackageService {
    private let connection: AdbConnection
    private let logger = Logger(subsystem: AppConstants.logSubsystem, category: AdbConstants.logCategory)

    init(connection: AdbConnection) {
        self.connection = connection
    }

    // MARK: - Listing

    /// Third-party packages, i.e. what the user installed rather than what shipped with the TV.
    func installedPackages() async throws -> [String] {
        let output = try await connection.shell("pm list packages -3")
        return output
            .split(separator: "\n")
            .compactMap { line in
                let trimmed = line.trimmingCharacters(in: .whitespaces)
                guard trimmed.hasPrefix(Self.packagePrefix) else { return nil }
                return String(trimmed.dropFirst(Self.packagePrefix.count))
            }
            .sorted()
    }

    // MARK: - Installing

    /// Pushes the APK to a staging path, installs it, and removes the staged copy.
    ///
    /// The cleanup is awaited rather than fired off, because a staged APK is as large as the
    /// one being installed and the connection usually closes right after this returns; a
    /// detached cleanup task would simply never run and the files would pile up on the TV.
    func install(
        apkAt url: URL,
        progress: @escaping (Double) -> Void = { _ in }
    ) async throws {
        let staged = "\(AdbConstants.stagingDirectory)/\(UUID().uuidString).apk"
        let output: String

        do {
            let sync = try await AdbSync.open(on: connection)
            try await sync.send(fileAt: url, to: staged, progress: progress)
            await sync.quit()
            try await verifyStaged(staged, matches: url)
            output = try await connection.shell("pm install -r \(staged)")
        } catch {
            await removeStaged(staged)
            throw error
        }

        await removeStaged(staged)
        try Self.check(output, action: "install")
        logger.info("Installed \(url.lastPathComponent, privacy: .public)")
    }

    /// A short or empty upload reaches `pm` as a file it cannot parse, and the Java error
    /// it prints says nothing about why. Comparing sizes first turns that into a clear
    /// message, and catches a truncated push before anything is installed.
    private func verifyStaged(_ path: String, matches url: URL) async throws {
        let expected = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
        let reported = try await connection.shell("stat -c %s \(path)")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let actual = Int(reported) ?? -1

        logger.info("Staged \(actual) bytes, expected \(expected)")
        guard actual == expected, expected > 0 else {
            throw PackageError.pushIncomplete(sent: actual, expected: expected)
        }
    }

    private func removeStaged(_ path: String) async {
        _ = try? await connection.shell("rm -f \(path)")
    }

    // MARK: - Uninstalling

    func uninstall(package: String) async throws {
        guard Self.isPlausiblePackageName(package) else {
            throw PackageError.invalidPackageName(package)
        }
        let output = try await connection.shell("pm uninstall \(package)")
        try Self.check(output, action: "uninstall")
        logger.info("Uninstalled \(package, privacy: .public)")
    }

    // MARK: - Parsing

    /// `pm` exits zero whether it worked or not, so the text is all there is to go on.
    ///
    /// It has three failure shapes. The documented one is `Failure [REASON]`. A malformed
    /// APK instead produces a Java stack trace tens of lines long with the real cause on an
    /// `Error:` line. Anything else falls back to the first line, so the user still gets
    /// something short rather than a wall of Java.
    static func check(_ output: String, action: String) throws {
        guard let reason = failureReason(in: output) else { return }
        throw PackageError.deviceReported(reason)
    }

    /// The short reason a command failed, or nil if it succeeded.
    static func failureReason(in output: String) -> String? {
        let text = output.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.contains("Success") { return nil }

        if let range = text.range(of: #"Failure \[([^\]]*)\]"#, options: .regularExpression) {
            return String(text[range].dropFirst("Failure [".count).dropLast())
        }
        // A stack trace: the cause is on the first `Error:` line, the rest is noise.
        if let line = text.split(separator: "\n").first(where: { $0.contains("Error:") }) {
            return redactStagingPath(in: line.trimmingCharacters(in: .whitespaces))
        }
        let first = text.split(separator: "\n").first.map(String.init) ?? text
        return redactStagingPath(in: first.isEmpty ? L10n.Adb.errorNoOutput : first)
    }

    /// The staged file is an internal detail with a UUID in it; showing it helps nobody.
    private static func redactStagingPath(in text: String) -> String {
        text.replacingOccurrences(
            of: "\(AdbConstants.stagingDirectory)/[0-9A-Fa-f-]+\\.apk",
            with: L10n.Adb.theFile,
            options: .regularExpression
        )
    }

    /// Guards the shell command, since the name reaches a command line.
    static func isPlausiblePackageName(_ name: String) -> Bool {
        !name.isEmpty
            && name.count <= 255
            && name.allSatisfy { $0.isLetter || $0.isNumber || $0 == "." || $0 == "_" }
    }

    private static let packagePrefix = "package:"

    enum PackageError: LocalizedError, Equatable {
        case pushIncomplete(sent: Int, expected: Int)
        case deviceReported(String)
        case unexpectedOutput(String)
        case invalidPackageName(String)

        var errorDescription: String? {
            switch self {
            case .pushIncomplete(let sent, let expected):
                return L10n.Adb.errorPushIncomplete(sent: sent, expected: expected)
            case .deviceReported(let reason): return L10n.Adb.errorDeviceReported(reason)
            case .unexpectedOutput(let text): return L10n.Adb.errorUnexpectedOutput(text)
            case .invalidPackageName(let name): return L10n.Adb.errorInvalidPackage(name)
            }
        }
    }
}
