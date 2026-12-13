extension Unicode.MessageFormat.Evaluation {

    enum Outcome: Sendable {
        case value(Unicode.MessageFormat.Resolved)
        case fallback(String)
    }
}
