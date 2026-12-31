# array

Use this package when you need a growable, contiguous, index-addressed sequence whose elements may be move-only.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/array", branch: "main")`
- `.product(name: "Array", package: "array")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Array` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Array

- `Array` (typealias)
- `__Array` (struct)
- `__Array.Dynamic` (typealias)
- `__Array.Index` (typealias)
- `__Array.IterableIterator` (typealias)
- `__Array.Protocol` (typealias)
- `__Array.SequenceableIterator` (typealias)
- `__Array.Shared` (typealias)
- `__Array.Small` (typealias)
- `__ArrayProtocol` (protocol)
