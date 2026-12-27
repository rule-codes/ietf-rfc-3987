extension IETF.RFC.`3987`.Grammar {

    @_spi(Internal)
    public static func cut(_ rest: inout Substring, before isDelimiter: (UInt8) -> Bool) -> Substring {
        guard let end = rest.utf8.firstIndex(where: isDelimiter) else {
            let whole = rest
            rest = ""
            return whole
        }
        let head = rest[..<end]
        rest = rest[end...]
        return head
    }
}
