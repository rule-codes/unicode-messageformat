#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Testing
    import Unicode_Messageformat

    extension Allocations {
        @Test
        func `Message format, values and functions`() {
            let functions = Unicode.MessageFormat.Functions.default
            Self.record("Unicode.MessageFormat.Functions.adding(_:_:)", expected: 1) {
                Benchmark.consume(functions.adding("plain", .string))
            }
            // CEILING: A number keeps its decimal digits in an array.
            Self.record("Unicode.MessageFormat.Value.init(_: Double)", expected: 1) {
                Benchmark.consume(Unicode.MessageFormat.Value(1.5))
            }
            Self.record("Unicode.MessageFormat.Value.init(_: some BinaryInteger)", expected: 1) {
                Benchmark.consume(Unicode.MessageFormat.Value(7))
            }
            Self.record("Unicode.MessageFormat.Value.init(integerLiteral:)", expected: 1) {
                Benchmark.consume(Unicode.MessageFormat.Value(integerLiteral: 7))
            }
            Self.record("Unicode.MessageFormat.init(parsing:)", expected: 4) {
                do throws(Unicode.MessageFormat.Error) { Benchmark.consume(try Unicode.MessageFormat(parsing: "Hello")) } catch {}
            }
            Self.record("Unicode.MessageFormat.init(stringLiteral:)", expected: 4) {
                Benchmark.consume(Unicode.MessageFormat(stringLiteral: "Hello"))
            }
        }
    }
#endif
