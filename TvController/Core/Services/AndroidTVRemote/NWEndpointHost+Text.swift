import Network

extension NWEndpoint.Host {
    /// Text form that `NWEndpoint.Host(_:)` reads back, for remembering an address across
    /// launches.
    ///
    /// A resolved host arrives carrying the interface it was seen on, as `192.168.1.5%en0`.
    /// What to do with that depends on the kind of address:
    ///
    /// - IPv4 is routable on its own, so the interface is dropped and the address survives
    ///   a change of network as well as it ever could.
    /// - An IPv6 link-local address (`fe80::/10`) means nothing without its interface, and
    ///   the interface is not stable across networks, so it is not remembered at all.
    ///   Rediscovery is cheap next to handing back an address that cannot be dialled.
    /// - Any other IPv6 address is routable, so it is treated like IPv4.
    var addressText: String? {
        switch self {
        case .ipv4(let address):
            return Self.withoutInterface("\(address)")
        case .ipv6(let address):
            let text = "\(address)"
            return Self.isLinkLocal(text) ? nil : Self.withoutInterface(text)
        case .name(let name, _):
            return name
        @unknown default:
            return nil
        }
    }

    private static func withoutInterface(_ text: String) -> String {
        String(text.split(separator: "%").first ?? "")
    }

    private static func isLinkLocal(_ text: String) -> Bool {
        let address = withoutInterface(text).lowercased()
        return address.hasPrefix("fe8") || address.hasPrefix("fe9")
            || address.hasPrefix("fea") || address.hasPrefix("feb")
    }
}
