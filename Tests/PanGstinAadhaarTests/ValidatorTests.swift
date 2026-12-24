import XCTest
@testable import PanGstinAadhaar

// All identifiers below are synthetic.
final class ValidatorTests: XCTestCase {

    // MARK: PAN
    func testPanValid() {
        XCTAssertTrue(PanValidator.isValid("AAPFU0939F"))
        XCTAssertEqual(PanValidator.entityType("AAPFU0939F"), .firm)
        XCTAssertEqual(PanValidator.mask("AAPFU0939F"), "******939F")
    }

    func testPanInvalid() {
        XCTAssertFalse(PanValidator.isValid("AAPFU0939"))   // too short
        XCTAssertFalse(PanValidator.isValid("12345678AB"))  // wrong shape
        // Unknown entity type (4th char 'Z' is not a known code).
        let r = PanValidator.validate("AAPZU0939F")
        XCTAssertFalse(r.isValid)
        XCTAssertTrue(r.message!.contains("unknown entity type"))
    }

    // MARK: IFSC
    func testIfsc() {
        XCTAssertTrue(IfscValidator.isValid("HDFC0001234"))
        XCTAssertEqual(IfscValidator.bankCode("HDFC0001234"), "HDFC")
        XCTAssertEqual(IfscValidator.branchCode("HDFC0001234"), "001234")
        XCTAssertFalse(IfscValidator.isValid("HDFC1001234")) // 5th char must be 0
    }

    // MARK: UPI
    func testUpi() {
        XCTAssertTrue(UpiValidator.isValid("someone@okhdfcbank"))
        XCTAssertEqual(UpiValidator.handle("Someone@OKHDFCBANK"), "okhdfcbank")
        XCTAssertFalse(UpiValidator.isValid("a@b@c"))        // two @
        XCTAssertFalse(UpiValidator.isValid("@okhdfcbank"))  // empty user
    }

    // MARK: Mobile
    func testMobile() {
        XCTAssertTrue(MobileValidator.isValid("+91 98765 43210"))
        XCTAssertTrue(MobileValidator.isValid("09876543210"))
        XCTAssertEqual(MobileValidator.normalize("+91-9876543210"), "9876543210")
        XCTAssertEqual(MobileValidator.mask("9876543210"), "98****3210")
        XCTAssertFalse(MobileValidator.isValid("1234567890")) // must start 6-9
    }

    // MARK: GSTIN
    func testGstin() {
        // Real published GSTINs (public register) — good checksum fixtures.
        XCTAssertTrue(GstinValidator.isValid("27AAPFU0939F1ZV"))
        XCTAssertTrue(GstinValidator.isValid("29AAGCB7383J1Z4"))
        XCTAssertEqual(GstinValidator.stateCode("27AAPFU0939F1ZV"), "27")
        XCTAssertEqual(GstinValidator.pan("27AAPFU0939F1ZV"), "AAPFU0939F")
        // Flip the check digit → should fail.
        XCTAssertFalse(GstinValidator.isValid("27AAPFU0939F1ZX"))
    }

    func testGstinCheckDigitMatchesReality() throws {
        let computed = try GstinValidator.checkDigit("27AAPFU0939F1Z")
        XCTAssertEqual(computed, "V")
    }

    // MARK: Aadhaar + Verhoeff
    func testAadhaarValid() {
        for a in ["234567890124", "999888777669", "345678901238", "876543210988"] {
            XCTAssertTrue(AadhaarValidator.isValid(a), "\(a) should be valid")
        }
        XCTAssertEqual(AadhaarValidator.format("234567890124"), "2345 6789 0124")
        XCTAssertEqual(AadhaarValidator.mask("234567890124"), "XXXX XXXX 0124")
    }

    func testAadhaarCatchesSingleDigitTypo() {
        XCTAssertTrue(AadhaarValidator.isValid("234567890124"))
        XCTAssertFalse(AadhaarValidator.isValid("234567890114")) // one digit off
    }

    func testAadhaarRejectsLeading0or1() {
        XCTAssertFalse(AadhaarValidator.isValid("034567890123"))
        XCTAssertFalse(AadhaarValidator.isValid("134567890123"))
    }

    // MARK: Verhoeff round-trip property
    func testVerhoeffRoundTrip() {
        for base in [23456789012, 99988877766, 34567890123, 87654321098] {
            let digits = String(base).compactMap { $0.wholeNumberValue }
            let check = Verhoeff.checkDigit(digits)
            XCTAssertTrue(Verhoeff.isValid(digits + [check]))
        }
    }

    func testVerhoeffCatchesEveryAdjacentTransposition() {
        let digits = "23456789012".compactMap { $0.wholeNumberValue }
        let check = Verhoeff.checkDigit(digits)
        var full = digits + [check]
        for i in 0..<(full.count - 1) where full[i] != full[i + 1] {
            var swapped = full
            swapped.swapAt(i, i + 1)
            XCTAssertFalse(Verhoeff.isValid(swapped), "transposition at \(i) should fail")
        }
        _ = full
    }
}
