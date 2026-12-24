import Foundation

/// The Verhoeff checksum (dihedral group D5), used by Aadhaar.
///
/// Catches every single-digit error and every adjacent transposition —
/// things a plain length/format check cannot.
public enum Verhoeff {
    // D5 multiplication table.
    private static let d: [[Int]] = [
        [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
        [1, 2, 3, 4, 0, 6, 7, 8, 9, 5],
        [2, 3, 4, 0, 1, 7, 8, 9, 5, 6],
        [3, 4, 0, 1, 2, 8, 9, 5, 6, 7],
        [4, 0, 1, 2, 3, 9, 5, 6, 7, 8],
        [5, 9, 8, 7, 6, 0, 4, 3, 2, 1],
        [6, 5, 9, 8, 7, 1, 0, 4, 3, 2],
        [7, 6, 5, 9, 8, 2, 1, 0, 4, 3],
        [8, 7, 6, 5, 9, 3, 2, 1, 0, 4],
        [9, 8, 7, 6, 5, 4, 3, 2, 1, 0],
    ]

    // Permutation table.
    private static let p: [[Int]] = [
        [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
        [1, 5, 7, 6, 2, 8, 3, 0, 9, 4],
        [5, 8, 0, 3, 7, 9, 6, 1, 4, 2],
        [8, 9, 1, 6, 0, 4, 3, 5, 2, 7],
        [9, 4, 5, 3, 1, 2, 6, 8, 7, 0],
        [4, 2, 8, 6, 5, 7, 3, 9, 0, 1],
        [2, 7, 9, 3, 8, 0, 6, 4, 1, 5],
        [7, 0, 4, 6, 9, 1, 3, 2, 5, 8],
    ]

    // Inverse table.
    private static let inv: [Int] = [0, 4, 3, 2, 1, 5, 6, 7, 8, 9]

    /// True when `digits` (including its trailing check digit) is self-consistent.
    public static func isValid(_ digits: [Int]) -> Bool {
        var c = 0
        for (i, n) in digits.reversed().enumerated() {
            c = d[c][p[i % 8][n]]
        }
        return c == 0
    }

    /// The check digit to append to `digits` (which must NOT already include one).
    public static func checkDigit(_ digits: [Int]) -> Int {
        var c = 0
        for (i, n) in digits.reversed().enumerated() {
            c = d[c][p[(i + 1) % 8][n]]
        }
        return inv[c]
    }
}
