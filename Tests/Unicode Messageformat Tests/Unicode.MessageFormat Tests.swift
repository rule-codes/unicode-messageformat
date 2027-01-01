import Standard_Library_Extensions_Test_Support
import Testing
import Unicode_Messageformat

enum `Unicode.MessageFormat Tests` {}

extension `Unicode.MessageFormat Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `Unicode.MessageFormat Tests` {

    static let apps: Unicode.MessageFormat = """
        .input {$count :number}
        .match $count
        one {{{$count} app}}
        *   {{{$count} apps}}
        """
}

extension `Unicode.MessageFormat Tests`.Test.Unit {

    @Test
    func `the point of use reads as the issue sketches it`() {
        let apps = `Unicode.MessageFormat Tests`.apps
        #expect(apps(["count": 3], in: .en) == "3 apps")
        #expect(apps(["count": 1], in: .en) == "1 app")
        #expect(apps(["count": 1234], in: .nl) == "1.234 apps")
    }

    @Test
    func `plural selection follows CLDR for the locale`() throws {
        let files: Unicode.MessageFormat = """
            .input {$n :integer}
            .match $n
            0    {{нет файлов}}
            one  {{{$n} файл}}
            few  {{{$n} файла}}
            many {{{$n} файлов}}
            *    {{{$n} файла}}
            """
        #expect(files(["n": 0], in: .ru) == "нет файлов")
        #expect(files(["n": 21], in: .ru) == "21 файл")
        #expect(files(["n": 23], in: .ru) == "23 файла")
        #expect(files(["n": 25], in: .ru) == "25 файлов")
        let place = try Unicode.MessageFormat(
            parsing:
                ".input {$n :number select=ordinal} .match $n one {{{$n}st}} two {{{$n}nd}} few {{{$n}rd}} * {{{$n}th}}"
        )
        #expect(place(["n": 1], in: .en) == "1st")
        #expect(place(["n": 22], in: .en) == "22nd")
        #expect(place(["n": 13], in: .en) == "13th")
    }

    @Test
    func `number options reach the CLDR formatter`() throws {
        let rounded = try Unicode.MessageFormat(parsing: "{1234.5 :number maximumFractionDigits=0}")
        #expect(rounded(in: .en) == "1,235")
        let even = try Unicode.MessageFormat(parsing: "{1234.5 :number maximumFractionDigits=0 roundingMode=halfEven}")
        #expect(even(in: .en) == "1,234")
        let signed = try Unicode.MessageFormat(parsing: "{5 :number signDisplay=always minimumFractionDigits=1}")
        #expect(signed(in: .nl) == "+5,0")
        #expect(try Unicode.MessageFormat(parsing: "{4.5 :integer}")(in: .en) == "5")
        #expect(try Unicode.MessageFormat(parsing: "{-4.5 :integer}")(in: .en) == "-5")
        #expect(try Unicode.MessageFormat(parsing: "{41 :offset add=1}")(in: .en) == "42")
    }

    @Test
    func `a user function is registered by name`() throws {
        let upper = Unicode.MessageFormat.Handler { input, errors in
            guard let text = input.operand?.value?.text else {
                errors.append(.badOperand(input.name))
                return nil
            }
            let result = text.uppercased()
            return Unicode.MessageFormat.Resolved(value: .string(result), function: input.name, format: { _ in .string(result) })
        }
        let functions = Unicode.MessageFormat.Functions.default.adding("ns:upper", upper)
        let message = try Unicode.MessageFormat(parsing: "Hello {$name :ns:upper}!")
        let output = message.format(["name": "world"], in: .en, functions: functions, isolation: .disabled)
        #expect(output.text == "Hello WORLD!")
        #expect(output.errors.isEmpty)
        #expect(message.format(["name": "world"], in: .en, isolation: .disabled).errors == [.unknownFunction("ns:upper")])
    }

    @Test
    func `placeholders are isolated by the default bidi strategy`() throws {
        let message = try Unicode.MessageFormat(parsing: "{$name} has {$count :number} apps")
        #expect(message(["name": "Ada", "count": 3], in: .en) == "\u{2068}Ada\u{2069} has 3 apps")
        #expect(message(["name": "Ada", "count": 3], in: .ar) == "\u{2068}Ada\u{2069} has \u{2067}3\u{2069} apps")
        #expect(message.format(["name": "Ada", "count": 3], in: .ar, isolation: .disabled).text == "Ada has 3 apps")
    }

    @Test
    func `formatting to parts keeps markup and numbers apart`() throws {
        let message = try Unicode.MessageFormat(parsing: "{#b}{$n :number}{/b} items")
        let output = message.format(["n": 1200], in: .en, isolation: .disabled)
        #expect(
            output.parts == [
                .markup(.open, "b", options: [:], id: nil),
                .value(.number([.integer("1"), .group(","), .integer("200")]), direction: .leftToRight, id: nil),
                .markup(.close, "b", options: [:], id: nil),
                .text(" items"),
            ]
        )
        #expect(output.text == "1,200 items")
    }
}

extension `Unicode.MessageFormat Tests`.Test.`Edge Case` {

    @Test
    func `syntax errors carry the offset where parsing stopped`() {
        #expect(throws: Unicode.MessageFormat.Error.syntax(1)) { try Unicode.MessageFormat(parsing: "{") }
        #expect(throws: Unicode.MessageFormat.Error.syntax(6)) { try Unicode.MessageFormat(parsing: "hello }") }
        #expect(throws: Unicode.MessageFormat.Error.syntax(6)) { try Unicode.MessageFormat(parsing: ".local$x = {1} {{}}") }
    }

    @Test
    func `data model errors name what is wrong`() {
        #expect(throws: Unicode.MessageFormat.Error.duplicateDeclaration("x")) {
            try Unicode.MessageFormat(parsing: ".input {$x} .local $x = {1} {{}}")
        }
        #expect(throws: Unicode.MessageFormat.Error.duplicateOptionName("a")) {
            try Unicode.MessageFormat(parsing: "{1 :number a=1 a=2}")
        }
        #expect(throws: Unicode.MessageFormat.Error.missingSelectorAnnotation("x")) {
            try Unicode.MessageFormat(parsing: ".input {$x} .match $x * {{}}")
        }
        #expect(throws: Unicode.MessageFormat.Error.missingFallbackVariant) {
            try Unicode.MessageFormat(parsing: ".input {$x :string} .match $x a {{}}")
        }
        #expect(throws: Unicode.MessageFormat.Error.variantKeyMismatch) {
            try Unicode.MessageFormat(parsing: ".input {$x :string} .match $x a b {{}} * {{}}")
        }
        #expect(throws: Unicode.MessageFormat.Error.duplicateVariant) {
            try Unicode.MessageFormat(parsing: ".input {$x :string} .match $x a {{}} |a| {{}} * {{}}")
        }
    }

    @Test
    func `formatting never fails and reports what fell back`() throws {
        let message = try Unicode.MessageFormat(parsing: "Hi {$name}, {$n :number}")
        let output = message.format([:], in: .en, isolation: .disabled)
        #expect(output.text == "Hi {$name}, {$n}")
        #expect(output.errors == [.unresolvedVariable("name"), .unresolvedVariable("n"), .badOperand("number")])
    }

    @Test
    func `attributes have no effect`() throws {
        let plain = try Unicode.MessageFormat(parsing: "{1 :number}")
        let attributed = try Unicode.MessageFormat(parsing: "{1 :number @translate=no @note}")
        #expect(plain.format(in: .en).parts == attributed.format(in: .en).parts)
    }

    @Test(.hang)
    func `an invalid message literal stops the program`() async {
        await #expect(processExitsWith: .failure) {
            let message: Unicode.MessageFormat = "{"
            _ = message
        }
    }

    @Test
    func `declarations resolve when first used and at most once`() throws {
        let counting = Unicode.MessageFormat.Handler { input, errors in
            errors.append(.unsupportedOperation(input.name))
            return Unicode.MessageFormat.Resolved(value: .string("x"), function: input.name, format: { _ in .string("x") })
        }
        let functions = Unicode.MessageFormat.Functions.default.adding("ns:count", counting)
        let used = try Unicode.MessageFormat(parsing: ".local $x = {1 :ns:count} {{{$x}{$x}}}")
        #expect(used.format(in: .en, functions: functions, isolation: .disabled).errors == [.unsupportedOperation("ns:count")])
        let unused = try Unicode.MessageFormat(parsing: ".local $x = {1 :ns:missing} {{hi}}")
        #expect(unused.format(in: .en).errors.isEmpty)
    }

    @Test
    func `the conformance suites hold 416 tests`() throws {
        #expect(try Conformance.total() == 416)
    }
}

extension `Unicode.MessageFormat Tests`.Test.Unit {
    @Test
    func `a message describes itself by its source`() throws {
        let source = "Hello, {$name}!"
        let message = try Unicode.MessageFormat(parsing: source)
        #expect("\(message)" == source)
    }

    @Test
    func `values of any integer and finite doubles read back as text`() {
        #expect(Unicode.MessageFormat.Value(UInt8(3)) == 3)
        #expect(Unicode.MessageFormat.Value(1.5)?.text == "1.5")
        #expect(Unicode.MessageFormat.Value(Double.nan) == nil)
    }

    @Test
    func `grouping, trailing zero and rounding priority options reach the formatter`() throws {
        let ungrouped = try Unicode.MessageFormat(parsing: "{1234 :number useGrouping=never}")
        #expect(ungrouped(in: .en) == "1234")
        let stripped = try Unicode.MessageFormat(
            parsing: "{5 :number minimumFractionDigits=2 trailingZeroDisplay=stripIfInteger}"
        )
        #expect(stripped(in: .en) == "5")
        let precise = try Unicode.MessageFormat(
            parsing: "{1.2345 :number maximumFractionDigits=1 maximumSignificantDigits=4 roundingPriority=morePrecision}"
        )
        #expect(precise(in: .en) == "1.235")
    }

    @Test
    func `an unresolved string selector takes the fallback variant`() throws {
        let message = try Unicode.MessageFormat(
            parsing: ".input {$x :string} .match $x one {{a}} * {{b {$x}}}"
        )
        #expect(message([:], in: .en) == "b \u{2068}{$x}\u{2069}")
    }
}
