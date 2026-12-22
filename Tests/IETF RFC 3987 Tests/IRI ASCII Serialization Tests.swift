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

        @Test
        func `the bytes of an IRI are its UTF-8 text and read back as the same IRI`() throws {
            let iri: IETF.RFC.`3987`.IRI = "https://example.com/寿司"
            let bytes = [Byte](iri)
            #expect(String(decoding: bytes, as: UTF8.self) == "https://example.com/寿司")
            #expect(try IETF.RFC.`3987`.IRI(ascii: bytes) == iri)
        }

        @Test
        func `no bytes and bytes without a scheme are refused`() {
            #expect(throws: IETF.RFC.`3987`.IRI.Error.empty) { try IETF.RFC.`3987`.IRI(ascii: [Byte]()) }
            #expect(throws: IETF.RFC.`3987`.IRI.Error.invalidIRI("a/b")) {
                try IETF.RFC.`3987`.IRI(ascii: [Byte](utf8: "a/b"))
            }
        }
    }
}
