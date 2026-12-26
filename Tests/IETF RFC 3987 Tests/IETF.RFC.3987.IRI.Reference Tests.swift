import IETF_RFC_3987
import Testing

enum `IETF.RFC.3987.IRI.Reference Tests` {}

extension `IETF.RFC.3987.IRI.Reference Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `IETF.RFC.3987.IRI.Reference Tests`.Test.Unit {

    @Test(arguments: [
        "https://example.com/寿司?q=1#f",
        "urn:cdx:3e671687-395b-41f5-a30f-a58921a69b79/1#component",
        "mailto:jane@example.com",
    ])
    func `an absolute IRI is an IRI reference`(text: String) throws {
        #expect(try IETF.RFC.`3987`.IRI.Reference(text).value == text)
    }

    @Test(arguments: [
        "",
        "docs/寿司.html",
        "/path?query#fragment",
        "//example.com:8080/path",
        "../up/one",
        "?query",
        "#fragment",
        "a/b:c",
        "%E5%AF%BF%E5%8F%B8",
    ])
    func `a relative reference is an IRI reference`(text: String) throws {
        #expect(try IETF.RFC.`3987`.IRI.Reference(text).value == text)
        #expect(try IETF.RFC.`3987`.IRI.Reference(text).description == text)
    }

    @Test(arguments: [
        "https://example.com/寿司?q=1#f",
        "urn:oasis:names:tc:xliff:document:2.0",
    ])
    func `an IRI is the reference that spells it`(text: String) throws {
        let iri = try IETF.RFC.`3987`.IRI(text)
        #expect(IETF.RFC.`3987`.IRI.Reference(iri: iri) == (try IETF.RFC.`3987`.IRI.Reference(text)))
    }
}

extension `IETF.RFC.3987.IRI.Reference Tests`.Test.`Edge Case` {

    @Test
    func `a colon in the first segment makes it an absolute IRI with a scheme`() {
        #expect(throws: IETF.RFC.`3987`.IRI.Error.invalidIRI("1a:b")) { try IETF.RFC.`3987`.IRI.Reference("1a:b") }
        #expect(IETF.RFC.`3987`.isValidIRIReference("a:b"))
    }

    @Test
    func `white space and controls are refused`() {
        #expect(!IETF.RFC.`3987`.isValidIRIReference("docs/a b"))
        #expect(!IETF.RFC.`3987`.isValidIRIReference("docs/a\u{7}b"))
    }

    @Test
    func `malformed percent encoding is refused`() {
        #expect(!IETF.RFC.`3987`.isValidIRIReference("docs/%zz"))
    }

    @Test
    func `a second number sign is refused`() {
        #expect(!IETF.RFC.`3987`.isValidIRIReference("#a#b"))
    }

    @Test
    func `private-use characters are allowed in the query only`() {
        #expect(IETF.RFC.`3987`.isValidIRIReference("?\u{E000}"))
        #expect(!IETF.RFC.`3987`.isValidIRIReference("/\u{E000}"))
    }
}

extension `IETF.RFC.3987.IRI.Reference Tests`.Test.`Edge Case` {

    @Test(arguments: [
        "http://example.com:/p",
        "http://example.com:99999",
        "http://user:pass@example.com:80",
        "http://[2001:db8::7]:80/c",
        "http://[::ffff:192.0.2.1]",
        "http://[v7.a:b]/",
        "//寿司.example/p",
        "file:///etc/hosts",
    ])
    func `an authority of RFC 3987 section 2.2 is read`(text: String) {
        #expect(IETF.RFC.`3987`.isValidIRIReference(text))
    }

    @Test(arguments: [
        "http://examp:le.co/n",
        "http://a@b@c/",
        "http://[bad",
        "http://[2001:db8::7]x/",
        "http://[example.com]/",
        "http://a]b/",
        "//host:8x",
    ])
    func `an authority that RFC 3987 section 2.2 does not derive is refused`(text: String) {
        #expect(!IETF.RFC.`3987`.isValidIRIReference(text))
        #expect(!IETF.RFC.`3987`.isValidIRI(text, mode: .strict))
    }
}
