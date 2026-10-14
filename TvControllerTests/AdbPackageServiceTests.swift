import XCTest
@testable import TvController

/// `pm` exits zero whether it worked or not, so everything hinges on reading its text.
/// The fixtures here are real output captured from the TV.
final class AdbPackageServiceTests: XCTestCase {

    // MARK: - Success

    func testSuccessIsNotAFailure() {
        XCTAssertNil(AdbPackageService.failureReason(in: "Success"))
        XCTAssertNil(AdbPackageService.failureReason(in: "\tSuccess\n"))
    }

    // MARK: - The documented failure shape

    func testFailureBracketReason() {
        let output = "Failure [INSTALL_FAILED_ALREADY_EXISTS]"
        XCTAssertEqual(AdbPackageService.failureReason(in: output), "INSTALL_FAILED_ALREADY_EXISTS")
    }

    func testFailureBracketReasonWithDetail() {
        let output = "Failure [INSTALL_FAILED_INSUFFICIENT_STORAGE: not enough space]"
        XCTAssertEqual(AdbPackageService.failureReason(in: output),
                       "INSTALL_FAILED_INSUFFICIENT_STORAGE: not enough space")
    }

    // MARK: - The undocumented one

    /// A malformed APK produces a Java stack trace dozens of lines long. Showing that to
    /// someone is useless, so only the causal `Error:` line survives, and the staged path
    /// with its UUID is replaced.
    func testStackTraceCollapsesToOneLine() throws {
        let output = """
        Exception occurred while executing 'install':
        java.lang.IllegalArgumentException: Error: Failed to parse APK file: \
        /data/local/tmp/62163AAF-3B2E-4EC7-9F2C-B700410A297A.apk
        \tat com.android.server.pm.PackageManagerShellCommand.setParamsSize(PackageManagerShellCommand.java:697)
        \tat com.android.server.pm.PackageManagerShellCommand.doRunInstall(PackageManagerShellCommand.java:1557)
        Caused by: java.io.IOException: Failed to load asset path
        """
        let reason = try XCTUnwrap(AdbPackageService.failureReason(in: output))

        XCTAssertFalse(reason.contains("\n"), "must collapse to a single line")
        XCTAssertFalse(reason.contains("62163AAF"), "the staged UUID path must be redacted")
        XCTAssertFalse(reason.contains("\tat "), "no stack frames")
        XCTAssertTrue(reason.contains("Failed to parse APK file"), "keeps the actual cause")
    }

    func testUnrecognisedOutputFallsBackToTheFirstLine() throws {
        let reason = try XCTUnwrap(AdbPackageService.failureReason(in: "something odd\nand more\nlines"))
        XCTAssertEqual(reason, "something odd")
    }

    func testEmptyOutputStillGivesSomething() throws {
        let reason = try XCTUnwrap(AdbPackageService.failureReason(in: "   \n  "))
        XCTAssertFalse(reason.isEmpty)
    }

    func testCheckThrowsTheDeviceReason() {
        XCTAssertNoThrow(try AdbPackageService.check("Success", action: "install"))
        XCTAssertThrowsError(try AdbPackageService.check("Failure [BAD]", action: "install")) { error in
            XCTAssertEqual(error as? AdbPackageService.PackageError, .deviceReported("BAD"))
        }
    }

    // MARK: - Package names reach a command line

    func testAcceptsRealPackageNames() {
        for name in ["com.spotify.tv.android", "unsplash.app", "com.tcl.browser", "a_b.c1"] {
            XCTAssertTrue(AdbPackageService.isPlausiblePackageName(name), name)
        }
    }

    func testRejectsAnythingThatCouldInjectAShellCommand() {
        for name in ["", "com.x; rm -rf /", "com.x && reboot", "com.x`id`", "com.x$(id)",
                     "com.x | sh", "com.x\nrm -rf /", "com.x 'y'", "../etc/passwd",
                     String(repeating: "a", count: 256)] {
            XCTAssertFalse(AdbPackageService.isPlausiblePackageName(name), name.debugDescription)
        }
    }
}
