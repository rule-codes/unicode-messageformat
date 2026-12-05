public import Unicode_CLDR

extension Unicode.MessageFormat {

    public struct Resolved: Sendable {

        public var value: Value?

        public var function: String?

        public var options: [String: Option]

        public var direction: Unicode.CLDR.Direction?

        public var isolated: Bool

        public var id: String?

        public var format: (@Sendable (inout [Unicode.MessageFormat.Error]) -> Formatted?)?

        public var select: (@Sendable ([String], inout [Unicode.MessageFormat.Error]) -> [String]?)?

        public init(
            value: Value?,
            function: String? = nil,
            options: [String: Option] = [:],
            direction: Unicode.CLDR.Direction? = nil,
            isolated: Bool = false,
            id: String? = nil,
            format: (@Sendable (inout [Unicode.MessageFormat.Error]) -> Formatted?)?,
            select: (@Sendable ([String], inout [Unicode.MessageFormat.Error]) -> [String]?)? = nil
        ) {
            self.value = value
            self.function = function
            self.options = options
            self.direction = direction
            self.isolated = isolated
            self.id = id
            self.format = format
            self.select = select
        }
    }
}
