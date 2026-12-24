import Foundation

/// Offline validation for Aadhaar numbers (12 digits, Verhoeff checksum).
///
/// A passing checksum means "no typo", NOT "issued by UIDAI".
public enum AadhaarValidator {
    public static func isValid(_ value: String) -> Bool {
        guard let digits = digitsIfWellFormed(value) else { return false }
        return Verhoeff.isValid(digits)
    }

    public static func validate(_ value: String?) -> ValidationResult {
        guard let value = value, !value.isEmpty else {
            return .invalid("Aadhaar is required")
        }
        let raw = value.filter { $0.isNumber }
        guard raw.count == 12 else {
            return .invalid("Aadhaar must be 12 digits")
        }
        guard let first = raw.first, first != "0", first != "1" else {
            return .invalid("Aadhaar cannot start with 0 or 1")
        }
        let digits = raw.compactMap { $0.wholeNumberValue }
        guard Verhoeff.isValid(digits) else {
            return .invalid("Aadhaar number failed its checksum — check for a typo")
        }
        return .valid
    }

    private static func digitsIfWellFormed(_ value: String) -> [Int]? {
        let raw = value.filter { $0.isNumber }
        guard raw.count == 12, let first = raw.first, first != "0", first != "1" else {
            return nil
        }
        return raw.compactMap { $0.wholeNumberValue }
    }

    /// `234567890124` → `2345 6789 0124`.
    public static func format(_ value: String) -> String? {
        let raw = value.filter { $0.isNumber }
        guard raw.count == 12 else { return nil }
        let chars = Array(raw)
        return "\(String(chars[0..<4])) \(String(chars[4..<8])) \(String(chars[8..<12]))"
    }

    /// `234567890124` → `XXXX XXXX 0124`.
    public static func mask(_ value: String) -> String? {
        let raw = value.filter { $0.isNumber }
        guard raw.count == 12 else { return nil }
        return "XXXX XXXX \(String(Array(raw)[8..<12]))"
    }
}
