import Foundation

/// Offline validation for Indian mobile numbers.
///
/// Accepts `+91`, `91`, or a leading `0`, plus any spaces, dashes or brackets.
/// A valid number is 10 digits starting 6–9.
public enum MobileValidator {
    public static func isValid(_ value: String) -> Bool {
        normalize(value) != nil
    }

    public static func validate(_ value: String?) -> ValidationResult {
        guard let value = value, !value.isEmpty else {
            return .invalid("Mobile number is required")
        }
        guard normalize(value) != nil else {
            return .invalid("Enter a 10-digit Indian mobile number starting 6–9")
        }
        return .valid
    }

    /// Strips formatting and country/trunk prefixes to the bare 10 digits.
    public static func normalize(_ value: String) -> String? {
        var digits = String(value.filter { $0.isNumber })
        if digits.count == 12, digits.hasPrefix("91") {
            digits = String(digits.dropFirst(2))
        } else if digits.count == 11, digits.hasPrefix("0") {
            digits = String(digits.dropFirst())
        }
        guard digits.count == 10, let first = digits.first, "6789".contains(first) else {
            return nil
        }
        return digits
    }

    /// `9876543210` → `98****3210`.
    public static func mask(_ value: String) -> String? {
        guard let n = normalize(value) else { return nil }
        let chars = Array(n)
        return String(chars[0...1]) + "****" + String(chars[6...9])
    }
}
