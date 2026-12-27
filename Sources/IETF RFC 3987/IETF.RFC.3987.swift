import ASCII
public import IETF_RFC

extension IETF.RFC {
    public enum `3987` {}
}

extension IETF.RFC.`3987` {

    public static func isValidIRI(_ string: String, mode: ValidationMode = .lenient) -> Bool {

        guard let colon = string.utf8.firstIndex(of: UInt8(ascii: ":")) else { return false }
        guard mode == .strict else { return colon != string.startIndex }
        guard let first = string.utf8.first, ASCII.Classification.isLetter(first) else { return false }

        let isScheme = string[..<colon].utf8.allSatisfy { byte in
            ASCII.Classification.isLetter(byte) || ASCII.Classification.isDigit(byte)
                || byte == UInt8(ascii: "+") || byte == UInt8(ascii: "-") || byte == UInt8(ascii: ".")
        }
        guard isScheme else { return false }

        return Grammar.isValidHierarchy(Substring(string[colon...].utf8.dropFirst()))
    }

    public static func isValidHTTP(_ string: String) -> Bool {
        guard let colon = string.utf8.firstIndex(of: UInt8(ascii: ":")) else { return false }
        let scheme = string[..<colon].lowercased()
        return scheme == "http" || scheme == "https"
    }
}
