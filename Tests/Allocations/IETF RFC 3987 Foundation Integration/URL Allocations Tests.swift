#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Foundation
    import IETF_RFC_3987
    import IETF_RFC_3987_Foundation_Integration
    import Testing

    extension Allocations {
        static let iri: IETF.RFC.`3987`.IRI = "HTTPS://Example.COM:443/a/b/../c?q=1"
        static let url = URL(string: "https://example.com/a/c?q=1")

        @Test
        func `IRI and URL`() throws {
            let url = try #require(Self.url)
            Self.record("URL.init(iri:)", expected: 1) {
                do { Benchmark.consume(try URL(iri: Self.iri)) } catch {}
            }
            Self.record("IETF.RFC.`3987`.IRI.uriString", expected: 1) {
                Benchmark.consume(Self.iri.uriString)
            }
            Self.record("IETF.RFC.`3987`.IRI.init(url:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`3987`.IRI(url: url))
            }
            Self.record("IETF.RFC.`3987`.IRI.normalized()", expected: 1) {
                Benchmark.consume(Self.iri.normalized())
            }
            Self.record("URL.iri", expected: 0) {
                Benchmark.consume(url.iri)
            }
            Self.record("IETF.RFC.`3987`.isValidHTTP(_:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`3987`.isValidHTTP(url))
            }
        }
    }
#endif
