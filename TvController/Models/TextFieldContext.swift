import Foundation

/// Describes the text field currently focused on the TV, if any.
struct TextFieldContext: Equatable {
    let label: String
    let value: String

    static let none = TextFieldContext(label: "", value: "")

    var isActive: Bool { !label.isEmpty }
}
