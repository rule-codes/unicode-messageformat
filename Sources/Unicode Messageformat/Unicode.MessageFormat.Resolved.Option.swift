extension Unicode.MessageFormat.Resolved {

    public struct Option: Sendable, Hashable {

        public let value: Unicode.MessageFormat.Value

        public let isLiteral: Bool

        public init(_ value: Unicode.MessageFormat.Value, isLiteral: Bool) {
            self.value = value
            self.isLiteral = isLiteral
        }
    }
}
