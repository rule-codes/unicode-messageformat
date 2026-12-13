extension Unicode.MessageFormat {

    public init(parsing source: String) throws(Unicode.MessageFormat.Error) {
        var parser = Unicode.MessageFormat.Parser(source)
        let parsed = try parser.message()
        try Self.validate(parsed.declarations, parsed.body)
        self.source = source
        self.declarations = parsed.declarations
        self.body = parsed.body
    }
}

extension Unicode.MessageFormat: ExpressibleByStringLiteral {

    public init(stringLiteral value: String) {
        do throws(Unicode.MessageFormat.Error) {
            try self.init(parsing: value)
        } catch {
            preconditionFailure("Invalid message \"\(value)\": \(error)")
        }
    }
}

extension Unicode.MessageFormat: CustomStringConvertible {

    public var description: String { source }
}
