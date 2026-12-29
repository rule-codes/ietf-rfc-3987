# ietf-rfc-3987

An independent implementation of IETF RFC 3987. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you need to accept, store or check internationalized resource identifiers, which may contain Unicode characters such as https://example.com/寿司 without percent-encoding.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-3987", branch: "main")`
- `.product(name: "IETF RFC 3987", package: "ietf-rfc-3987")`
- `.product(name: "IETF RFC 3987 Foundation Integration", package: "ietf-rfc-3987")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 3987` (library)
- `IETF RFC 3987 Foundation Integration` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_3987

- `IETF.RFC.3987` (enum)
- `IETF.RFC.3987.Grammar` (enum)
- `IETF.RFC.3987.IRI` (struct)
- `IETF.RFC.3987.IRI.Error` (enum)
- `IETF.RFC.3987.IRI.Path` (struct)
- `IETF.RFC.3987.IRI.Reference` (struct)
- `IETF.RFC.3987.IRI.Representable` (protocol)
- `IETF.RFC.3987.ValidationMode` (enum)
