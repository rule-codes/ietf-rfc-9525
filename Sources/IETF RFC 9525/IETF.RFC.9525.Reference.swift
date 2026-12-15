public import IETF_RFC_1123
public import IETF_RFC_4291
public import IETF_RFC_791

extension IETF.RFC.`9525` {
    @frozen public enum Reference: Hashable, Sendable {
        case dns(IETF.RFC.`1123`.Domain)
        case ipv4(IETF.RFC.`791`.IPv4.Address)
        case ipv6(IETF.RFC.`4291`.IPv6.Address)
    }
}
