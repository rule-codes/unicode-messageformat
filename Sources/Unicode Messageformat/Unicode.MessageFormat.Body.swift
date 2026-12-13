extension Unicode.MessageFormat {

    public enum Body: Sendable, Hashable {
        case pattern(Pattern)
        case matcher(Matcher)
    }
}
