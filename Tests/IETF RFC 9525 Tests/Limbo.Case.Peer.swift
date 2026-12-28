import IETF_RFC_8259

extension Limbo.Case {
    struct Peer: Sendable {
        let kind: String
        let value: String
    }
}

extension Limbo.Case.Peer {
    init?(_ value: IETF.RFC.`8259`.Value) {
        guard let kind = value["kind"]?.string, let name = value["value"]?.string else { return nil }
        self.init(kind: kind, value: name)
    }
}
