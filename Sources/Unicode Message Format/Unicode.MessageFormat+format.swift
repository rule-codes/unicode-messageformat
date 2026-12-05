public import IETF_BCP_47

extension Unicode.MessageFormat {

    public func format(
        _ arguments: [String: Unicode.MessageFormat.Value] = [:],
        in locale: IETF.BCP.`47`.Tag,
        functions: Unicode.MessageFormat.Functions = .default,
        isolation: Unicode.MessageFormat.Isolation = .default
    ) -> Unicode.MessageFormat.Output {
        var evaluation = Unicode.MessageFormat.Evaluation(message: self, arguments: arguments, locale: locale, functions: functions)
        let pattern: Unicode.MessageFormat.Pattern
        switch body {
        case .pattern(let body): pattern = body
        case .matcher(let matcher): pattern = evaluation.select(matcher)
        }
        let parts = evaluation.format(pattern, isolation)
        return Unicode.MessageFormat.Output(parts: parts, errors: evaluation.errors)
    }

    public func callAsFunction(_ arguments: [String: Unicode.MessageFormat.Value] = [:], in locale: IETF.BCP.`47`.Tag) -> String {
        format(arguments, in: locale).text
    }
}
