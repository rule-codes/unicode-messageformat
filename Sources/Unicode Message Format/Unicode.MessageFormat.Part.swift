public import Unicode_CLDR

extension Unicode.MessageFormat {

    public enum Part: Sendable, Hashable {
        case text(String)
        case value(Formatted, direction: Unicode.CLDR.Direction?, id: String?)
        case markup(Markup.Kind, String, options: [String: String], id: String?)
        case fallback(String)
        case isolation(Unicode.Scalar)
    }
}

extension Unicode.MessageFormat.Part {

    public var text: String {
        switch self {
        case .text(let text): text
        case .value(let formatted, _, _): formatted.text
        case .markup: ""
        case .fallback(let source): "{" + source + "}"
        case .isolation(let scalar): String(scalar)
        }
    }
}
