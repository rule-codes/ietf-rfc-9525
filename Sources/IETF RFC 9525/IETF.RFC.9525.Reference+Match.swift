public import IETF_RFC_1123
import IETF_RFC_4291
public import IETF_RFC_5280
import IETF_RFC_791

extension IETF.RFC.`9525`.Reference {
    public func matches(_ subjectAlternativeName: IETF.RFC.`5280`.SubjectAlternativeName) -> Bool {
        subjectAlternativeName.names.contains { self.matches($0) }
    }

    public func matches(_ name: IETF.RFC.`5280`.GeneralName) -> Bool {
        switch self {
        case .dns(let reference):
            guard !reference.isFullyQualified else { return false }
            if let wildcardParent = name.wildcardParent {
                guard !wildcardParent.isFullyQualified, let parent = reference.parent() else { return false }
                return wildcardParent == parent
            }
            guard let domain = name.domain, !domain.isFullyQualified else { return false }
            return domain == reference

        case .ipv4(let reference):
            return name.ipv4Address == reference

        case .ipv6(let reference):
            return name.ipv6Address == reference
        }
    }
}
