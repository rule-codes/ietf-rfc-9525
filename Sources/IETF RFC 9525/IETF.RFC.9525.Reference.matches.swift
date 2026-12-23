public import IETF_RFC_1123
import IETF_RFC_4291
public import IETF_RFC_5280
import IETF_RFC_791
import ISO_8824_1

extension IETF.RFC.`9525`.Reference {
    public func matches(_ subjectAlternativeName: IETF.RFC.`5280`.SubjectAlternativeName) -> Bool {
        subjectAlternativeName.names.contains { self.matches($0) }
    }

    public func matches(_ name: IETF.RFC.`5280`.GeneralName) -> Bool {
        switch self {
        case .dns(let reference):
            guard !reference.isFullyQualified, case .dNSName(let presented) = name else { return false }
            return Self.matches(presented.bytes, reference: reference.name.utf8)

        case .ipv4(let reference):
            return name.ipv4Address == reference

        case .ipv6(let reference):
            return name.ipv6Address == reference
        }
    }

    private static func matches(_ presented: ArraySlice<UInt8>, reference: String.UTF8View) -> Bool {
        let star = UInt8(ascii: "*")
        let dot = UInt8(ascii: ".")
        guard presented.first == star, presented.dropFirst().first == dot else {
            return equalIgnoringASCIICase(presented, reference)
        }
        guard let firstDot = reference.firstIndex(of: dot) else { return false }
        return equalIgnoringASCIICase(presented.dropFirst(2), reference[reference.index(after: firstDot)...])
    }

    private static func equalIgnoringASCIICase(
        _ lhs: ArraySlice<UInt8>,
        _ rhs: some Swift.Collection<UInt8>
    ) -> Bool {
        guard lhs.count == rhs.count else { return false }
        for (left, right) in zip(lhs, rhs) where lowercased(left) != lowercased(right) {
            return false
        }
        return true
    }

    private static func lowercased(_ byte: UInt8) -> UInt8 {
        (UInt8(ascii: "A")...UInt8(ascii: "Z")).contains(byte) ? byte | 0x20 : byte
    }
}
