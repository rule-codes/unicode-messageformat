extension Unicode.MessageFormat.Pattern {

    public enum Element: Sendable, Hashable {
        case text(String)
        case expression(Unicode.MessageFormat.Expression)
        case markup(Unicode.MessageFormat.Markup)
    }
}
