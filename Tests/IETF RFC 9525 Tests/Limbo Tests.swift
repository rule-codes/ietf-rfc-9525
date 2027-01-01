import Standard_Library_Extensions_Test_Support
import Testing

@Suite
struct `Limbo Tests` {
    @Test(.hang)
    func `every certificate path case gives the expected result or is listed with its reason`() async throws {
        let cases = try await Limbo.cases()
        let differing = await withTaskGroup(of: String?.self) { group in
            for test in cases {
                group.addTask {
                    var validation = Limbo.Validation(test)
                    let isValid = validation.failure() == nil
                    return isValid == test.isExpectedValid ? nil : test.id
                }
            }
            var differing: Set<String> = []
            for await id in group.compactMap(\.self) {
                differing.insert(id)
            }
            return differing
        }
        let listed = Set(Limbo.Listing.all.filter(\.isDiffering).flatMap(\.cases))
        let agreeing = Set(Limbo.Listing.all.filter { !$0.isDiffering }.flatMap(\.cases))
        #expect(cases.count == 9810)
        #expect(differing.subtracting(listed).sorted() == [])
        #expect(listed.subtracting(differing).sorted() == [])
        #expect(agreeing.subtracting(cases.map(\.id)).sorted() == [])
    }
}
