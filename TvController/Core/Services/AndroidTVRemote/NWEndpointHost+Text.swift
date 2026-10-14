import Network

extension NWEndpoint.Host {
    /// Text form that `NWEndpoint.Host(_:)` reads back, for remembering an address across
    /// launches. An IPv6 address carries its interface, which would not survive a change of
    /// network, so only the literal part is kept.
    var addressText: String? {
        switch self {
        case .ipv4(let address):
            return "\(address)"
        case .ipv6(let address):
            return "\(address)".split(separator: "%").first.map(String.init)
        case .name(let name, _):
            return name
        @unknown default:
            return nil
        }
    }
}
