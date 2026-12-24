public import Unicode_CLDR

extension Unicode.MessageFormat {

    public enum Formatted: Sendable, Hashable {
        case string(String)
        case number([Unicode.CLDR.Number.Part])
    }
}

extension Unicode.MessageFormat.Formatted {

    public var text: String {
        switch self {
        case .string(let text): text
        case .number(let parts): parts.reduce(into: "") { $0 += $1.text }
        }
    }
}
