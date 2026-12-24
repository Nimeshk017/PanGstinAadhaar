import Foundation

/// Offline format validation for IFSC (bank branch) codes.
public enum IfscValidator {
    static let pattern = "^[A-Z]{4}0[A-Z0-9]{6}$"

    public static func isValid(_ value: String) -> Bool {
        value.fullyMatches(pattern)
    }

    public static func validate(_ value: String?) -> ValidationResult {
        guard let value = value, !value.isEmpty else {
            return .invalid("IFSC is required")
        }
        guard value.fullyMatches(pattern) else {
            return .invalid("IFSC must be 11 characters: 4 letters, a 0, then 6 letters/digits")
        }
        return .valid
    }

    /// The first four letters: the bank code.
    public static func bankCode(_ value: String) -> String? {
        guard value.fullyMatches(pattern) else { return nil }
        return String(value.prefix(4))
    }

    /// The last six characters: the branch code.
    public static func branchCode(_ value: String) -> String? {
        guard value.fullyMatches(pattern) else { return nil }
        return String(value.suffix(6))
    }
}
