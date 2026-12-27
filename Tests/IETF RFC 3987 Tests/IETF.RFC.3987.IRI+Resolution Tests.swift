import IETF_RFC_3987
import Testing

@Suite struct `IETF.RFC.3987.IRI+Resolution Tests` {

    @Test(arguments: [
        ("g:h", "g:h"), ("g", "http://a/b/c/g"), ("./g", "http://a/b/c/g"), ("g/", "http://a/b/c/g/"),
        ("/g", "http://a/g"), ("//g", "http://g"), ("?y", "http://a/b/c/d;p?y"), ("g?y", "http://a/b/c/g?y"),
        ("#s", "http://a/b/c/d;p?q#s"), ("g#s", "http://a/b/c/g#s"), ("g?y#s", "http://a/b/c/g?y#s"),
        (";x", "http://a/b/c/;x"), ("g;x", "http://a/b/c/g;x"), ("g;x?y#s", "http://a/b/c/g;x?y#s"),
        ("", "http://a/b/c/d;p?q"), (".", "http://a/b/c/"), ("./", "http://a/b/c/"), ("..", "http://a/b/"),
        ("../", "http://a/b/"), ("../g", "http://a/b/g"), ("../..", "http://a/"), ("../../", "http://a/"),
        ("../../g", "http://a/g"),
    ])
    func `the normal examples of RFC 3986 section 5.4.1 resolve`(reference: String, result: String) throws {
        let base = IETF.RFC.`3987`.IRI(stringLiteral: "http://a/b/c/d;p?q")
        #expect(base.resolve(try IETF.RFC.`3987`.IRI.Reference(reference)).value == result)
    }

    @Test(arguments: [
        ("../../../g", "http://a/g"), ("/./g", "http://a/g"), ("/../g", "http://a/g"), ("g.", "http://a/b/c/g."),
        ("..g", "http://a/b/c/..g"), ("./../g", "http://a/b/g"), ("g/./h", "http://a/b/c/g/h"),
        ("g/../h", "http://a/b/c/h"), ("g;x=1/../y", "http://a/b/c/y"), ("g?y/../x", "http://a/b/c/g?y/../x"),
        ("g#s/../x", "http://a/b/c/g#s/../x"), ("http:g", "http:g"),
    ])
    func `the abnormal examples of RFC 3986 section 5.4.2 resolve`(reference: String, result: String) throws {
        let base = IETF.RFC.`3987`.IRI(stringLiteral: "http://a/b/c/d;p?q")
        #expect(base.resolve(try IETF.RFC.`3987`.IRI.Reference(reference)).value == result)
    }

    @Test
    func `a base without a path gets one, and characters outside ASCII stay as they are`() throws {
        let base = IETF.RFC.`3987`.IRI(stringLiteral: "https://例え.jp")
        #expect(base.resolve(try IETF.RFC.`3987`.IRI.Reference("寿司?q=é")).value == "https://例え.jp/寿司?q=é")
    }

    @Test
    func `a base whose path has no slash gives its whole path to the reference`() throws {
        let base: IETF.RFC.`3987`.IRI = "urn:isbn"
        #expect(base.resolve(try IETF.RFC.`3987`.IRI.Reference("issn")).value == "urn:issn")
    }
}
