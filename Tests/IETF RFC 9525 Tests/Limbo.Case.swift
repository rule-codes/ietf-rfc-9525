import IETF_RFC_8259

extension Limbo {
    struct Case: Sendable {
        let id: String
        let isClient: Bool
        let isExpectedValid: Bool
        let trusted: [String]
        let intermediates: [String]
        let leaf: String
        let revocationLists: [String]
        let time: String?
        let peer: Peer?
        let keyUsage: [String]
        let maximumDepth: Int?
    }
}

extension Limbo.Case {
    init?(_ value: IETF.RFC.`8259`.Value) {
        guard
            let id = value["id"]?.string,
            let kind = value["validation_kind"]?.string,
            let expected = value["expected_result"]?.string,
            let leaf = value["peer_certificate"]?.string
        else { return nil }
        self.init(
            id: id,
            isClient: kind == "CLIENT",
            isExpectedValid: expected == "SUCCESS",
            trusted: Self.strings(value["trusted_certs"]),
            intermediates: Self.strings(value["untrusted_intermediates"]),
            leaf: leaf,
            revocationLists: Self.strings(value["crls"]),
            time: value["validation_time"]?.string,
            peer: value["expected_peer_name"].flatMap(Peer.init),
            keyUsage: Self.strings(value["key_usage"]),
            maximumDepth: value["max_chain_depth"]?.number?.int
        )
    }

    private static func strings(_ value: IETF.RFC.`8259`.Value?) -> [String] {
        value?.array?.compactMap(\.string) ?? []
    }
}
