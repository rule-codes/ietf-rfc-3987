import ASCII
public import IETF_RFC

extension IETF.RFC {
    public enum `3987` {}
}

extension IETF.RFC.`3987` {

    public static func isValidIRI(_ string: String, mode: ValidationMode = .lenient) -> Bool {

        guard mode == .strict else { return string.firstIndex(of: ":").map { $0 != string.startIndex } == true }

        let utf8 = string.utf8
        guard let colon = utf8.firstIndex(of: UInt8(ascii: ":")), string[colon...].first == ":",
            let first = utf8.first, ASCII.Classification.isLetter(first)
        else { return false }

        let isScheme = utf8[..<colon].allSatisfy { byte in
            ASCII.Classification.isLetter(byte) || ASCII.Classification.isDigit(byte)
                || byte == UInt8(ascii: "+") || byte == UInt8(ascii: "-") || byte == UInt8(ascii: ".")
        }
        guard isScheme else { return false }

        return Grammar.isValidHierarchy(string[utf8.index(after: colon)...])
    }

    public static func isValidHTTP(_ string: String) -> Bool {
        guard isValidIRI(string) else { return false }

        guard let colon = string.firstIndex(of: ":") else { return false }
        let scheme = string[..<colon].lowercased()
        return scheme == "http" || scheme == "https"
    }
}
