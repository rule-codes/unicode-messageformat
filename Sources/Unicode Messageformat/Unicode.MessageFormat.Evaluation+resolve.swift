import Unicode_CLDR

extension Unicode.MessageFormat.Evaluation {

    mutating func variable(_ name: String) -> Outcome {
        if let outcome = memo[name] {
            errors += deferred.removeValue(forKey: name) ?? []
            return outcome
        }
        while let reference = unresolved(for: name) {
            prepare(reference)
        }
        let outcome = resolve(name)
        memo[name] = outcome
        return outcome
    }

    mutating func prepare(_ name: String) {
        let reported = errors
        var waiting: [String] = []
        var next: String? = name
        while let current = next {
            if let reference = unresolved(for: current) {
                waiting.append(current)
                next = reference
            } else {
                errors = []
                memo[current] = resolve(current)
                deferred[current] = errors
                next = waiting.popLast()
            }
        }
        errors = reported
    }

    func unresolved(for name: String) -> String? {
        guard let declaration = message.declarations.first(where: { $0.name == name }) else { return nil }
        let expression = declaration.expression
        if case .variable(let operand) = expression.operand, operand != declaration.input, isUnresolved(operand) {
            return operand
        }
        guard let function = expression.function, functions.handlers[function.name] != nil else { return nil }
        for option in function.options {
            if case .variable(let reference) = option.value, reference != declaration.input, isUnresolved(reference) {
                return reference
            }
        }
        return nil
    }

    func isUnresolved(_ name: String) -> Bool {
        memo[name] == nil && message.declarations.contains { $0.name == name }
    }

    mutating func resolve(_ name: String) -> Outcome {
        guard let declaration = message.declarations.first(where: { $0.name == name }) else {
            return argument(name)
        }
        switch expression(declaration.expression, input: declaration.input) {
        case .value(let resolved): return .value(resolved)
        case .fallback: return .fallback("$" + name)
        }
    }

    mutating func argument(_ name: String) -> Outcome {
        guard let value = arguments[name] else {
            errors.append(.unresolvedVariable(name))
            return .fallback("$" + name)
        }
        switch value {
        case .string(let text):
            return .value(Unicode.MessageFormat.Resolved(value: value, format: { _ in .string(text) }))

        case .number(let decimal):
            let locale = self.locale
            let format = Unicode.MessageFormat.Handler.defaultFormat
            return .value(
                Unicode.MessageFormat.Resolved(
                    value: value,
                    direction: Unicode.CLDR.direction(in: locale),
                    format: { _ in .number(decimal.formattedParts(format, in: locale)) }
                )
            )
        }
    }

    static func source(of expression: Unicode.MessageFormat.Expression) -> String {
        switch expression.operand {
        case .literal(let text):
            var escaped = ""
            for character in text {
                if character == "\\" || character == "|" {
                    escaped.append("\\")
                }
                escaped.append(character)
            }
            return "|" + escaped + "|"

        case .variable(let name):
            return "$" + name

        case .none:
            var source = ":"
            if let function = expression.function { source += function.name }
            return source
        }
    }

    mutating func expression(_ expression: Unicode.MessageFormat.Expression, input: String?) -> Outcome {
        let source = Self.source(of: expression)
        var operand: Outcome?
        switch expression.operand {
        case .literal(let text):
            operand = .value(Unicode.MessageFormat.Resolved(value: .string(text), format: { _ in .string(text) }))

        case .variable(let name):
            operand = name == input ? argument(name) : variable(name)

        case .none:
            operand = nil
        }
        guard let function = expression.function else {
            switch operand {
            case .value(let resolved): return .value(resolved)
            case .fallback, .none: return .fallback(source)
            }
        }
        guard let handler = functions.handlers[function.name] else {
            errors.append(.unknownFunction(function.name))
            return .fallback(source)
        }
        var resolvedOperand: Unicode.MessageFormat.Resolved?
        var fallback: String?
        switch operand {
        case .fallback(let representation):
            fallback = representation

        case .value(let resolved):
            resolvedOperand = resolved

        case .none:
            resolvedOperand = nil
        }
        var options = self.options(function.options, input: input)
        var direction: Unicode.CLDR.Direction?? = .none
        var isolated = false
        if let option = options.removeValue(forKey: "u:dir") {
            switch option.value {
            case .string("ltr"):
                direction = .some(.leftToRight)
                isolated = true

            case .string("rtl"):
                direction = .some(.rightToLeft)
                isolated = true

            case .string("auto"):
                direction = .some(nil)
                isolated = true

            case .string("inherit"):
                break

            default:
                errors.append(.badOption("u:dir"))
            }
        }
        var id: String?
        if let option = options.removeValue(forKey: "u:id") {
            id = option.value.text
        }
        let call = Unicode.MessageFormat.Handler.Input(
            name: function.name,
            operand: resolvedOperand,
            fallback: fallback,
            options: options,
            locale: locale,
            direction: nil
        )
        guard var resolved = handler.resolve(call, &errors) else {
            return .fallback(source)
        }
        if case .some(let override) = direction {
            resolved.direction = override
        }
        if isolated {
            resolved.isolated = true
        }
        if let id {
            resolved.id = id
        }
        return .value(resolved)
    }

    mutating func options(_ options: [Unicode.MessageFormat.Option], input: String?) -> [String: Unicode.MessageFormat.Resolved.Option] {
        var resolved: [String: Unicode.MessageFormat.Resolved.Option] = [:]
        for option in options {
            switch option.value {
            case .literal(let text):
                resolved[option.name] = Unicode.MessageFormat.Resolved.Option(.string(text), isLiteral: true)

            case .variable(let name):
                let outcome = name == input ? argument(name) : variable(name)
                guard case .value(let value) = outcome, let unwrapped = value.value else {
                    errors.append(.badOption(option.name))
                    continue
                }
                resolved[option.name] = Unicode.MessageFormat.Resolved.Option(unwrapped, isLiteral: false)
            }
        }
        return resolved
    }
}
