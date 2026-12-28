import Byte
import IETF_RFC_5280
import IETF_RFC_8017
import ISO_8824_1
import ISO_8825_1
import NIST_FIPS_180
import NIST_FIPS_186

extension Limbo {
    enum Signature {}
}

extension Limbo.Signature {
    private static let ecPublicKey: ISO.`8824`.`1`.ObjectIdentifier = [1, 2, 840, 10045, 2, 1]
    private static let prime256v1: ISO.`8824`.`1`.ObjectIdentifier = [1, 2, 840, 10045, 3, 1, 7]
    private static let secp384r1: ISO.`8824`.`1`.ObjectIdentifier = [1, 3, 132, 0, 34]
    private static let ecdsaWithSHA256: ISO.`8824`.`1`.ObjectIdentifier = [1, 2, 840, 10045, 4, 3, 2]
    private static let ecdsaWithSHA384: ISO.`8824`.`1`.ObjectIdentifier = [1, 2, 840, 10045, 4, 3, 3]
    private static let rsaPSS: ISO.`8824`.`1`.ObjectIdentifier = [1, 2, 840, 113_549, 1, 1, 10]

    static func verifies(
        _ bytes: [UInt8],
        _ algorithm: IETF.RFC.`5280`.AlgorithmIdentifier,
        _ signature: ISO.`8824`.`1`.BitString,
        _ key: IETF.RFC.`5280`.SubjectPublicKeyInfo
    ) -> Bool {
        do {
            switch algorithm.algorithm {
            case ecdsaWithSHA256: return try elliptic([UInt8](bitPatterns: NIST.FIPS.`180`.SHA256.digest(bytes.span.bytes)), Array(signature.bytes), key)

            case ecdsaWithSHA384: return try elliptic([UInt8](bitPatterns: NIST.FIPS.`180`.SHA384.digest(bytes.span.bytes)), Array(signature.bytes), key)

            default: return try rsa(bytes, algorithm, Array(signature.bytes), key)
            }
        } catch {
            return false
        }
    }

    private static func rsa(
        _ bytes: [UInt8],
        _ algorithm: IETF.RFC.`5280`.AlgorithmIdentifier,
        _ signature: [UInt8],
        _ key: IETF.RFC.`5280`.SubjectPublicKeyInfo
    ) throws -> Bool {
        let rsa = try IETF.RFC.`8017`.Key(derEncoded: Array(key.subjectPublicKey.bytes))
        switch algorithm.algorithm {
        case IETF.RFC.`8017`.Identifier.sha256WithRSAEncryption:
            return IETF.RFC.`8017`.RSASSA.PKCS1(.sha256).verify(signature, for: bytes, key: rsa)

        case IETF.RFC.`8017`.Identifier.sha384WithRSAEncryption:
            return IETF.RFC.`8017`.RSASSA.PKCS1(.sha384).verify(signature, for: bytes, key: rsa)

        case IETF.RFC.`8017`.Identifier.sha512WithRSAEncryption:
            return IETF.RFC.`8017`.RSASSA.PKCS1(.sha512).verify(signature, for: bytes, key: rsa)

        case rsaPSS:
            guard let parameters = algorithm.parameters else { return false }
            return try IETF.RFC.`8017`.RSASSA.PSS(asn1Any: parameters).verify(signature, for: bytes, key: rsa)

        default:
            return false
        }
    }

    private static func elliptic(
        _ digest: [UInt8],
        _ signature: [UInt8],
        _ key: IETF.RFC.`5280`.SubjectPublicKeyInfo
    ) throws -> Bool {
        guard key.algorithm.algorithm == ecPublicKey, let parameters = key.algorithm.parameters else { return false }
        let curve = try ISO.`8824`.`1`.ObjectIdentifier(asn1Any: parameters)
        let (r, s) = try ISO.`8825`.`1`.DER.sequence(
            try ISO.`8825`.`1`.DER.parse(signature),
            identifier: .sequence
        ) { (nodes: inout ISO.`8825`.`1`.Node.Collection.Iterator) throws(ISO.`8824`.`1`.Error) -> ([UInt8], [UInt8]) in
            let r = try ArraySlice<UInt8>(derEncoded: &nodes)
            let s = try ArraySlice<UInt8>(derEncoded: &nodes)
            return (Array(r), Array(s))
        }
        let point = Array(key.subjectPublicKey.bytes)
        switch curve {
        case prime256v1:
            let key = try NIST.FIPS.`186`.ECDSA.P256.PublicKey(uncompressed: point)
            let signature = try NIST.FIPS.`186`.ECDSA.P256.Signature(r: r, s: s)
            return key.isValidSignature(signature, digest: Array(digest.prefix(32)))

        case secp384r1:
            let key = try NIST.FIPS.`186`.ECDSA.P384.PublicKey(uncompressed: point)
            let signature = try NIST.FIPS.`186`.ECDSA.P384.Signature(r: r, s: s)
            let padding = [UInt8](repeating: 0, count: 48 - min(digest.count, 48))
            return key.isValidSignature(signature, digest: padding + digest.prefix(48))

        default:
            return false
        }
    }
}
