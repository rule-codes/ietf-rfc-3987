import IETF_RFC_3987_Test_Support
import Testing

@Suite
struct `IETF.RFC.3987.Laws Tests` {

    @Test
    func `the IRI that a value stands for is a valid IRI`() throws {
        let written: String = "https://example.com/caf\u{E9}?q=\u{4E2D}"
        let iri = try IETF.RFC.`3987`.IRI(written)

        #expect(IETF.RFC.`3987`.Laws.reads(iri))
        #expect(!IETF.RFC.`3987`.Laws.reads(IETF.RFC.`3987`.IRI(stringLiteral: "not an IRI")))
    }
}
