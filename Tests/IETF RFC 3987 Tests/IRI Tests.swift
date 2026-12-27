import Foundation
import Testing

@testable import IETF_RFC_3987
@testable import IETF_RFC_3987_Foundation_Integration

enum `IRI Tests` {}

extension `IRI Tests` {
    @Suite
    struct `IRI Validation` {

        @Test
        func `Valid HTTP IRI`() {
            #expect(IETF.RFC.`3987`.isValidIRI("https://example.com"))
            #expect(IETF.RFC.`3987`.isValidIRI("http://example.com/path"))
            #expect(IETF.RFC.`3987`.isValidIRI("https://example.com:8080/path?query=value"))
        }

        @Test
        func `Valid HTTPS IRI`() {
            #expect(IETF.RFC.`3987`.isValidHTTP("https://example.com"))
            #expect(IETF.RFC.`3987`.isValidHTTP("http://example.com"))
            #expect(!IETF.RFC.`3987`.isValidHTTP("ftp://example.com"))
        }

        @Test
        func `Valid URN IRI`() {
            #expect(IETF.RFC.`3987`.isValidIRI("urn:uuid:f81d4fae-7dec-11d0-a765-00a0c91e6bf6"))
            #expect(IETF.RFC.`3987`.isValidIRI("urn:isbn:0451450523"))
        }

        @Test
        func `Valid mailto IRI`() {
            #expect(IETF.RFC.`3987`.isValidIRI("mailto:user@example.com"))
        }

        @Test
        func `Invalid IRI - no scheme`() {
            #expect(!IETF.RFC.`3987`.isValidIRI("example.com"))
            #expect(!IETF.RFC.`3987`.isValidIRI("/path/to/resource"))
        }

        @Test
        func `Invalid IRI - empty string`() {
            #expect(!IETF.RFC.`3987`.isValidIRI(""))
        }

        @Test
        func `Unicode characters in IRI`() {
            #expect(IETF.RFC.`3987`.isValidIRI("https://example.com/寿司"))
            #expect(IETF.RFC.`3987`.isValidIRI("https://例え.jp"))
        }
    }
}

extension `IRI Tests` {
    @Suite
    struct `IRI Creation` {

        @Test
        func `Create IRI from string literal`() {
            let iri: IETF.RFC.`3987`.IRI = "https://example.com"
            #expect(iri.value == "https://example.com")
            #expect(iri.description == "https://example.com")
            #expect(iri.debugDescription == "IRI(\"https://example.com\")")
        }

        @Test
        func `Create IRI from a raw value`() {
            #expect(IETF.RFC.`3987`.IRI(rawValue: "https://example.com")?.rawValue == "https://example.com")
            #expect(IETF.RFC.`3987`.IRI(rawValue: "example.com") == nil)
        }
    }
}

extension `IRI Tests` {
    @Suite
    struct `IRI Normalization` {

        @Test
        func `Normalize scheme to lowercase`() {
            let iri: IETF.RFC.`3987`.IRI = "HTTPS://example.com"
            let normalized = iri.normalized()
            #expect(normalized.value.hasPrefix("https://"))
        }

        @Test
        func `Normalize host to lowercase`() {
            let iri: IETF.RFC.`3987`.IRI = "https://EXAMPLE.COM"
            let normalized = iri.normalized()
            #expect(normalized.value.contains("example.com"))
        }

        @Test
        func `Remove default HTTP port`() {
            let iri: IETF.RFC.`3987`.IRI = "http://example.com:80/path"
            let normalized = iri.normalized()
            #expect(!normalized.value.contains(":80"))
        }

        @Test
        func `Remove default HTTPS port`() {
            let iri: IETF.RFC.`3987`.IRI = "https://example.com:443/path"
            let normalized = iri.normalized()
            #expect(!normalized.value.contains(":443"))
        }

        @Test
        func `Keep non-default port`() {
            let iri: IETF.RFC.`3987`.IRI = "https://example.com:8080/path"
            let normalized = iri.normalized()
            #expect(normalized.value.contains(":8080"))
        }

        @Test
        func `Remove dot segments from path`() {
            let iri: IETF.RFC.`3987`.IRI = "https://example.com/a/b/c/./../../g"
            let normalized = iri.normalized()
            #expect(normalized.value.contains("/a/g"))
        }

        @Test
        func `Remove leading dot segment`() {
            let iri: IETF.RFC.`3987`.IRI = "https://example.com/./a/b"
            let normalized = iri.normalized()
            #expect(normalized.value.contains("/a/b"))
        }

        @Test
        func `Remove double dot segments`() {
            let iri: IETF.RFC.`3987`.IRI = "https://example.com/a/../b"
            let normalized = iri.normalized()
            #expect(normalized.value.contains("/b"))
            #expect(!normalized.value.contains("/a/"))
        }

        @Test
        func `Normalization keeps non-ASCII text unencoded`() {
            let iri: IETF.RFC.`3987`.IRI = "HTTPS://例え.JP:443/寿司/./ネタ/../メニュー?q=鮪#章"
            #expect(iri.normalized().value == "https://例え.jp/寿司/メニュー?q=鮪#章")
        }

        @Test
        func `Normalization keeps IPv6 host and non-default port`() {
            let iri: IETF.RFC.`3987`.IRI = "http://User@[2001:DB8::1]:8080/a/../b"
            #expect(iri.normalized().value == "http://User@[2001:db8::1]:8080/b")
        }

        @Test
        func `Normalization adds root path to empty HTTP path`() {
            let iri: IETF.RFC.`3987`.IRI = "http://example.com:80?x=1"
            #expect(iri.normalized().value == "http://example.com/?x=1")
        }

        @Test
        func `Normalization leaves rootless path intact`() {
            let iri: IETF.RFC.`3987`.IRI = "URN:isbn:0451450523"
            #expect(iri.normalized().value == "urn:isbn:0451450523")
        }

        @Test(arguments: [
            ("no scheme", "no scheme"), ("FTP://Host:21/a", "ftp://host/a"), ("ftp://h", "ftp://h"),
            ("https://h:80", "https://h:80/"), ("http://h:443", "http://h:443/"), ("x://h:80/", "x://h:80/"),
            ("http://h:/a", "http://h/a"), ("http://U:P@H:80/", "http://U:P@h/"), ("http://[::A]:80", "http://[::a]/"),
            ("http://[::A]", "http://[::a]/"), ("http://[::A", "http://[::a/"), ("http://h?\u{301}/../x", "http://h/?\u{301}/../x"),
            ("http://h#A:80@b", "http://h/#A:80@b"), ("file:/a/../B", "file:/B"),
        ])
        func `Normalization writes this exact text`(iri: String, result: String) {
            #expect(IETF.RFC.`3987`.IRI(stringLiteral: iri).normalized().value == result)
        }
    }
}

extension `IRI Tests` {
    @Suite
    struct `IRI to URI Conversion` {

        @Test
        func `Convert simple IRI to URI`() {
            let iri: IETF.RFC.`3987`.IRI = "https://example.com/path"
            let uri = iri.uriString
            #expect(uri == "https://example.com/path")
        }

        @Test
        func `Convert IRI with spaces`() {
            let iri: IETF.RFC.`3987`.IRI = "https://example.com/hello%20world"
            let uri = iri.uriString
            #expect(uri.contains("%20"))
        }

        @Test
        func `A URL takes an IRI as it is, or percent-encoded where Foundation refuses it`() throws {
            #expect(try URL(iri: "https://example.com/a?q=1").absoluteString == "https://example.com/a?q=1")
            #expect(try URL(iri: "http://a|b/").absoluteString == "http://a%7Cb/")
        }

        @Test
        func `Percent-encoding a refused IRI keeps its escapes, its query and its fragment`() throws {
            #expect(try URL(iri: "http://a|b/%20?q#f").absoluteString == "http://a%7Cb/%20?q#f")
        }

        @Test
        func `An IRI that no URL can hold is its own URI text`() {
            #expect(IETF.RFC.`3987`.IRI("http://[bad").uriString == "http://[bad")
            #expect(!IETF.RFC.`3987`.isValidHTTP(IETF.RFC.`3987`.IRI("http://[bad")))
        }

        @Test
        func `An IRI that no URL can hold is refused`() {
            #expect(throws: IETF.RFC.`3987`.IRI.Error.invalidIRI("http://[bad")) { try URL(iri: "http://[bad") }
        }
    }
}

extension `IRI Tests` {
    @Suite
    struct `URL Conformance to IRI.Representable` {

        @Test
        func `URL conforms to IRI.Representable`() {
            let url = URL(string: "https://example.com/path")!
            let iri: any IETF.RFC.`3987`.IRI.Representable = url
            #expect(iri.iriString == "https://example.com/path")
        }

        @Test
        func `URL with Unicode characters`() {

            let url = URL(string: "https://example.com/寿司")!
            #expect(url.iriString.contains("%E5%AF%BF%E5%8F%B8"))
        }

        @Test
        func `URL can be validated as HTTP IRI`() {
            let httpURL = URL(string: "https://example.com")!
            let ftpURL = URL(string: "ftp://example.com")!

            #expect(IETF.RFC.`3987`.isValidHTTP(httpURL))
            #expect(!IETF.RFC.`3987`.isValidHTTP(ftpURL))
        }
    }
}
