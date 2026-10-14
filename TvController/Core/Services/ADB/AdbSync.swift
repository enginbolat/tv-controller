import Foundation

/// The `sync:` service, which is how files move over ADB.
///
/// Inside the stream it speaks its own framing: an 8-byte header of a four character ASCII
/// id plus a little-endian UInt32, followed by that many bytes where the id calls for them.
/// Pushing is `SEND` with "path,mode", then `DATA` chunks, then `DONE` carrying the mtime;
/// the device answers `OKAY` or `FAIL` with a message.
@MainActor
struct AdbSync {
    private let stream: AdbStream
    private let reader: AdbStreamReader

    init(stream: AdbStream) {
        self.stream = stream
        self.reader = AdbStreamReader(stream: stream)
    }

    static func open(on connection: AdbConnection) async throws -> AdbSync {
        AdbSync(stream: try await connection.open(service: "sync:"))
    }

    /// Pushes a local file. `progress` is called with a fraction from 0 to 1.
    ///
    /// The file is read lazily: an APK can be hundreds of megabytes and must never be held
    /// in memory all at once.
    func send(
        fileAt url: URL,
        to remotePath: String,
        mode: UInt32 = AdbConstants.pushedFileMode,
        progress: @escaping (Double) -> Void = { _ in }
    ) async throws {
        let handle = try FileHandle(forReadingFrom: url)
        defer { try? handle.close() }

        let total = (try url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
        let target = "\(remotePath),\(mode)"

        try await stream.write(header(SyncID.send, UInt32(target.utf8.count)) + Data(target.utf8))

        var sent = 0
        progress(0)
        while let chunk = try handle.read(upToCount: AdbConstants.syncChunkSize), !chunk.isEmpty {
            try await stream.write(header(SyncID.data, UInt32(chunk.count)) + chunk)
            sent += chunk.count
            progress(total > 0 ? Double(sent) / Double(total) : 1)
        }

        let mtime = UInt32(Date().timeIntervalSince1970)
        try await stream.write(header(SyncID.done, mtime))

        try await expectOkay()
        progress(1)
    }

    /// Ends the session politely so the device closes the stream.
    func quit() async {
        try? await stream.write(header(SyncID.quit, 0))
        await stream.close()
    }

    // MARK: - Framing

    private func header(_ id: String, _ value: UInt32) -> Data {
        var data = Data(id.utf8)
        Swift.withUnsafeBytes(of: value.littleEndian) { data.append(contentsOf: $0) }
        return data
    }

    private func expectOkay() async throws {
        let head = try await reader.read(exactly: 8)
        let id = String(decoding: head.prefix(4), as: UTF8.self)
        let length = head.dropFirst(4).reversed().reduce(into: UInt32(0)) { $0 = ($0 << 8) | UInt32($1) }

        switch id {
        case SyncID.okay:
            return
        case SyncID.fail:
            let message = try await reader.read(exactly: Int(length))
            throw SyncError.deviceRefused(String(decoding: message, as: UTF8.self))
        default:
            throw SyncError.unexpectedResponse(id)
        }
    }

    enum SyncID {
        static let send = "SEND"
        static let data = "DATA"
        static let done = "DONE"
        static let quit = "QUIT"
        static let okay = "OKAY"
        static let fail = "FAIL"
    }

    enum SyncError: LocalizedError, Equatable {
        case deviceRefused(String)
        case unexpectedResponse(String)
        case truncated

        var errorDescription: String? {
            switch self {
            case .deviceRefused(let message): return L10n.Adb.errorPushRefused(message)
            case .unexpectedResponse(let id): return L10n.Adb.errorPushUnexpected(id)
            case .truncated: return L10n.Adb.errorClosed
            }
        }
    }
}

/// Lets callers take an exact number of bytes from a stream that arrives in arbitrary chunks.
@MainActor
final class AdbStreamReader {
    private let stream: AdbStream
    private var buffer = Data()

    init(stream: AdbStream) {
        self.stream = stream
    }

    func read(exactly count: Int) async throws -> Data {
        while buffer.count < count {
            guard let chunk = try await stream.read() else {
                throw AdbSync.SyncError.truncated
            }
            buffer.append(chunk)
        }
        let head = buffer.prefix(count)
        buffer.removeFirst(count)
        return Data(head)
    }
}
