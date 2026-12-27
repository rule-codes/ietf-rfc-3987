extension IETF.RFC.`3987`.IRI {

    public func resolve(_ reference: Reference) -> Self {
        let base = Components(value)
        var target = Components(reference.value)
        var path = target.segments
        if target.scheme == nil {
            target.scheme = base.scheme
            if target.authority == nil {
                target.authority = base.authority
                if path.isEmpty {
                    target.segments = base.segments
                    target.query = target.query ?? base.query
                    return Self(__unchecked: (), value: target.text)
                }
                if path.utf8.first != UInt8(ascii: "/") { path = base.merged(with: path) }
            }
        }
        target.segments = Path(removingDotSegmentsFrom: path).value
        return Self(__unchecked: (), value: target.text)
    }
}
