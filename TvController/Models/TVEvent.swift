import Foundation

/// A single thing sent to the TV, with the moment it was sent.
struct TVEvent: Identifiable {
    let id = UUID()
    let payload: Payload
    let date: Date

    init(payload: Payload, date: Date = .now) {
        self.payload = payload
        self.date = date
    }

    enum Payload: Equatable {
        case text(String)
        case key(RemoteKey)
        case command(RemoteCommand)
        case volume(Int)
        case power(PowerState)
        case launchApp(String)
        case currentApp(String)
        case textFieldFocus(TextFieldContext)
    }
}

extension TVEvent.Payload {
    var description: String {
        switch self {
        case .text(let value): return "TEXT(\(value))"
        case .key(let key): return "KEY(\(key.rawValue))"
        case .command(let command): return "CMD(\(command.rawValue))"
        case .volume(let value): return "VOLUME(\(value))"
        case .power(let state): return "POWER(\(state))"
        case .launchApp(let name): return "LAUNCH(\(name))"
        case .currentApp(let package): return "APP(\(package))"
        case .textFieldFocus(let context): return "FOCUS(\(context.label))"
        }
    }
}
