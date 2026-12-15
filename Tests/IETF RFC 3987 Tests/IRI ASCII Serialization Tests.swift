import Testing

@testable import IETF_RFC_3987

enum `IRI ASCII Serialization Tests` {}

extension `IRI ASCII Serialization Tests` {
    @Suite
    struct `IRI into ASCII codes` {

        @Test
        func `octets of 0x80 or more are percent-encoded`() throws {
            let value = "https://example.com/\u{80}\u{FF}é"
            let iri = try IETF.RFC.`3987`.IRI(value)
            let text = String(decoding: iri.codes.map(\.underlying), as: UTF8.self)
            #expect(text == "https://example.com/%C2%80%C3%BF%C3%A9")
        }

        @Test
        func `an ASCII IRI is written as it is`() throws {
            let value = "https://example.com/a?q=1#top"
            let iri = try IETF.RFC.`3987`.IRI(value)
            let text = String(decoding: iri.codes.map(\.underlying), as: UTF8.self)
            #expect(text == "https://example.com/a?q=1#top")
        }
    }
}
