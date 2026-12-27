extension IETF.RFC.`3987`.IRI {

    struct Components {
        var scheme: Substring?
        var authority: Substring?
        var segments: String
        var query: Substring?
        var fragment: Substring?

        init(_ text: String) {
            var rest = Substring(text)
            if let mark = rest.utf8.firstIndex(of: UInt8(ascii: "#")) {
                fragment = Substring(rest[mark...].utf8.dropFirst())
                rest = rest[..<mark]
            }
            if let mark = rest.utf8.firstIndex(of: UInt8(ascii: "?")) {
                query = Substring(rest[mark...].utf8.dropFirst())
                rest = rest[..<mark]
            }
            if let colon = rest.utf8.firstIndex(of: UInt8(ascii: ":")),
                !rest[..<colon].utf8.contains(UInt8(ascii: "/"))
            {
                scheme = rest[..<colon]
                rest = Substring(rest[colon...].utf8.dropFirst())
            }
            if rest.utf8.starts(with: "//".utf8) {
                rest = Substring(rest.utf8.dropFirst(2))
                authority = IETF.RFC.`3987`.Grammar.cut(&rest) { $0 == UInt8(ascii: "/") }
            }
            segments = String(rest)
        }
    }
}

extension IETF.RFC.`3987`.IRI.Components {

    var text: String {
        var text = ""
        if let scheme { text += "\(scheme):" }
        if let authority { text += "//\(authority)" }
        text += segments
        if let query { text += "?\(query)" }
        if let fragment { text += "#\(fragment)" }
        return text
    }

    func merged(with reference: String) -> String {
        guard authority == nil || !segments.isEmpty else { return "/\(reference)" }
        guard let slash = segments.utf8.lastIndex(of: UInt8(ascii: "/")) else { return reference }
        return segments[...slash] + reference
    }
}
