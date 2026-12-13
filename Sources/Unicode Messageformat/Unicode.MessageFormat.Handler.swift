extension Unicode.MessageFormat {

    public struct Handler: Sendable {

        public let resolve: @Sendable (Input, inout [Unicode.MessageFormat.Error]) -> Resolved?

        public init(_ resolve: @escaping @Sendable (Input, inout [Unicode.MessageFormat.Error]) -> Resolved?) {
            self.resolve = resolve
        }
    }
}
