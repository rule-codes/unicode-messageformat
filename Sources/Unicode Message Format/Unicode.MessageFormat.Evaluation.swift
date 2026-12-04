public import BCP_47

extension Unicode.MessageFormat {

    struct Evaluation {

        let message: Unicode.MessageFormat

        let arguments: [String: Value]

        let locale: BCP47.Tag

        let functions: Functions

        var errors: [Unicode.MessageFormat.Error]

        var memo: [String: Outcome]

        init(message: Unicode.MessageFormat, arguments: [String: Value], locale: BCP47.Tag, functions: Functions) {
            self.message = message
            self.arguments = arguments
            self.locale = locale
            self.functions = functions
            self.errors = []
            self.memo = [:]
        }
    }
}
