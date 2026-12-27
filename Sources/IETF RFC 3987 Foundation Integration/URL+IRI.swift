public import Foundation
import IETF_RFC_3986
@_spi(Internal) public import IETF_RFC_3987

extension URL {

    public init(iri: IETF.RFC.`3987`.IRI) throws(IETF.RFC.`3987`.IRI.Error) {

        if let url = IETF.RFC.`3987`.IRI.url(iri.value) {
            self = url
            return
        }

        let allowed = IETF.RFC.`3986`.ByteSet.unreserved.union(.reserved).union(IETF.RFC.`3986`.ByteSet(ascii: "%"))
        let encoded = IETF.RFC.`3986`.percentEncode(iri.value.utf8, allowing: allowed)
        guard let url = IETF.RFC.`3987`.IRI.url(String(decoding: encoded, as: UTF8.self)) else {
            throw .invalidIRI(iri.value)
        }

        self = url
    }
}

extension IETF.RFC.`3987`.IRI {

    public var uriString: String {

        guard let url = Self.url(value) else {
            return value
        }

        return url.absoluteString
    }

    fileprivate static func url(_ text: String) -> URL? {
        URL(string: text)
    }

    public init(url: URL) {
        self.init(
            __unchecked: (),
            value: url.absoluteString
        )
    }

    public func normalized() -> IETF.RFC.`3987`.IRI {
        guard let colon = value.utf8.firstIndex(of: UInt8(ascii: ":")) else {
            return self
        }
        let scheme = value[..<colon].lowercased()
        var suffix = Substring(value[colon...].utf8.dropFirst())
        var result = scheme + ":"

        var path = IETF.RFC.`3987`.Grammar.cut(&suffix) { $0 == UInt8(ascii: "?") || $0 == UInt8(ascii: "#") }
        if path.utf8.starts(with: "//".utf8) {
            path = Substring(path.utf8.dropFirst(2))
            let authority = IETF.RFC.`3987`.Grammar.cut(&path) { $0 == UInt8(ascii: "/") }
            result += "//" + Self.normalizedAuthority(authority, scheme: scheme)
            if path.isEmpty, scheme == "http" || scheme == "https" {
                path = "/"
            }
        }

        if path.utf8.first == UInt8(ascii: "/") {
            result += IETF.RFC.`3987`.IRI.Path(removingDotSegmentsFrom: String(path)).value
        } else {
            result += path
        }
        result += suffix

        return IETF.RFC.`3987`.IRI(__unchecked: (), value: result)
    }

    private static func normalizedAuthority(_ authority: Substring, scheme: String) -> String {
        var host = authority
        var result = ""
        if let at = authority.utf8.lastIndex(of: UInt8(ascii: "@")) {
            result += authority[...at]
            host = Substring(authority[at...].utf8.dropFirst())
        }
        if host.utf8.first == UInt8(ascii: "[") {
            result += IETF.RFC.`3987`.Grammar.cut(&host) { $0 == UInt8(ascii: "]") }.lowercased()
        }

        var port: Substring = ""
        if let colon = host.utf8.lastIndex(of: UInt8(ascii: ":")) {
            port = Substring(host[colon...].utf8.dropFirst())
            host = host[..<colon]
        }
        result += host.lowercased()

        let defaultPort: Substring? =
            switch scheme {
            case "http": "80"
            case "https": "443"
            case "ftp": "21"
            default: nil
            }

        if !port.isEmpty, port != defaultPort {
            result += ":" + port
        }
        return result
    }
}

extension URL: IETF.RFC.`3987`.IRI.Representable {

    public var iri: IETF.RFC.`3987`.IRI {
        IETF.RFC.`3987`.IRI(url: self)
    }
}

extension IETF.RFC.`3987` {

    public static func isValidHTTP(_ iri: some IRI.Representable) -> Bool {
        guard let url = IRI.url(iri.iriString) else { return false }
        let scheme = url.scheme?.lowercased()
        return scheme == "http" || scheme == "https"
    }
}
