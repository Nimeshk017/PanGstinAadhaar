import Foundation

/// The entity a PAN's 4th character encodes.
public enum PanEntityType: String, CaseIterable {
    case individual
    case hinduUndividedFamily
    case company
    case firm
    case associationOfPersons
    case trust
    case bodyOfIndividuals
    case localAuthority
    case artificialJuridicalPerson
    case government
    case trustAITRule

    /// The single uppercase letter that appears as the 4th PAN character.
    public var code: Character {
        switch self {
        case .individual: return "P"
        case .hinduUndividedFamily: return "H"
        case .company: return "C"
        case .firm: return "F"
        case .associationOfPersons: return "A"
        case .trust: return "T"
        case .bodyOfIndividuals: return "B"
        case .localAuthority: return "L"
        case .artificialJuridicalPerson: return "J"
        case .government: return "G"
        case .trustAITRule: return "K"
        }
    }

    init?(code: Character) {
        guard let match = PanEntityType.allCases.first(where: { $0.code == code }) else {
            return nil
        }
        self = match
    }
}

/// Offline format validation for Indian PAN (Permanent Account Number).
public enum PanValidator {
    static let pattern = "^[A-Z]{5}[0-9]{4}[A-Z]$"

    /// True when `value` is a well-formed PAN with a known entity type.
    public static func isValid(_ value: String) -> Bool {
        value.fullyMatches(pattern) && entityType(value) != nil
    }

    /// A form-friendly result. `message` is `nil` when valid.
    public static func validate(_ value: String?) -> ValidationResult {
        guard let value = value, !value.isEmpty else {
            return .invalid("PAN is required")
        }
        guard value.fullyMatches(pattern) else {
            return .invalid("PAN must be 10 characters: 5 letters, 4 digits, 1 letter")
        }
        guard entityType(value) != nil else {
            return .invalid("PAN has an unknown entity type (4th character)")
        }
        return .valid
    }

    /// The entity type a valid PAN encodes, or `nil` if the 4th char is unknown.
    public static func entityType(_ value: String) -> PanEntityType? {
        guard value.count == 10 else { return nil }
        let fourth = Array(value)[3]
        return PanEntityType(code: fourth)
    }

    /// Masks all but the last four characters: `AAPFU0939F` → `******939F`.
    public static func mask(_ value: String) -> String? {
        guard value.fullyMatches(pattern) else { return nil }
        let tail = value.suffix(4)
        return String(repeating: "*", count: 6) + tail
    }
}
