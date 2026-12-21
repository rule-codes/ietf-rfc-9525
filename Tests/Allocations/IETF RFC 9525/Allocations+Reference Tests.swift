#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_1123
    import IETF_RFC_5280
    import IETF_RFC_9525
    import Testing

    extension Allocations {
        static let generalName = IETF.RFC.`5280`.GeneralName.dNSName("www.example.com")
        static let subjectAlternativeName = IETF.RFC.`5280`.SubjectAlternativeName([generalName])

        @Test
        func `Reference.matches(_: GeneralName) makes no allocation`() throws(IETF.RFC.`1123`.Domain.Error) {
            let reference = IETF.RFC.`9525`.Reference.dns(try IETF.RFC.`1123`.Domain("www.example.com"))
            Self.record("IETF.RFC.`9525`.Reference.matches(_: IETF.RFC.`5280`.GeneralName)", expected: 0) {
                Benchmark.consume(reference.matches(Self.generalName))
            }
        }

        @Test
        func `Reference.matches(_: SubjectAlternativeName) makes no allocation`() throws(IETF.RFC.`1123`.Domain.Error) {
            let reference = IETF.RFC.`9525`.Reference.dns(try IETF.RFC.`1123`.Domain("www.example.com"))
            Self.record(
                "IETF.RFC.`9525`.Reference.matches(_: IETF.RFC.`5280`.SubjectAlternativeName)",
                expected: 0
            ) {
                Benchmark.consume(reference.matches(Self.subjectAlternativeName))
            }
        }
    }
#endif
