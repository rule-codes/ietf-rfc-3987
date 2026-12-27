extension IETF.RFC.`3987` {

    public static func isValidIRIReference(_ string: String) -> Bool {
        guard string.utf8.contains(UInt8(ascii: ":")) else { return Grammar.isValidHierarchy(string) }
        var rest = Substring(string)
        let segment = Grammar.cut(&rest) {
            $0 == UInt8(ascii: "/") || $0 == UInt8(ascii: "?") || $0 == UInt8(ascii: "#")
        }
        guard segment.utf8.contains(UInt8(ascii: ":")) else { return Grammar.isValidHierarchy(string) }
        return isValidIRI(string, mode: .strict)
    }
}
