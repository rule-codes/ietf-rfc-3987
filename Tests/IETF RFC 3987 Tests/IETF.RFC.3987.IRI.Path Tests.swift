import IETF_RFC_3987
import Testing

@Suite
struct `IETF.RFC.3987.IRI.Path Tests` {

    @Test
    func `A path may hold non-ASCII and may be empty`() throws {
        #expect(try IETF.RFC.`3987`.IRI.Path("/a/寿司").value == "/a/寿司")
        #expect(try IETF.RFC.`3987`.IRI.Path("/a/寿司").description == "/a/寿司")
        #expect(try IETF.RFC.`3987`.IRI.Path("").value.isEmpty)
    }

    @Test(arguments: ["/a b", "/a%zz", "/a?b", "/a#b"])
    func `Anything outside ipath is refused`(text: String) {
        #expect(throws: IETF.RFC.`3987`.IRI.Error.invalidPath(text)) {
            _ = try IETF.RFC.`3987`.IRI.Path(text)
        }
    }

    @Test
    func `Dot segments are removed around non-ASCII`() throws {
        #expect(IETF.RFC.`3987`.removeDotSegments(from: try IETF.RFC.`3987`.IRI.Path("/a/寿司/../b")).value == "/a/b")
    }

    @Test(arguments: [
        ("", ""), ("a", "a"), ("/", "/"), (".", ""), ("..", ""), ("/.", "/"), ("/..", "/"), ("./a", "a"), ("../a", "a"),
        ("/./a", "/a"), ("/a/.", "/a/"), ("/a/..", "/"), ("/a/b/..", "/a/"), ("/a/../b", "/b"), ("a/../b", "/b"),
        ("a/..", "/"), ("/../../a", "/a"), ("/a//../b", "/a/b"), ("mid/content=5/../6", "mid/6"),
        ("/a/b/c/./../../g", "/a/g"), ("/a/\u{301}b/..", "/a/"), ("/.a/..b/...", "/.a/..b/..."),
    ])
    func `Dot segments go as RFC 3986 section 5.2.4 states`(path: String, result: String) throws {
        #expect(IETF.RFC.`3987`.removeDotSegments(from: try IETF.RFC.`3987`.IRI.Path(path)).value == result)
    }
}
