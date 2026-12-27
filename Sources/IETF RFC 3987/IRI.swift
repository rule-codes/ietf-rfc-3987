public import ASCII
public import ASCII_Grammar
public import Binary

extension IETF.RFC.`3987` {

    public struct IRI: Hashable {

        public let value: String

        @_spi(Internal)
        public init(__unchecked: Void, value: String) {
            self.value = value
        }

        public init(
            _ value: String,
            mode: IETF.RFC.`3987`.ValidationMode = .lenient
        ) throws(Error) {
            guard !value.isEmpty else {
                throw Error.empty
            }
            guard IETF.RFC.`3987`.isValidIRI(value, mode: mode) else {
                throw Error.invalidIRI(value)
            }
            self.init(__unchecked: (), value: value)
        }
    }
}

#if !hasFeature(Embedded)
    extension IETF.RFC.`3987`.IRI: Codable {

        public init(from decoder: any Decoder) throws {
            let container = try decoder.singleValueContainer()
            let string = try container.decode(String.self)
            do throws(IETF.RFC.`3987`.IRI.Error) {
                try self.init(string)
            } catch {
                throw DecodingError.dataCorruptedError(
                    in: container,
                    debugDescription: error.description
                )
            }
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(value)
        }
    }
#endif

extension IETF.RFC.`3987`.IRI: Swift::RawRepresentable, ASCII.Serializable, Binary.Serializable {

    public var rawValue: String {
        value
    }

    public init?(rawValue: String) {
        do throws(IETF.RFC.`3987`.IRI.Error) {
            try self.init(rawValue)
        } catch {
            return nil
        }
    }

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == ASCII.Code {
        for byte in value.value.utf8 {
            guard byte >= 0x80 else {
                buffer.append(ASCII.Code(byte))
                continue
            }
            buffer.append(.percentSign)
            if let high = ASCII.Hexadecimal.code(byte >> 4),
                let low = ASCII.Hexadecimal.code(byte & 0x0F)
            {
                buffer.append(high)
                buffer.append(low)
            }
        }
    }

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        for byte in value.value.utf8 {
            buffer.append(Byte(byte))
        }
    }
}

extension IETF.RFC.`3987`.IRI: ASCII.Parseable {

    public init<Bytes: Swift::Collection>(
        ascii bytes: Bytes
    ) throws(Error) where Bytes.Element == Byte {
        guard !bytes.isEmpty else {
            throw Error.empty
        }
        let string = String(decoding: bytes, as: UTF8.self)

        try self.init(string)
    }
}

extension IETF.RFC.`3987` {

    public static func removeDotSegments(from path: IETF.RFC.`3987`.IRI.Path) -> IETF.RFC.`3987`.IRI.Path {
        IETF.RFC.`3987`.IRI.Path(removingDotSegmentsFrom: path.value)
    }
}

extension IETF.RFC.`3987`.IRI.Path {

    @_spi(Internal)
    public init(removingDotSegmentsFrom value: String) {
        var input = Substring(value)
        var output = ""
        output.reserveCapacity(value.utf8.count)

        while !input.isEmpty {
            let bytes = input.utf8
            if bytes.starts(with: "../".utf8) {
                input = Substring(bytes.dropFirst(3))
            } else if bytes.starts(with: "./".utf8) || bytes.starts(with: "/./".utf8) {
                input = Substring(bytes.dropFirst(2))
            } else if input == "/." {
                input = "/"
            } else if bytes.starts(with: "/../".utf8) {
                input = Substring(bytes.dropFirst(3))
                Self.removeLastSegment(of: &output)
            } else if input == "/.." {
                input = "/"
                Self.removeLastSegment(of: &output)
            } else if input == "." || input == ".." {
                input = ""
            } else {
                if bytes.first == UInt8(ascii: "/") {
                    output += "/"
                    input = Substring(bytes.dropFirst())
                }
                output += IETF.RFC.`3987`.Grammar.cut(&input) { $0 == UInt8(ascii: "/") }
            }
        }

        self.init(__unchecked: (), value: output)
    }

    private static func removeLastSegment(of output: inout String) {
        guard let slash = output.utf8.lastIndex(of: UInt8(ascii: "/")) else {
            output = ""
            return
        }
        output.removeSubrange(slash...)
    }
}

extension IETF.RFC.`3987`.IRI.Representable {

    public var iriString: String {
        iri.value
    }
}

extension IETF.RFC.`3987`.IRI: IETF.RFC.`3987`.IRI.Representable {
    public var iri: IETF.RFC.`3987`.IRI {
        self
    }
}

extension IETF.RFC.`3987`.IRI: ExpressibleByStringLiteral {

    public init(stringLiteral value: String) {
        self.init(__unchecked: (), value: value)
    }
}

extension IETF.RFC.`3987`.IRI: CustomStringConvertible {
    public var description: String {
        value
    }
}

extension IETF.RFC.`3987`.IRI: CustomDebugStringConvertible {
    public var debugDescription: String {
        "IRI(\"\(value)\")"
    }
}
