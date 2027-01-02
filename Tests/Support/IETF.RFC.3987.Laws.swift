public import IETF_RFC_3987

extension IETF.RFC.`3987` {
    public enum Laws {}
}

extension IETF.RFC.`3987`.Laws {

    public static func reads<Subject: IETF.RFC.`3987`.IRI.Representable>(_ subject: Subject) -> Bool {
        let iri = subject.iri
        do throws(IETF.RFC.`3987`.IRI.Error) {
            return try IETF.RFC.`3987`.IRI(iri.value) == iri
        } catch {
            return false
        }
    }
}
