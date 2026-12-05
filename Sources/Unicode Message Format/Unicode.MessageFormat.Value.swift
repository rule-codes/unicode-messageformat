public import Unicode_CLDR

extension Unicode.MessageFormat {

    public enum Value: Sendable, Hashable {
        case string(String)
        case number(Unicode.CLDR.Number.Decimal)
    }
}

extension Unicode.MessageFormat.Value {

    public init(_ value: some BinaryInteger) {
        self = .number(Unicode.CLDR.Number.Decimal(value))
    }

    public init?(_ value: Double) {
        guard let decimal = Unicode.CLDR.Number.Decimal(value) else {
            return nil
        }
        self = .number(decimal)
    }

    public var text: String {
        switch self {
        case .string(let text): text
        case .number(let decimal): decimal.description
        }
    }
}

extension Unicode.MessageFormat.Value: ExpressibleByStringLiteral {

    public init(stringLiteral value: String) {
        self = .string(value)
    }
}

extension Unicode.MessageFormat.Value: ExpressibleByIntegerLiteral {

    public init(integerLiteral value: Int) {
        self = .number(Unicode.CLDR.Number.Decimal(value))
    }
}
