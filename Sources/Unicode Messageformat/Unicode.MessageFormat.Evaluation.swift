public import IETF_BCP_47

extension Unicode.MessageFormat {

    struct Evaluation {

        let message: Unicode.MessageFormat

        let arguments: [String: Value]

        let locale: IETF.BCP.`47`.Tag

        let functions: Functions

        var errors: [Unicode.MessageFormat.Error]

        var memo: [String: Outcome]

        var deferred: [String: [Unicode.MessageFormat.Error]]

        init(message: Unicode.MessageFormat, arguments: [String: Value], locale: IETF.BCP.`47`.Tag, functions: Functions) {
            self.message = message
            self.arguments = arguments
            self.locale = locale
            self.functions = functions
            self.errors = []
            self.memo = [:]
            self.deferred = [:]
        }
    }
}
