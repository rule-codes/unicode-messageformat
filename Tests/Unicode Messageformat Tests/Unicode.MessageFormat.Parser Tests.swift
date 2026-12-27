import Testing
import Unicode_Messageformat

@Suite struct `Unicode.MessageFormat.Parser Tests` {
    @Test(arguments: [
        ("a\u{0}b", 1), ("{|a\u{0}|}", 3), ("a\\n", 2), ("{|a\\n|}", 4), ("a\\", 2), (".input {1 :number} {{}}", 18),
        ("{{a}} b", 6), (".local $x = {1}", 15), (".match $x", 9), ("  }", 2), ("{{a", 3), ("{{a}", 4), ("{#}", 2), ("{/b/}", 3),
        ("{$x:f}", 3), (".other", 0),
    ])
    func `a syntax error gives the count of scalars before the place that cannot be read`(source: String, offset: UInt) {
        #expect(throws: Unicode.MessageFormat.Error.syntax(.init(offset))) { try Unicode.MessageFormat(parsing: source) }
    }

    @Test(arguments: [
        ".local $x = {1 :number a=1 a=2} {{}}", "{#b a=1 a=2}", ".input {$x :string} .match $x * {{{1 :number a=1 a=2}}}",
    ])
    func `an option stands once, wherever it is written`(source: String) {
        #expect(throws: Unicode.MessageFormat.Error.duplicateOptionName("a")) { try Unicode.MessageFormat(parsing: source) }
    }

    @Test
    func `white space around a pattern that is not quoted is text`() throws {
        #expect(try Unicode.MessageFormat(parsing: "  a ")(in: .en) == "  a ")
        #expect(try Unicode.MessageFormat(parsing: " \n{{ a }} ")(in: .en) == " a ")
    }

    @Test
    func `a direction mark on either side of a name is no part of it`() throws {
        let message = try Unicode.MessageFormat(parsing: "{1 :\u{200E}ns\u{200E}:\u{200F}name\u{200F}}")
        #expect(message.format(in: .en).errors == [.unknownFunction("ns:name")])
    }
}
