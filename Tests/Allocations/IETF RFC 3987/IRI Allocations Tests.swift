#if (os(macOS) || os(Linux)) && !DEBUG
    import ASCII
    import Benchmark
    import Binary
    import Foundation
    import IETF_RFC_3987
    import Testing

    extension Allocations {
        typealias IRI = IETF.RFC.`3987`.IRI
        static let long: IRI = "https://example.com/a/b/../c/./d?q=1#top"

        @Test
        func `IRI from bytes and into a buffer`() {
            let bytes: [Byte] = Array(Self.long.value.utf8).map { Byte($0) }
            Self.record("IETF.RFC.`3987`.IRI.init(ascii:)", expected: 2) {
                do { Benchmark.consume(try IRI(ascii: bytes)) } catch {}
            }
            var ascii: [ASCII.Code] = []
            ascii.reserveCapacity(64)
            var binary: [Byte] = []
            binary.reserveCapacity(64)
            Self.record("IETF.RFC.`3987`.IRI.serialize(_:into:)", expected: 0) {
                IRI.serialize(Self.long, into: &ascii)
                IRI.serialize(Self.long, into: &binary)
                Benchmark.consume(ascii.count + binary.count)
                ascii.removeAll(keepingCapacity: true)
                binary.removeAll(keepingCapacity: true)
            }
        }

        @Test
        func `IRI path and reference`() throws {
            let path = try IRI.Path("/a/b/../c/./d")
            let reference = try IRI.Reference("../c/d?q=1")
            Self.record("IETF.RFC.`3987`.IRI.Path.description", expected: 1) {
                Benchmark.consume(path.description)
            }
            Self.record("IETF.RFC.`3987`.IRI.Reference.description", expected: 1) {
                Benchmark.consume(reference.description)
            }
            Self.record("IETF.RFC.`3987`.removeDotSegments(from:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`3987`.removeDotSegments(from: path))
            }
        }

        @Test
        func `IRI through Codable`() throws {
            let encoder = JSONEncoder()
            let decoder = JSONDecoder()
            let data = try encoder.encode(Self.long)
            Self.record("IETF.RFC.`3987`.IRI.encode(to:)", expected: 6) {
                do { Benchmark.consume(try encoder.encode(Self.long)) } catch {}
            }
            Self.record("IETF.RFC.`3987`.IRI.init(from:)", expected: 7) {
                do { Benchmark.consume(try decoder.decode(IRI.self, from: data)) } catch {}
            }
        }
    }
#endif
