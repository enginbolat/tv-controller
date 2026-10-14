# TVRemote — Agent Rules

iPhone app that controls an Android TV on the home network. Native SwiftUI, iOS 17+. No third-party packages, except Apple's `SwiftProtobuf`.

- `reference/` holds third-party code used only as a reference. Read it, never edit it, never add it to the app.
- `docs/` holds task plans. When a task mentions a step file, follow it.

## Workflow
- Do ONE task at a time. Never build several screens in one go.
- After every change, build and fix all errors before saying you are done:
  `xcodebuild -scheme TVRemote -destination 'platform=iOS Simulator,name=iPhone 17' build -quiet`
- Never edit `TVRemote.xcodeproj/project.pbxproj`. New `.swift` files placed under `TVRemote/` are added automatically.
- Do not invent features that were not asked for.

## Architecture: MVVM
```
TVRemote/
  App/            TVRemoteApp.swift, AppDependencies.swift
  Core/
    Theme/        Theme.swift        (ALL colors, fonts, spacing, radius, sizes)
    Constants/    Icons.swift        (ALL SF Symbol names)
                  L10n.swift         (ALL user-facing strings)
                  AppConstants.swift (ports, timeouts, limits)
    Services/     TVControlling.swift (protocol), MockTVController.swift
  Models/         RemoteKey.swift, TVApp.swift, TVEvent.swift (also ConnectionState, TextFieldContext)
  Features/
    Remote/       RemoteView.swift, RemoteViewModel.swift
    Touchpad/     TouchpadView.swift, TouchpadViewModel.swift
    Apps/         AppsView.swift, AppsViewModel.swift
    Keyboard/     KeyboardView.swift, KeyboardViewModel.swift
  Components/     Reusable views (ModeSwitcher, RemoteButton, ...)
```
- ViewModels: `@MainActor @Observable final class`. They hold state and call `TVControlling`. No SwiftUI imports except where needed for types.
- Views: layout only. No logic, no networking, no hard-coded values. A View talks only to its ViewModel.
- `Models/*` and `Core/Services/TVControlling.swift` are the contract between UI and TV. Do NOT change them unless explicitly asked; build the UI on top of them.
- ViewModels subscribe with `for await event in tv.events()` inside a `.task` started by the View, and update their state from events.
- ViewModels receive `TVControlling` through the initializer (dependency injection). Never create a concrete service inside a ViewModel.
- Until told otherwise, use `MockTVController` (prints commands, returns sample data). Every View must have a `#Preview` using the mock.
- Use async/await. No Combine. No singletons.
- Keep files under ~200 lines; extract subviews into `Components/` when they repeat.

## No magic values (strict)
- Colors: only `Theme.Colors.*`. Never `Color(red:...)`, `Color(hex:)` or `.orange` in a View.
- Fonts: only `Theme.Fonts.*`. Never `.font(.system(size: 14))` in a View.
- Numbers: every padding, spacing, size, radius, opacity, duration comes from `Theme.Spacing`, `Theme.Radius`, `Theme.Size`, `Theme.Opacity` or `AppConstants`. Writing a numeric literal in a View is a bug.
- Strings: every user-facing text comes from `L10n.*`. Every SF Symbol name comes from `Icons.*`.
- Each new value gets a descriptive name where it is defined (`Theme.Size.dPadDiameter`, not `Theme.Size.big`).

## Design
Reference screens are in `raw-design/` as HTML with inline styles. Read the file for the screen you are building and copy the values exactly into `Theme.swift` first, then use them. `{{accent}}` in the HTML means `Theme.Colors.accent`. Map inline SVG icons to the closest SF Symbol.
- `raw-design/Main.dc.html` → Remote screen (power, mode switcher, D-pad, back/home/menu, volume, mute, keyboard)
- `raw-design/Touchpad.dc.html` → Touchpad screen
- `raw-design/Apps.dc.html` → App launcher screen
- `raw-design/Keyboard.dc.html` → Phone keyboard screen (opens when a TV text field is focused)

Theme colors:
| Name | Hex |
|---|---|
| background | #0E0F11 |
| surface | #1A1C20 |
| raised | #24272C |
| selected | #2C2F35 |
| textPrimary | #F2F2F0 |
| textSecondary | #9A9EA6 |
| iconMuted | #C9CCD2 |
| accent | #FF7A1A |
| connected | #3DDC6B |

Fonts: system font (SF Pro). Use the sizes and weights from the HTML, defined once in `Theme.Fonts`.
Minimum touch target: 44pt. App is dark-only.
