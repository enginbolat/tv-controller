import XCTest
@testable import TvController

final class AdbPairingAuthTests: XCTestCase {

    func testClientAndServerAgreeAndExchangeEncryptedMessages() throws {
        let sharedPassword = Data("123456".utf8) + Data(repeating: 0xAB, count: 64)

        let client = try AdbPairingAuth(role: .client, password: sharedPassword)
        let server = try AdbPairingAuth(role: .server, password: sharedPassword)

        try client.initCipher(theirMessage: server.ourMessage)
        try server.initCipher(theirMessage: client.ourMessage)

        let clientPayload = Data(repeating: 0x42, count: 8192)
        let encrypted = try client.encrypt(clientPayload)
        XCTAssertEqual(encrypted.count, clientPayload.count + 16)

        let decrypted = try server.decrypt(encrypted)
        XCTAssertEqual(decrypted, clientPayload)

        let serverPayload = Data("device-guid-123".utf8)
        let replyEncrypted = try server.encrypt(serverPayload)
        let replyDecrypted = try client.decrypt(replyEncrypted)
        XCTAssertEqual(replyDecrypted, serverPayload)
    }

    func testWrongPasswordFailsDecryption() throws {
        let client = try AdbPairingAuth(role: .client, password: Data("111111".utf8))
        let server = try AdbPairingAuth(role: .server, password: Data("222222".utf8))

        try client.initCipher(theirMessage: server.ourMessage)
        try server.initCipher(theirMessage: client.ourMessage)

        let encrypted = try client.encrypt(Data("secret".utf8))
        XCTAssertThrowsError(try server.decrypt(encrypted))
    }
}
