extension Unicode {

    public struct MessageFormat: Sendable, Hashable {

        public let source: String

        public let declarations: [Declaration]

        public let body: Body
    }
}

@available(*, deprecated, renamed: "Unicode.MessageFormat")
public typealias Message = Unicode.MessageFormat
