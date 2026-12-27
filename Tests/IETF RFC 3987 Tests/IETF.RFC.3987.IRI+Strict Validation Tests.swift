import Testing

@testable import IETF_RFC_3987

extension `IETF.RFC.3987.IRI Tests` {
    @Suite struct `Strict Validation` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `IETF.RFC.3987.IRI Tests`.`Strict Validation`.Unit {
    @Test
    func `authority with userinfo port query and fragment passes strict mode`() {
        #expect(
            IETF.RFC.`3987`.isValidIRI(
                "https://user:pass@example.com:8080/path?q=1&r=2#frag",
                mode: .strict
            )
        )
    }

    @Test(arguments: ["https://example.com", "https://example.com/p?next=/a/b?c", "svn+ssh://example.com/p", "z39.50r://example.com"])
    func `an authority alone, a query with a slash and a scheme with digits and signs pass strict mode`(_ text: String) {
        #expect(IETF.RFC.`3987`.isValidIRI(text, mode: .strict))
    }

    @Test(arguments: ["my_app://example.com", "寿://example.com", "1a://example.com"])
    func `a scheme with other characters is rejected by strict mode`(_ text: String) {
        #expect(!IETF.RFC.`3987`.isValidIRI(text, mode: .strict))
    }

    @Test
    func `IPv6 literal authority passes strict mode`() {
        #expect(IETF.RFC.`3987`.isValidIRI("https://[::1]:8080/path", mode: .strict))
    }

    @Test
    func `well formed percent encoding passes strict mode`() {
        #expect(IETF.RFC.`3987`.isValidIRI("https://example.com/hello%20world", mode: .strict))
    }

    @Test
    func `Unicode ucschar range passes strict mode`() {
        #expect(IETF.RFC.`3987`.isValidIRI("https://example.com/寿司", mode: .strict))
    }

    @Test
    func `validating initializer accepts a strict mode parameter`() throws {
        let iri = try IETF.RFC.`3987`.IRI("https://example.com/寿司", mode: .strict)
        #expect(iri.value == "https://example.com/寿司")
    }

    @Test
    func `validating initializer still defaults to lenient mode`() throws {

        let iri = IETF.RFC.`3987`.IRI("https://example.com/hello world")
        #expect(iri.value == "https://example.com/hello world")
    }
}

extension `IETF.RFC.3987.IRI Tests`.`Strict Validation`.`Edge Case` {
    @Test(arguments: [
        "http://us|er@h/", "http://h/?a|b", "http://h/?\u{FFFE}", "http://h/#\u{E000}", "http://h/#a|b", "http://h/\u{80}",
    ])
    func `a character outside the component it stands in is rejected by strict mode`(_ text: String) {
        #expect(!IETF.RFC.`3987`.isValidIRI(text, mode: .strict))
    }

    @Test
    func `a private-use character is told from its neighbours`() {
        #expect(IETF.RFC.`3987`.Grammar.isIPrivate("\u{E000}"))
        #expect(IETF.RFC.`3987`.Grammar.isIPrivate("\u{10FFFD}"))
        #expect(!IETF.RFC.`3987`.Grammar.isIPrivate("\u{F900}"))
        #expect(!IETF.RFC.`3987`.Grammar.isIPrivate("\u{10FFFE}"))
    }

    @Test
    func `unescaped backslash is rejected by strict mode`() {
        #expect(!IETF.RFC.`3987`.isValidIRI("https://example.com/path\\backslash", mode: .strict))
    }

    @Test
    func `unescaped angle brackets are rejected by strict mode`() {
        #expect(!IETF.RFC.`3987`.isValidIRI("https://example.com/path<script>", mode: .strict))
    }

    @Test
    func `unescaped braces are rejected by strict mode`() {
        #expect(!IETF.RFC.`3987`.isValidIRI("https://example.com/a{b}c", mode: .strict))
    }

    @Test
    func `malformed percent encoding is rejected by strict mode`() {
        #expect(!IETF.RFC.`3987`.isValidIRI("https://example.com/hello%2world", mode: .strict))
    }

    @Test
    func `truncated percent encoding is rejected by strict mode`() {
        #expect(!IETF.RFC.`3987`.isValidIRI("https://example.com/hello%2", mode: .strict))
    }

    @Test
    func `validating initializer rejects strict-mode violations that lenient mode accepts`() {
        #expect(throws: IETF.RFC.`3987`.IRI.Error.self) {
            try IETF.RFC.`3987`.IRI("https://example.com/hello world", mode: .strict)
        }
    }
}
