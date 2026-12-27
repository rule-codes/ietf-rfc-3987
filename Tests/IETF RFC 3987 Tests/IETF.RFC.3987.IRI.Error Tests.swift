import IETF_RFC_3987
import Testing

@Suite
struct `IETF.RFC.3987.IRI.Error Tests` {

    @Test(arguments: [
        (IETF.RFC.`3987`.IRI.Error.empty, "IRI cannot be empty"),
        (.invalidIRI("a"), "Invalid IRI: 'a'"),
        (.invalidPath("a?b"), "Invalid IRI path: 'a?b'"),
        (.invalidURI("é"), "Invalid URI: 'é'"),
        (.conversionFailed("é"), "Failed to convert IRI: 'é'"),
    ])
    func `an error says what was refused`(error: IETF.RFC.`3987`.IRI.Error, text: String) {
        #expect(error.description == text)
    }
}
