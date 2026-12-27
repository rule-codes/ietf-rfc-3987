import IETF_RFC_3987
import Testing

@Suite
struct `IETF.RFC.3987 Tests` {

    @Test(arguments: [
        "?\u{301}", "#\u{301}", "/\u{301}", "http:\u{301}", "http://\u{301}.example/", "http://a:80/?\u{301}#\u{301}",
    ])
    func `a combining mark after a delimiter leaves the delimiter in place`(text: String) {
        #expect(IETF.RFC.`3987`.isValidIRIReference(text))
    }

    @Test
    func `a port of digits only is asked of an authority that starts with a combining mark`() {
        #expect(!IETF.RFC.`3987`.isValidIRI("http://\u{301}:8x/", mode: .strict))
    }

    @Test
    func `lenient mode finds a scheme before a combining mark`() {
        #expect(IETF.RFC.`3987`.isValidIRI("a:\u{301}"))
        #expect(IETF.RFC.`3987`.isValidHTTP("http:\u{301}"))
    }

    @Test(arguments: [
        ("?\u{301}", "http://a/b/c?\u{301}"), ("#\u{301}", "http://a/b/c?q#\u{301}"), ("/\u{301}", "http://a/\u{301}"),
        ("//\u{301}/x", "http://\u{301}/x"),
    ])
    func `a reference resolves at the delimiters its bytes show`(reference: String, result: String) throws {
        let base: IETF.RFC.`3987`.IRI = "http://a/b/c?q"
        #expect(base.resolve(try IETF.RFC.`3987`.IRI.Reference(reference)).value == result)
    }
}
