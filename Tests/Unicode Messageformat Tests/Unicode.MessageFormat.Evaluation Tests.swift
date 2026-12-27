import Testing
import Unicode_Messageformat

@Suite struct `Unicode.MessageFormat.Evaluation Tests` {
    static func output(_ source: String, _ arguments: [String: Unicode.MessageFormat.Value] = [:]) throws(Unicode.MessageFormat.Error) -> Unicode.MessageFormat.Output {
        try Unicode.MessageFormat(parsing: source).format(arguments, in: .en, isolation: .disabled)
    }

    @Test(arguments: [
        ("select", "some"), ("signDisplay", "some"), ("useGrouping", "some"), ("trailingZeroDisplay", "some"),
        ("roundingPriority", "some"), ("roundingMode", "some"), ("roundingIncrement", "3"), ("minimumIntegerDigits", "x"),
        ("minimumFractionDigits", "100"), ("maximumFractionDigits", "|-1|"), ("minimumSignificantDigits", "01"),
        ("maximumSignificantDigits", "||"),
    ])
    func `a number option of another value is refused by name and has no effect`(name: String, value: String) throws {
        let output = try Self.output("{1234.5 :number \(name)=\(value)}")
        #expect(output.errors == [.badOption(name)])
        #expect(output.text == "1,234.5")
    }

    @Test(arguments: [
        ("5 :number minimumIntegerDigits=4", "0,005"), ("5 :number minimumSignificantDigits=3", "5.00"),
        ("5 :number minimumFractionDigits=0", "5"), ("5 :number minimumFractionDigits=10", "5.0000000000"),
        ("1.23 :number maximumFractionDigits=1 minimumFractionDigits=1 roundingIncrement=5", "1.0"),
        ("1234 :number maximumSignificantDigits=2", "1,200"), ("1234 :integer maximumSignificantDigits=2", "1,200"),
        ("1.5 :integer minimumFractionDigits=2", "2"), ("41 :offset add=1", "42"), ("41 :offset subtract=1", "40"),
    ])
    func `a number is written as its options say`(expression: String, expected: String) throws {
        let output = try Self.output("{\(expression)}")
        #expect(output.text == expected)
        #expect(output.errors.isEmpty)
    }

    @Test(
        arguments: [
            ("select=plural", 1, "one"), ("select=ordinal", 2, "two"), ("select=exact", 1, "other"), ("", 1, "one"),
            ("select=plural", 3, "exact"), ("select=exact", 3, "exact"),
        ] as [(String, Int, String)]
    )
    func `a number selects by its exact value first and then by its plural category`(option: String, value: Int, expected: String) throws {
        let source = ".input {$n :number \(option)} .match $n * {{other}} two {{two}} one {{one}} 3 {{exact}} few {{few}}"
        let output = try Self.output(source, ["n": Unicode.MessageFormat.Value(value)])
        #expect(output.text == expected)
        #expect(output.errors.isEmpty)
    }

    @Test
    func `a key that is no number and no category is refused and never selected`() throws {
        let output = try Self.output(".input {$n :number} .match $n many-ish {{a}} * {{b}}", ["n": 1])
        #expect(output.text == "b")
        #expect(output.errors == [.badVariantKey("many-ish")])
    }

    @Test
    func `zero selects the key 0, with a sign or without`() throws {
        for value in ["0", "-0"] {
            #expect(try Self.output(".input {$n :number} .match $n 0 {{zero}} * {{other}}", ["n": .string(value)]).text == "zero")
        }
    }

    @Test
    func `an integer hands on no digits after the point`() throws {
        let source = ".local $a = {1.5 :number minimumFractionDigits=2} .local $b = {$a :integer} {{{$a} {$b} {$b :number}}}"
        #expect(try Self.output(source).text == "1.50 2 2")
    }

    @Test
    func `an option that is refused is not handed on`() throws {
        let sign = try Self.output(".local $a = {1 :number signDisplay=some} .local $b = {$a :number} {{{$a}{$b}}}")
        #expect(sign.errors == [.badOption("signDisplay")])
        let select = try Self.output(".local $a = {1 :number select=$s} .local $b = {$a :number} {{{$a}{$b}}}", ["s": "exact"])
        #expect(select.errors == [.badOption("select")])
    }

    @Test(arguments: [("lessPrecision", "1.2"), ("morePrecision", "1.235"), ("auto", "1.235")])
    func `the rounding priority chooses between the two kinds of digits`(priority: String, expected: String) throws {
        let source = "{1.2345 :number maximumFractionDigits=1 maximumSignificantDigits=4 roundingPriority=\(priority)}"
        #expect(try Self.output(source).text == expected)
    }

    @Test
    func `a function without an operand reports that and falls back to its name`() throws {
        let output = try Self.output("{:string}{:number}")
        #expect(output.text == "{:string}{:number}")
        #expect(output.errors == [.badOperand("string"), .badOperand("number")])
    }

    @Test
    func `offset takes one of add and subtract`() throws {
        #expect(try Self.output("{1 :offset add=1 subtract=1}").errors == [.badOption("add")])
        #expect(try Self.output("{1 :offset add=x}").errors == [.badOption("add")])
        #expect(try Self.output("{1 :offset subtract=x}").errors == [.badOption("subtract")])
        #expect(try Self.output("{1 :offset}").errors == [.badOption("subtract")])
        #expect(try Self.output("{x :offset add=1}").errors == [.badOperand("offset")])
    }

    @Test(arguments: [
        ("a", "1", "a1"), ("a", "2", "a*"), ("b", "1", "*1"), ("b", "2", "**"),
    ])
    func `the first selector decides before the second, whatever the order of the variants`(first: String, second: String, expected: String) throws {
        let variants = ["* * {{**}}", "* 1 {{*1}}", "a * {{a*}}", "a 1 {{a1}}"]
        for order in [variants, variants.reversed()] {
            let source = ".input {$x :string} .input {$y :string} .match $x $y " + order.joined(separator: " ")
            #expect(try Self.output(source, ["x": .string(first), "y": .string(second)]).text == expected)
        }
    }

    @Test
    func `a direction that is inherited has no effect and another one is refused`() throws {
        let inherited = try Unicode.MessageFormat(parsing: "{1 :number u:dir=inherit}").format(in: .en)
        #expect(inherited.errors.isEmpty)
        #expect(inherited.text == "1")
        let other = try Unicode.MessageFormat(parsing: "{1 :number u:dir=up}").format(in: .en)
        #expect(other.errors == [.badOption("u:dir")])
        #expect(other.text == "1")
    }

    @Test
    func `an option may read a variable, and is refused when that has no value`() throws {
        #expect(try Self.output("{1 :number minimumFractionDigits=$d}", ["d": 2]).text == "1.00")
        #expect(try Self.output(".input {$d :number minimumFractionDigits=$d} {{{$d}}}", ["d": 2]).text == "2.00")
        let output = try Self.output("{1 :number minimumFractionDigits=$d}")
        #expect(output.text == "1")
        #expect(output.errors == [.unresolvedVariable("d"), .badOption("minimumFractionDigits")])
    }

    @Test
    func `a value that a handler cannot format falls back to its source`() throws {
        let opaque = Unicode.MessageFormat.Handler { input, _ in Unicode.MessageFormat.Resolved(value: nil, function: input.name, format: nil) }
        let output = try Unicode.MessageFormat(parsing: "{|a\\|b| :opaque}{:opaque}")
            .format(in: .en, functions: Unicode.MessageFormat.Functions.default.adding("opaque", opaque), isolation: .disabled)
        #expect(output.text == "{|a\\|b|}{:opaque}")
        #expect(output.errors == [.notFormattable("|a\\|b|"), .notFormattable(":opaque")])
    }

    @Test(arguments: [("{", " :string}"), ("{x :string from=", "}")])
    func `a chain of declarations of any length resolves, through operands and through options`(before: String, after: String) throws {
        let count = 3000
        var source = ".local $v0 = {x :string} "
        for index in 1...count { source += ".local $v\(index) = \(before)$v\(index - 1)\(after) " }
        let output = try Self.output(source + "{{{$v\(count)}}}")
        #expect(output.text == "x")
        #expect(output.errors.isEmpty)
    }

    @Test
    func `errors come in the order in which the declarations are used`() throws {
        let source = """
            .local $a = {$p :number}
            .local $b = {$a :number minimumFractionDigits=$q maximumFractionDigits=$a}
            .local $c = {$b :missing select=$unused}
            {{{$c}{$a}{$b}}}
            """
        let output = try Self.output(source)
        #expect(output.text == "{$c}{$a}{$b}")
        #expect(
            output.errors == [
                .unresolvedVariable("p"), .badOperand("number"), .unresolvedVariable("q"), .badOption("minimumFractionDigits"),
                .badOption("maximumFractionDigits"), .badOperand("number"), .unknownFunction("missing"),
            ]
        )
    }
}
