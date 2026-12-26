import ASCII
import IETF_RFC_3986

extension IETF.RFC.`3987`.Grammar {

    static func isValidAuthority(_ authority: Substring) -> Bool {
        var rest = authority

        if let at = rest.utf8.firstIndex(of: UInt8(ascii: "@")) {
            guard validate(rest[..<at], allowing: { isIUnreserved($0) || isSubDelim($0) || $0 == ":" }) else {
                return false
            }
            rest = rest[rest.utf8.index(after: at)...]
        }

        if rest.utf8.first == UInt8(ascii: "[") {
            guard let closing = rest.utf8.firstIndex(of: UInt8(ascii: "]")) else { return false }
            guard isIPLiteral(rest[...closing]) else { return false }
            rest = rest[rest.utf8.index(after: closing)...]
        } else {
            let end = rest.utf8.firstIndex(of: UInt8(ascii: ":")) ?? rest.endIndex
            guard validate(rest[..<end], allowing: { isIUnreserved($0) || isSubDelim($0) }) else { return false }
            rest = rest[end...]
        }

        guard let colon = rest.utf8.first else { return true }
        return colon == UInt8(ascii: ":") && rest.utf8.dropFirst().allSatisfy { ASCII.Classification.isDigit($0) }
    }

    private static func isIPLiteral(_ literal: Substring) -> Bool {
        do throws(IETF.RFC.`3986`.URI.Host.Error) {
            _ = try IETF.RFC.`3986`.URI.Host(literal)
            return true
        } catch {
            return false
        }
    }
}
