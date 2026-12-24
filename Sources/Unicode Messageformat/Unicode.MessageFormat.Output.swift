extension Unicode.MessageFormat {

    public struct Output: Sendable, Hashable {

        public let parts: [Part]

        public let errors: [Unicode.MessageFormat.Error]
    }
}

extension Unicode.MessageFormat.Output {

    public var text: String {
        var text = ""
        for part in parts {
            text += part.text
        }
        return text
    }
}
