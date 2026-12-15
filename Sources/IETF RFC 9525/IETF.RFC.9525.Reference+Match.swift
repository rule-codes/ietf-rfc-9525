import Byte
public import IETF_RFC_1123
import IETF_RFC_4291
public import IETF_RFC_5280
import IETF_RFC_791
import ISO_8824

extension IETF.RFC.`9525`.Reference {
    public func matches(_ subjectAlternativeName: IETF.RFC.`5280`.SubjectAlternativeName) -> Bool {
        subjectAlternativeName.names.contains { self.matches($0) }
    }

    public func matches(_ name: IETF.RFC.`5280`.GeneralName) -> Bool {
        switch (self, name) {
        case (.dns(let reference), .dNSName(let presented)):
            Self.matches(reference, presented: presented.bytes)

        case (.ipv4(let reference), .iPAddress(let presented)):
            Self.matches(reference, presented: presented.bytes)

        case (.ipv6(let reference), .iPAddress(let presented)):
            Self.matches(reference, presented: presented.bytes)

        default:
            false
        }
    }
}

extension IETF.RFC.`9525`.Reference {
    private static let wildcard: [UInt8] = [UInt8(ascii: "*"), UInt8(ascii: ".")]

    private static func matches(_ reference: IETF.RFC.`1123`.Domain, presented: ArraySlice<UInt8>) -> Bool {
        guard presented.starts(with: Self.wildcard) else {
            return Self.domain(presented) == reference
        }
        guard let parent = reference.parent() else { return false }
        return Self.domain(presented.dropFirst(Self.wildcard.count)) == parent
    }

    private static func domain(_ octets: ArraySlice<UInt8>) -> IETF.RFC.`1123`.Domain? {
        do throws(IETF.RFC.`1123`.Domain.Error) {
            return try IETF.RFC.`1123`.Domain(ascii: octets.map { Byte($0) })
        } catch {
            return nil
        }
    }

    private static func matches(_ reference: IETF.RFC.`791`.IPv4.Address, presented: ArraySlice<UInt8>) -> Bool {
        do throws(IETF.RFC.`791`.IPv4.Address.Error) {
            return try IETF.RFC.`791`.IPv4.Address(binary: presented.map { Byte($0) }) == reference
        } catch {
            return false
        }
    }

    private static func matches(_ reference: IETF.RFC.`4291`.IPv6.Address, presented: ArraySlice<UInt8>) -> Bool {
        do throws(IETF.RFC.`4291`.IPv6.Address.Error) {
            return try IETF.RFC.`4291`.IPv6.Address(binary: presented.map { Byte($0) }) == reference
        } catch {
            return false
        }
    }
}
