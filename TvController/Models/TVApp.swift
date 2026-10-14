import SwiftUI

struct TVApp: Identifiable, Equatable, Hashable {
    var id: String { name }
    let name: String
    let initial: String
    let tint: Color
    let meta: String?
    /// Deep link the TV opens. `nil` for mock apps, which are never launched for real.
    let appLink: String?

    init(name: String, tint: Color, meta: String? = nil, appLink: String? = nil) {
        self.name = name
        self.initial = name.first.map(String.init)?.uppercased() ?? "?"
        self.tint = tint
        self.meta = meta
        self.appLink = appLink
    }

    static func == (lhs: TVApp, rhs: TVApp) -> Bool { lhs.id == rhs.id }

    func hash(into hasher: inout Hasher) {
        hasher.combine(name)
    }
}
