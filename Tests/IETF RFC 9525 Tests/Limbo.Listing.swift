extension Limbo {
    struct Listing: Sendable {
        let isDiffering: Bool
        let reason: String
        let cases: [String]
    }
}

extension Limbo.Listing {
    static let all: [Self] = [
        Self(
            isDiffering: true,
            reason: "ML-DSA signatures (RFC 9881): no package verifies them.",
            cases: [
                "rfc9881::ml-dsa-44",
                "rfc9881::ml-dsa-65",
                "rfc9881::ml-dsa-87",
            ]
        ),
        Self(
            isDiffering: false,
            reason: "ML-DSA signatures (RFC 9881): rejected as expected, because no package verifies them.",
            cases: [
                "rfc9881::ml-dsa-44-bad-signature",
                "rfc9881::ml-dsa-44-key-encipherment",
                "rfc9881::ml-dsa-44-key-agreement",
            ]
        ),
        Self(
            isDiffering: false,
            reason: "An email reference identifier: RFC 9525 has none, so the address is not checked.",
            cases: [
                "rfc5280::nc::invalid-email-address",
                "rfc5280::nc::nc-permits-invalid-email-san",
                "rfc5280::nc::nc-permits-email-domain",
                "rfc5280::nc::nc-permits-email-literal-asterisk-rejects-user",
                "rfc5280::nc::nc-permits-email-literal-asterisk-rejects-subdomain",
                "rfc5280::nc::nc-permits-email-literal-double-asterisk-rejects-single",
            ]
        ),
        Self(
            isDiffering: true,
            reason: "A name constraint on one mailbox, which RFC 9549 section 2.2 removed from RFC 5280 section 4.2.1.10: it permits no address.",
            cases: [
                "rfc5280::nc::nc-permits-email-exact",
                "rfc5280::nc::nc-permits-email-literal-asterisk-exact-match",
                "rfc5280::nc::nc-permits-email-literal-double-asterisk",
                "rfc5280::nc::nc-permits-email-literal-mid-asterisk",
            ]
        ),
        Self(
            isDiffering: true,
            reason: "The end certificate is a CA whose key usage is keyCertSign alone, which RFC 5280 4.2.1.12 does not allow for server authentication.",
            cases: [
                "rfc5280::ca-as-leaf",
                "pathlen::validation-ignores-pathlen-in-leaf",
            ]
        ),
        Self(
            isDiffering: true,
            reason: "RFC 5280 section 4 asks this of the issuer of a certificate; the path validation of section 6 does not check it.",
            cases: [
                "rfc5280::aki::critical-aki",
                "rfc5280::aki::leaf-missing-aki",
                "rfc5280::aki::intermediate-missing-aki",
                "rfc5280::aki::cross-signed-root-missing-aki",
                "rfc5280::ski::root-missing-ski",
                "rfc5280::ski::critical-ski",
                "rfc5280::ski::intermediate-missing-ski",
                "rfc5280::root-non-critical-basic-constraints",
                "rfc5280::nc::permitted-dns-match-noncritical",
                "rfc5280::nc::not-allowed-in-ee-noncritical",
                "rfc5280::nc::not-allowed-in-ee-critical",
                "rfc5280::pc::ica-noncritical-pc",
                "rfc5280::san::noncritical-with-empty-subject",
                "rfc5280::serial::too-long",
                "rfc5280::serial::zero",
                "rfc5280::leaf-ku-keycertsign",
                "rfc5280::ee-critical-aia-invalid",
            ]
        ),
        Self(
            isDiffering: true,
            reason: "RFC 5280 section 5 asks this of the issuer of a revocation list; the CRL validation of section 6.3 does not check it.",
            cases: [
                "rfc5280::crl::crlnumber-missing",
                "rfc5280::crl::crlnumber-critical",
                "rfc5280::crl::this-update-in-future",
                "webpki::crl::crl-duplicate-revoked-serial",
            ]
        ),
        Self(
            isDiffering: true,
            reason: "A CA/Browser Forum rule on the common name, which RFC 9525 does not read.",
            cases: [
                "webpki::cn::ipv4-hex-mismatch",
                "webpki::cn::ipv4-leading-zeros-mismatch",
                "webpki::cn::ipv6-uppercase-mismatch",
                "webpki::cn::ipv6-uncompressed-mismatch",
                "webpki::cn::ipv6-non-rfc5952-mismatch",
                "webpki::cn::punycode-not-in-san",
                "webpki::cn::utf8-vs-punycode-mismatch",
                "webpki::cn::not-in-san",
                "webpki::cn::case-mismatch",
            ]
        ),
        Self(
            isDiffering: true,
            reason: "A CA/Browser Forum rule on the authority key identifier of a root, whose extensions neither RFC asks a relying party to check.",
            cases: [
                "webpki::aki::root-with-aki-authoritycertissuer",
                "webpki::aki::root-with-aki-missing-keyidentifier",
                "webpki::aki::root-with-aki-authoritycertserialnumber",
                "webpki::aki::root-with-aki-all-fields",
                "webpki::aki::root-with-aki-ski-mismatch",
            ]
        ),
        Self(
            isDiffering: true,
            reason: "A CA/Browser Forum profile rule on extensions or names, which neither RFC 5280 path validation nor RFC 9525 has.",
            cases: [
                "webpki::eku::ee-anyeku",
                "webpki::eku::ee-critical-eku",
                "webpki::eku::ee-without-eku",
                "webpki::eku::root-has-eku",
                "webpki::san::public-suffix-wildcard-san",
                "webpki::san::public-suffix-multi-label-wildcard-san",
                "webpki::san::san-critical-with-nonempty-subject",
                "webpki::malformed-aia",
                "webpki::ee-basicconstraints-ca",
            ]
        ),
        Self(
            isDiffering: true,
            reason: "A CA/Browser Forum rule on key types and sizes: the caller of path validation verifies signatures and chooses the keys it takes.",
            cases: [
                "webpki::forbidden-weak-rsa-key-in-root",
                "webpki::forbidden-weak-rsa-in-leaf",
                "webpki::forbidden-rsa-not-divisible-by-8-in-root",
                "webpki::forbidden-rsa-key-not-divisible-by-8-in-leaf",
                "webpki::forbidden-p192-leaf",
                "webpki::forbidden-dsa-leaf",
            ]
        ),
    ]
}
