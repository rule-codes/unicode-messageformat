extension Unicode.MessageFormat.Evaluation {

    mutating func select(_ matcher: Unicode.MessageFormat.Matcher) -> Unicode.MessageFormat.Pattern {
        var matches: [[String]] = []
        for (position, selector) in zip(matcher.selectors.indices, matcher.selectors) {
            guard case .value(let resolved) = variable(selector), let select = resolved.select else {
                errors.append(.badSelector(selector))
                matches.append([])
                continue
            }
            var keys: [String] = []
            for variant in matcher.variants {
                for case (.literal(let key), position) in zip(variant.keys, matcher.selectors.indices) where !keys.contains(key) {
                    keys.append(key)
                }
            }
            guard let matched = select(keys, &errors) else {
                errors.append(.badSelector(selector))
                matches.append([])
                continue
            }
            matches.append(matched)
        }
        var pattern = Unicode.MessageFormat.Pattern([])
        var best: [Unicode.MessageFormat.Key]?
        for variant in matcher.variants where Self.matches(variant.keys, matches) {
            if let best, !Self.better(variant.keys, than: best, matches) {
                continue
            }
            best = variant.keys
            pattern = variant.pattern
        }
        return pattern
    }

    static func matches(_ keys: [Unicode.MessageFormat.Key], _ matches: [[String]]) -> Bool {
        zip(keys, matches).allSatisfy { key, matched in
            switch key {
            case .catchAll: true
            case .literal(let text): matched.contains(text)
            }
        }
    }

    static func better(_ keys: [Unicode.MessageFormat.Key], than other: [Unicode.MessageFormat.Key], _ matches: [[String]]) -> Bool {
        let difference = zip(zip(keys, other), matches).first { pair, _ in pair.0 != pair.1 }
        return difference.map { pair, matched in
            switch pair {
            case (.catchAll, _): false
            case (.literal, .catchAll): true
            case (.literal(let a), .literal(let b)): matched.first { $0 == a || $0 == b } == a
            }
        } == true
    }
}
