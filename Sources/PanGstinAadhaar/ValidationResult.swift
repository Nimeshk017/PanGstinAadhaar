import Foundation

/// The outcome of a validation.
///
/// `message` is `nil` when the value is valid, which lets it drop straight
/// into a form field's error label (show the message; `nil` means no error).
public struct ValidationResult: Equatable {
    public let isValid: Bool
    public let message: String?

    private init(isValid: Bool, message: String?) {
        self.isValid = isValid
        self.message = message
    }

    /// A passing result.
    public static let valid = ValidationResult(isValid: true, message: nil)

    /// A failing result carrying a human-readable reason.
    public static func invalid(_ message: String) -> ValidationResult {
        ValidationResult(isValid: false, message: message)
    }
}

/// Internal helper: does `self` fully match the anchored regular expression?
extension String {
    func fullyMatches(_ pattern: String) -> Bool {
        guard let r = range(of: pattern, options: [.regularExpression]) else {
            return false
        }
        return r == startIndex..<endIndex
    }
}
