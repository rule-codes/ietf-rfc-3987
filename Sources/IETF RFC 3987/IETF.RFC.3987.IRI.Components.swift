extension IETF.RFC.`3987`.IRI {

    struct Components {
        var scheme: Substring?
        var authority: Substring?
        var segments: String
        var query: Substring?
        var fragment: Substring?

        init(_ text: String) {
            var rest = Substring(text)
            if let mark = rest.firstIndex(of: "#") {
                fragment = rest[mark...].dropFirst()
                rest = rest[..<mark]
            }
            if let mark = rest.firstIndex(of: "?") {
                query = rest[mark...].dropFirst()
                rest = rest[..<mark]
            }
            if let colon = rest.firstIndex(of: ":"), !rest[..<colon].contains("/") {
                scheme = rest[..<colon]
                rest = rest[colon...].dropFirst()
            }
            if rest.hasPrefix("//") {
                rest = rest.dropFirst(2)
                let end = rest.firstIndex(of: "/") ?? rest.endIndex
                authority = rest[..<end]
                rest = rest[end...]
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
        guard let slash = segments.lastIndex(of: "/") else { return reference }
        return segments[...slash] + reference
    }
}
