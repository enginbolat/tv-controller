# ADB APK Package Service

> 36 nodes · cohesion 0.10

## Key Concepts

- **AdbPackageService** (14 connections) — `TvController/Core/Services/ADB/AdbPackageService.swift`
- **PackageError** (14 connections) — `TvController/Core/Services/ADB/AdbPackageService.swift`
- **.failureReason()** (11 connections) — `TvController/Core/Services/ADB/AdbPackageService.swift`
- **AdbPackageServiceTests** (11 connections) — `TvControllerTests/AdbPackageServiceTests.swift`
- **String** (9 connections)
- **.install()** (7 connections) — `TvController/Core/Services/ADB/AdbPackageService.swift`
- **.check()** (5 connections) — `TvController/Core/Services/ADB/AdbPackageService.swift`
- **.isPlausiblePackageName()** (5 connections) — `TvController/Core/Services/ADB/AdbPackageService.swift`
- **.verifyStaged()** (5 connections) — `TvController/Core/Services/ADB/AdbPackageService.swift`
- **AdbPackageService.swift** (3 connections) — `TvController/Core/Services/ADB/AdbPackageService.swift`
- **.redactStagingPath()** (3 connections) — `TvController/Core/Services/ADB/AdbPackageService.swift`
- **.removeStaged()** (3 connections) — `TvController/Core/Services/ADB/AdbPackageService.swift`
- **.uninstall()** (3 connections) — `TvController/Core/Services/ADB/AdbPackageService.swift`
- **.open()** (3 connections) — `TvController/Core/Services/ADB/AdbSync.swift`
- **.init()** (2 connections) — `TvController/Core/Services/ADB/AdbPackageService.swift`
- **.installedPackages()** (2 connections) — `TvController/Core/Services/ADB/AdbPackageService.swift`
- **AdbConnection** (2 connections)
- **URL** (2 connections)
- **.testAcceptsRealPackageNames()** (2 connections) — `TvControllerTests/AdbPackageServiceTests.swift`
- **.testCheckThrowsTheDeviceReason()** (2 connections) — `TvControllerTests/AdbPackageServiceTests.swift`
- **.testEmptyOutputStillGivesSomething()** (2 connections) — `TvControllerTests/AdbPackageServiceTests.swift`
- **.testFailureBracketReason()** (2 connections) — `TvControllerTests/AdbPackageServiceTests.swift`
- **.testFailureBracketReasonWithDetail()** (2 connections) — `TvControllerTests/AdbPackageServiceTests.swift`
- **.testRejectsAnythingThatCouldInjectAShellCommand()** (2 connections) — `TvControllerTests/AdbPackageServiceTests.swift`
- **.testStackTraceCollapsesToOneLine()** (2 connections) — `TvControllerTests/AdbPackageServiceTests.swift`
- *... and 11 more nodes in this community*

## Relationships

- [TLS Framed Socket (Foundation)](TLS_Framed_Socket_Foundation.md) (2 shared connections)
- [SelfSignedCertificateTests](SelfSignedCertificateTests.md) (2 shared connections)
- [ADB APK Manager](ADB_APK_Manager.md) (1 shared connections)
- [EN/TR Localization](EN-TR_Localization.md) (1 shared connections)
- [MockApkManager](MockApkManager.md) (1 shared connections)
- [ADB Handshake & Auth (Equatable)](ADB_Handshake_&_Auth_Equatable.md) (1 shared connections)
- [RemoteFeature](RemoteFeature.md) (1 shared connections)
- [EN/TR Localization (String)](EN-TR_Localization_String.md) (1 shared connections)
- [AdbStream](AdbStream.md) (1 shared connections)

## Source Files

- `TvController/Core/Services/ADB/AdbPackageService.swift`
- `TvController/Core/Services/ADB/AdbSync.swift`
- `TvControllerTests/AdbPackageServiceTests.swift`

## Audit Trail

- EXTRACTED: 70 (99%)
- INFERRED: 1 (1%)
- AMBIGUOUS: 0 (0%)

---

*Part of the graphify knowledge wiki. See [index](index.md) to navigate.*