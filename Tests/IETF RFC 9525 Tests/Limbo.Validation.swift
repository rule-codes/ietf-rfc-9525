import Byte
import Cardinal
import IETF_RFC_1123
import IETF_RFC_4291
import IETF_RFC_5280
import IETF_RFC_7468
import IETF_RFC_791
import IETF_RFC_9525
import ISO_8824_1
import ISO_8825_1

extension Limbo {
    struct Validation {
        let test: Case
        private var anchors: [IETF.RFC.`5280`.TrustAnchor] = []
        private var intermediates: [IETF.RFC.`5280`.Certificate] = []
        private var verified: [[UInt8]: Bool] = [:]
        private var steps = 0
        private var failures: [String] = []
    }
}

extension Limbo.Validation {
    static let stepLimit = 4096
    static let depthLimit = 120

    init(_ test: Limbo.Case) {
        self.test = test
    }

    mutating func failure() -> String? {
        guard let leaf = Self.certificate(test.leaf) else { return "unreadable end certificate" }
        guard let time = Self.time(test.time) else { return "unreadable time" }
        if let reason = Self.leafFailure(leaf, test) { return reason }
        anchors = test.trusted.compactMap(Self.certificate).compactMap(IETF.RFC.`5280`.TrustAnchor.init)
        if let depth = test.maximumDepth {
            for index in anchors.indices {
                let limit = Cardinal(UInt(depth))
                anchors[index].pathLenConstraint = anchors[index].pathLenConstraint.map { min($0, limit) } ?? limit
            }
        }
        intermediates = test.intermediates.compactMap(Self.certificate)
        var lists: [IETF.RFC.`5280`.CertificateList] = []
        for text in test.revocationLists {
            guard let bytes = Self.contents(text) else { return "unreadable revocation list" }
            do {
                lists.append(try IETF.RFC.`5280`.CertificateList(derEncoded: bytes))
            } catch {
                return "unreadable revocation list"
            }
        }
        if anchors.isEmpty { return "no usable trust anchor" }
        if search([leaf], at: time, lists: lists) { return nil }
        return failures.first ?? "no path to a trust anchor"
    }

    private mutating func search(
        _ chain: [IETF.RFC.`5280`.Certificate],
        at time: IETF.RFC.`5280`.Time,
        lists: [IETF.RFC.`5280`.CertificateList]
    ) -> Bool {
        let issuer = chain[0].tbsCertificate.issuer
        steps += 1
        for anchor in anchors where anchor.name.matches(issuer) {
            if validates(chain, from: anchor, at: time, lists: lists) { return true }
        }
        guard chain.count < Self.depthLimit else { return false }
        for candidate in intermediates where candidate.tbsCertificate.subject.matches(issuer) && !chain.contains(candidate) {
            guard steps < Self.stepLimit else { return false }
            if search([candidate] + chain, at: time, lists: lists) { return true }
        }
        return false
    }

    private mutating func validates(
        _ chain: [IETF.RFC.`5280`.Certificate],
        from anchor: IETF.RFC.`5280`.TrustAnchor,
        at time: IETF.RFC.`5280`.Time,
        lists: [IETF.RFC.`5280`.CertificateList]
    ) -> Bool {
        do {
            guard try IETF.RFC.`5280`.Path(chain).permits(Self.purpose(test)) else {
                failures.append("chain does not permit the purpose")
                return false
            }
        } catch {
            failures.append("chain does not permit the purpose")
            return false
        }
        var known = verified
        defer { verified = known }
        func signs(
            _ bytes: [UInt8],
            _ algorithm: IETF.RFC.`5280`.AlgorithmIdentifier,
            _ value: ISO.`8824`.`1`.BitString,
            _ key: IETF.RFC.`5280`.SubjectPublicKeyInfo
        ) -> Bool {
            let cached = bytes + value.bytes + key.subjectPublicKey.bytes
            if let found = known[cached] { return found }
            let found = Limbo.Signature.verifies(bytes, algorithm, value, key)
            known[cached] = found
            return found
        }
        let revocation = IETF.RFC.`5280`.Revocation(lists: lists, certificates: intermediates)
        do throws(IETF.RFC.`5280`.Path.Error) {
            try IETF.RFC.`5280`.Path(chain).validate(
                from: anchor,
                at: time,
                revocation: { certificate, _ in
                    guard !lists.isEmpty else { return .unrevoked }
                    return revocation.status(
                        of: certificate,
                        from: anchor,
                        at: time,
                        verifying: { signs($0.tbsCertificateBytes, $0.signatureAlgorithm, $0.signatureValue, $1) },
                        verifyingList: { signs($0.tbsCertListBytes, $0.signatureAlgorithm, $0.signatureValue, $1) }
                    )
                },
                verifying: { signs($0.tbsCertificateBytes, $0.signatureAlgorithm, $0.signatureValue, $1) }
            )
            return true
        } catch {
            failures.append("path: \(error)")
            return false
        }
    }
}

extension Limbo.Validation {
    static func contents(_ text: String) -> [UInt8]? {
        do {
            let messages = try [IETF.RFC.`7468`.Message](ascii: text)
            return messages.count == 1 ? messages[0].contents : nil
        } catch {
            return nil
        }
    }

    static func certificate(_ text: String) -> IETF.RFC.`5280`.Certificate? {
        guard let bytes = contents(text) else { return nil }
        do {
            return try IETF.RFC.`5280`.Certificate(derEncoded: bytes)
        } catch {
            return nil
        }
    }

    static func time(_ text: String?) -> IETF.RFC.`5280`.Time? {
        let digits = (text ?? "2026-12-22T00:00:00+00:00").prefix(19).split { !$0.isNumber }.compactMap { Int($0) }
        guard digits.count == 6 else { return nil }
        do {
            return try IETF.RFC.`5280`.Time(
                ISO.`8824`.`1`.GeneralizedTime(
                    year: digits[0],
                    month: digits[1],
                    day: digits[2],
                    hours: digits[3],
                    minutes: digits[4],
                    seconds: digits[5],
                    fractionalSeconds: 0
                )
            )
        } catch {
            return nil
        }
    }

    static func reference(_ peer: Limbo.Case.Peer) -> IETF.RFC.`9525`.Reference? {
        switch peer.kind {
        case "DNS":
            do {
                return .dns(try IETF.RFC.`1123`.Domain(peer.value))
            } catch {
                return nil
            }

        case "IP":
            do {
                return .ipv4(try IETF.RFC.`791`.IPv4.Address(peer.value))
            } catch {
                return ipv6Reference(peer.value)
            }

        default: return nil
        }
    }

    private static func ipv6Reference(_ text: String) -> IETF.RFC.`9525`.Reference? {
        do {
            return .ipv6(try IETF.RFC.`4291`.IPv6.Address(ascii: text.utf8.map(Byte.init(bitPattern:))))
        } catch {
            return nil
        }
    }

    private static func purpose(_ test: Limbo.Case) -> ISO.`8824`.`1`.ObjectIdentifier {
        test.isClient
            ? IETF.RFC.`5280`.ExtendedKeyUsage.ID.clientAuth
            : IETF.RFC.`5280`.ExtendedKeyUsage.ID.serverAuth
    }

    private static func leafFailure(_ leaf: IETF.RFC.`5280`.Certificate, _ test: Limbo.Case) -> String? {
        do {
            guard try leaf.permits(purpose(test)) else { return "end certificate does not permit the purpose" }
        } catch {
            return "end certificate does not permit the purpose"
        }
        let extensions = leaf.tbsCertificate.extensions
        if !test.keyUsage.isEmpty, let found = extensions.first(where: { $0.extnID == IETF.RFC.`5280`.KeyUsage.extensionID }) {
            do {
                let usage = try IETF.RFC.`5280`.KeyUsage(found)
                guard !test.keyUsage.contains("digitalSignature") || usage.digitalSignature else {
                    return "end certificate lacks the key usage"
                }
            } catch {
                return "unreadable key usage"
            }
        }
        guard let peer = test.peer else { return nil }
        guard let reference = reference(peer) else { return "reference name of kind \(peer.kind) not representable" }
        guard let found = extensions.first(where: { $0.extnID == IETF.RFC.`5280`.SubjectAlternativeName.extensionID })
        else { return "name does not match" }
        do {
            return reference.matches(try IETF.RFC.`5280`.SubjectAlternativeName(found)) ? nil : "name does not match"
        } catch {
            return "name does not match"
        }
    }
}
