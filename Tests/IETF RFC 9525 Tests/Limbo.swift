import Byte
import Foundation
import IETF_RFC_8259

#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif

enum Limbo {
    static let commit = "815c1fbd1e84768bfb7d4b830f358a3e234a0901"
    static let address = "https://raw.githubusercontent.com/C2SP/x509-limbo/\(commit)/limbo.json"

    static func cases() async throws -> [Case] {
        guard let url = URL(string: address) else { throw URLError(.badURL) }
        let (data, response) = try await URLSession.shared.data(from: url)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
        let document = try IETF.RFC.`8259`.Decode.parse(data.map(Byte.init(bitPattern:)))
        guard let listed = document["testcases"]?.array else { throw URLError(.cannotParseResponse) }
        return try listed.map { value in
            guard let found = Case(value) else { throw URLError(.cannotParseResponse) }
            return found
        }
    }
}
