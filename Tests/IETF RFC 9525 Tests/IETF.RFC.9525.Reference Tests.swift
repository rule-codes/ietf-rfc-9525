import IETF_RFC_1123
import IETF_RFC_4291
import IETF_RFC_5280
import IETF_RFC_791
import IETF_RFC_9525
import ISO_8824_1
import Testing

extension IETF.RFC.`9525`.Reference {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

func dns(_ name: String) throws(IETF.RFC.`1123`.Domain.Error) -> IETF.RFC.`9525`.Reference {
    .dns(try IETF.RFC.`1123`.Domain(name))
}

func ipv4(_ address: String) throws(IETF.RFC.`791`.IPv4.Address.Error) -> IETF.RFC.`9525`.Reference {
    .ipv4(try IETF.RFC.`791`.IPv4.Address(address))
}

func san(_ names: IETF.RFC.`5280`.GeneralName...) -> IETF.RFC.`5280`.SubjectAlternativeName {
    IETF.RFC.`5280`.SubjectAlternativeName(names)
}

func ip(_ octets: UInt8...) -> IETF.RFC.`5280`.GeneralName {
    .iPAddress(ISO.`8824`.`1`.OctetString(contentBytes: ArraySlice(octets)))
}

let documentation6 = IETF.RFC.`9525`.Reference.ipv6(IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0DB8, 0, 0, 0, 0, 0, 0xABCD))

let documentation6Octets: [UInt8] = [0x20, 0x01, 0x0D, 0xB8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0xAB, 0xCD]

extension IETF.RFC.`9525`.Reference.Test.Unit {
    @Test
    func `www.bigcompany.example matches its own DNS-ID`() throws(IETF.RFC.`1123`.Domain.Error) {
        #expect(try dns("www.bigcompany.example").matches(san(.dNSName("www.bigcompany.example"))))
    }

    @Test
    func `web.bigcompany.example does not match www.bigcompany.example`() throws(IETF.RFC.`1123`.Domain.Error) {
        #expect(!(try dns("web.bigcompany.example").matches(san(.dNSName("www.bigcompany.example")))))
    }

    @Test
    func `Labels compare case-insensitively in ASCII`() throws(IETF.RFC.`1123`.Domain.Error) {
        #expect(try dns("WWW.BigCompany.Example").matches(san(.dNSName("www.bigcompany.example"))))
        #expect(try dns("www.bigcompany.example").matches(san(.dNSName("WWW.BIGCOMPANY.EXAMPLE"))))
        #expect(try dns("foo.EXAMPLE.com").matches(san(.dNSName("*.example.COM"))))
        #expect(try dns("abcdefghijklmnopqrstuvwxyz.example").matches(san(.dNSName("ABCDEFGHIJKLMNOPQRSTUVWXYZ.example"))))
    }

    @Test
    func `isp.example and mail.isp.example each match their own DNS-ID`() throws(IETF.RFC.`1123`.Domain.Error) {
        let certificate = san(.dNSName("isp.example"), .dNSName("mail.isp.example"))
        #expect(try dns("isp.example").matches(certificate))
        #expect(try dns("mail.isp.example").matches(certificate))
        #expect(!(try dns("mail.isp.example").matches(san(.dNSName("isp.example")))))
        #expect(!(try dns("isp.example").matches(san(.dNSName("mail.isp.example")))))
    }

    @Test
    func `A wildcard matches one left-most label`() throws(IETF.RFC.`1123`.Domain.Error) {
        #expect(try dns("foo.example.com").matches(san(.dNSName("*.example.com"))))
    }

    @Test
    func `192.0.2.107 matches its four octets`() throws(IETF.RFC.`791`.IPv4.Address.Error) {
        #expect(try ipv4("192.0.2.107").matches(san(ip(192, 0, 2, 107))))
        #expect(!(try ipv4("192.0.2.108").matches(san(ip(192, 0, 2, 107)))))
    }

    @Test
    func `2001:db8::abcd matches its sixteen octets`() {
        #expect(documentation6.matches(san(.iPAddress(ISO.`8824`.`1`.OctetString(contentBytes: documentation6Octets[...])))))
    }

    @Test
    func `2001:db8::5c does not match 2001:db8::abcd`() {
        let reference = IETF.RFC.`9525`.Reference.ipv6(IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0DB8, 0, 0, 0, 0, 0, 0x5C))
        #expect(!reference.matches(san(.iPAddress(ISO.`8824`.`1`.OctetString(contentBytes: documentation6Octets[...])))))
    }

    @Test
    func `A SAN with several entries matches when one entry matches`() throws(IETF.RFC.`1123`.Domain.Error) {
        let certificate = san(
            .rfc822Name("user@isp.example"),
            ip(192, 0, 2, 107),
            .dNSName("f*.bigcompany.example"),
            .dNSName("web.bigcompany.example"),
            .dNSName("www.bigcompany.example")
        )
        #expect(try dns("www.bigcompany.example").matches(certificate))
        #expect(!(try dns("api.bigcompany.example").matches(certificate)))
    }

    @Test
    func `A SAN with several entries matches an IP-ID among DNS-IDs`() {
        let certificate = san(
            .dNSName("www.bigcompany.example"),
            .iPAddress(ISO.`8824`.`1`.OctetString(contentBytes: documentation6Octets[...]))
        )
        #expect(documentation6.matches(certificate))
    }
}

extension IETF.RFC.`9525`.Reference.Test.`Edge Case` {
    @Test
    func `A wildcard does not match two labels`() throws(IETF.RFC.`1123`.Domain.Error) {
        #expect(!(try dns("bar.foo.example.com").matches(san(.dNSName("*.example.com")))))
    }

    @Test
    func `A wildcard does not match the bare parent`() throws(IETF.RFC.`1123`.Domain.Error) {
        #expect(!(try dns("example.com").matches(san(.dNSName("*.example.com")))))
    }

    @Test
    func `A wildcard does not match a single-label reference`() throws(IETF.RFC.`1123`.Domain.Error) {
        #expect(!(try dns("example").matches(san(.dNSName("*.example")))))
    }

    @Test
    func `A partial wildcard is ignored`() throws(IETF.RFC.`1123`.Domain.Error) {
        #expect(!(try dns("foo.example.com").matches(san(.dNSName("f*.example.com")))))
        #expect(!(try dns("foo.example.com").matches(san(.dNSName("*o.example.com")))))
    }

    @Test
    func `A wildcard that is not left-most is ignored`() throws(IETF.RFC.`1123`.Domain.Error) {
        #expect(!(try dns("foo.bar.example.com").matches(san(.dNSName("foo.*.example.com")))))
    }

    @Test
    func `Two wildcards are ignored`() throws(IETF.RFC.`1123`.Domain.Error) {
        #expect(!(try dns("foo.bar.example.com").matches(san(.dNSName("*.*.example.com")))))
    }

    @Test
    func `A lone wildcard is ignored`() throws(IETF.RFC.`1123`.Domain.Error) {
        #expect(!(try dns("example").matches(san(.dNSName("*")))))
        #expect(!(try dns("example").matches(san(.dNSName("*.")))))
    }

    @Test
    func `An invalid entry does not stop the search`() throws(IETF.RFC.`1123`.Domain.Error) {
        #expect(try dns("foo.example.com").matches(san(.dNSName("f*.example.com"), .dNSName("*.example.com"))))
    }

    @Test
    func `A presented name with a trailing dot is ignored`() throws(IETF.RFC.`1123`.Domain.Error) {
        #expect(!(try dns("www.bigcompany.example").matches(san(.dNSName("www.bigcompany.example.")))))
        #expect(!(try dns("foo.example.com").matches(san(.dNSName("*.example.com.")))))
    }

    @Test
    func `A reference with a trailing dot matches nothing`() throws(IETF.RFC.`1123`.Domain.Error) {
        #expect(!(try dns("www.bigcompany.example.").matches(san(.dNSName("www.bigcompany.example")))))
        #expect(!(try dns("foo.example.com.").matches(san(.dNSName("*.example.com")))))
    }

    @Test
    func `A DNS reference never matches an iPAddress entry`() throws(IETF.RFC.`1123`.Domain.Error) {
        #expect(!(try dns("www.bigcompany.example").matches(san(ip(192, 0, 2, 107)))))
    }

    @Test
    func `An IP reference never matches a dNSName entry`() throws(IETF.RFC.`791`.IPv4.Address.Error) {
        #expect(!(try ipv4("192.0.2.107").matches(san(.dNSName("192.0.2.107")))))
        #expect(!documentation6.matches(san(.dNSName("2001:db8::abcd"))))
    }

    @Test
    func `A DNS reference never matches a URI or an email entry`() throws(IETF.RFC.`1123`.Domain.Error) {
        let certificate = san(
            .uniformResourceIdentifier("www.bigcompany.example"),
            .rfc822Name("www.bigcompany.example")
        )
        #expect(!(try dns("www.bigcompany.example").matches(certificate)))
    }

    @Test
    func `An IPv4 reference does not match its IPv4-mapped IPv6 entry`() throws(IETF.RFC.`791`.IPv4.Address.Error) {
        let mapped = ip(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0xFF, 0xFF, 192, 0, 2, 107)
        #expect(!(try ipv4("192.0.2.107").matches(san(mapped))))
    }

    @Test
    func `An IPv6 reference does not match an IPv4 entry`() {
        #expect(!documentation6.matches(san(ip(192, 0, 2, 107))))
    }

    @Test
    func `An iPAddress entry of another length is ignored`() throws(IETF.RFC.`791`.IPv4.Address.Error) {
        #expect(!(try ipv4("192.0.2.107").matches(san(ip(192, 0, 2, 107, 0)))))
        #expect(!(try ipv4("192.0.2.107").matches(san(ip(192, 0, 2, 107, 255, 255, 255, 255)))))
        #expect(!(try ipv4("192.0.2.107").matches(san(ip(192, 0, 2)))))
    }
}
