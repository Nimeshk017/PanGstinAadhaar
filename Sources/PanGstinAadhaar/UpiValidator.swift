import Foundation

/// Offline format validation for a UPI VPA (virtual payment address), e.g. `name@bank`.
public enum UpiValidator {
    static let pattern = "^[a-zA-Z0-9][a-zA-Z0-9._-]{1,255}@[a-zA-Z]{2,64}$"

    public static func isValid(_ value: String) -> Bool {
        value.filter { $0 == "@" }.count == 1 && value.fullyMatches(pattern)
    }

    public static func validate(_ value: String?) -> ValidationResult {
        guard let value = value, !value.isEmpty else {
            return .invalid("UPI ID is required")
        }
        guard value.filter({ $0 == "@" }).count == 1, value.fullyMatches(pattern) else {
            return .invalid("UPI ID must look like name@provider")
        }
        return .valid
    }

    /// The provider half after `@`, lowercased: `user@OKHDFCBANK` → `okhdfcbank`.
    public static func handle(_ value: String) -> String? {
        guard isValid(value) else { return nil }
        return String(value.split(separator: "@")[1]).lowercased()
    }
}
