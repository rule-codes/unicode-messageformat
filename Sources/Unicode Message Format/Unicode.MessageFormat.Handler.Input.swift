public import IETF_BCP_47
public import Unicode_CLDR

extension Unicode.MessageFormat.Handler {

    public struct Input: Sendable {

        public let name: String

        public let operand: Unicode.MessageFormat.Resolved?

        public let fallback: String?

        public let options: [String: Unicode.MessageFormat.Resolved.Option]

        public let locale: IETF.BCP.`47`.Tag

        public let direction: Unicode.CLDR.Direction?
    }
}
