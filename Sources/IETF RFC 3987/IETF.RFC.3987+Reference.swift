extension IETF.RFC.`3987` {

    public static func isValidIRIReference(_ string: String) -> Bool {
        guard string.utf8.contains(UInt8(ascii: ":")) else { return Grammar.isValidHierarchy(string) }
        let segmentEnd = string.firstIndex(where: { $0 == "/" || $0 == "?" || $0 == "#" }) ?? string.endIndex
        guard string[..<segmentEnd].contains(":") else { return Grammar.isValidHierarchy(string) }
        return isValidIRI(string, mode: .strict)
    }
}
