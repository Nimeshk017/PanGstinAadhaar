import Foundation

/// Offline format + checksum validation for GSTIN.
public enum GstinValidator {
    static let pattern = "^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][1-9A-Z]Z[0-9A-Z]$"
    private static let alphabet = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ")

    private static let validStateCodes: Set<String> = {
        var codes = Set((1...38).map { String(format: "%02d", $0) })
        codes.insert("97")
        codes.insert("99")
        return codes
    }()

    public static func isValid(_ value: String) -> Bool {
        guard value.fullyMatches(pattern),
              validStateCodes.contains(stateCode(value) ?? ""),
              let expected = try? checkDigit(String(value.prefix(14)))
        else { return false }
        return Array(value).last == expected
    }

    public static func validate(_ value: String?) -> ValidationResult {
        guard let value = value, !value.isEmpty else {
            return .invalid("GSTIN is required")
        }
        guard value.fullyMatches(pattern) else {
            return .invalid("GSTIN must be 15 characters in the standard format")
        }
        guard validStateCodes.contains(stateCode(value) ?? "") else {
            return .invalid("GSTIN has an unknown state code (first 2 digits)")
        }
        guard let expected = try? checkDigit(String(value.prefix(14))),
              Array(value).last == expected else {
            return .invalid("GSTIN failed its checksum — check for a typo")
        }
        return .valid
    }

    /// The first two digits: the state code.
    public static func stateCode(_ value: String) -> String? {
        guard value.count >= 2 else { return nil }
        return String(value.prefix(2))
    }

    /// The embedded PAN (characters 3–12).
    public static func pan(_ value: String) -> String? {
        guard value.fullyMatches(pattern) else { return nil }
        return String(Array(value)[2..<12])
    }

    enum GstinError: Error { case invalidInput }

    /// The mod-36 check character for the first 14 characters of a GSTIN.
    static func checkDigit(_ first14: String) throws -> Character {
        let chars = Array(first14)
        guard chars.count == 14 else { throw GstinError.invalidInput }
        var sum = 0
        for (i, ch) in chars.enumerated() {
            guard let code = alphabet.firstIndex(of: ch) else { throw GstinError.invalidInput }
            let factor = (i % 2 == 0) ? 1 : 2
            let product = code * factor
            sum += (product / 36) + (product % 36)
        }
        let checkIndex = (36 - sum % 36) % 36
        return alphabet[checkIndex]
    }
}
