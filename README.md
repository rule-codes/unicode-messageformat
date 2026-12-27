# unicode-messageformat

An independent implementation of Unicode Messageformat, not in any way associated with or endorsed or sponsored by Unicode, Inc. (aka The Unicode Consortium).

Use this package when a message has placeholders, plurals or other variants and must read well in every language: declare it once as a Unicode.MessageFormat, such as ".input {$count :number} .match $count one {{{$count} app}} * {{{$count} apps}}", and apps(["count": 3], in: .en) gives "3 apps".

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/unicode-messageformat", branch: "main")`
- `.product(name: "Unicode Messageformat", package: "unicode-messageformat")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Unicode Messageformat` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Unicode_Messageformat

- `Unicode.MessageFormat` (struct)
- `Unicode.MessageFormat.Attribute` (struct)
- `Unicode.MessageFormat.Body` (enum)
- `Unicode.MessageFormat.Declaration` (enum)
- `Unicode.MessageFormat.Error` (enum)
- `Unicode.MessageFormat.Expression` (struct)
- `Unicode.MessageFormat.Formatted` (enum)
- `Unicode.MessageFormat.Function` (struct)
- `Unicode.MessageFormat.Functions` (struct)
- `Unicode.MessageFormat.Handler` (struct)
- `Unicode.MessageFormat.Handler.Input` (struct)
- `Unicode.MessageFormat.Isolation` (enum)
- `Unicode.MessageFormat.Key` (enum)
- `Unicode.MessageFormat.Markup` (struct)
- `Unicode.MessageFormat.Markup.Kind` (enum)
- `Unicode.MessageFormat.Matcher` (struct)
- `Unicode.MessageFormat.Operand` (enum)
- `Unicode.MessageFormat.Option` (struct)
- `Unicode.MessageFormat.Output` (struct)
- `Unicode.MessageFormat.Part` (enum)
- `Unicode.MessageFormat.Pattern` (struct)
- `Unicode.MessageFormat.Pattern.Element` (enum)
- `Unicode.MessageFormat.Resolved` (struct)
- `Unicode.MessageFormat.Resolved.Option` (struct)
- `Unicode.MessageFormat.Value` (enum)
- `Unicode.MessageFormat.Variant` (struct)
