# PanGstinAadhaar (Swift)

Offline validators for Indian identifiers — PAN, GSTIN, IFSC, UPI VPA,
Aadhaar (Verhoeff checksum) and mobile numbers. Pure Swift, zero dependencies.
The Swift sibling of the Dart package `pan_gstin_aadhaar`.

> These are **format and checksum** checks only. A valid Aadhaar checksum
> means "no typo", not "issued by UIDAI". All identifiers in this repo and its
> tests are synthetic.

## Install (Swift Package Manager)

In Xcode: **File ▸ Add Package Dependencies…** and paste the repo URL, or add
to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/<you>/PanGstinAadhaar.git", from: "1.0.0")
],
```

## Use

```swift
import PanGstinAadhaar

PanValidator.isValid("AAPFU0939F")        // true
PanValidator.entityType("AAPFU0939F")     // .firm
PanValidator.mask("AAPFU0939F")           // "******939F"

GstinValidator.isValid("27AAPFU0939F1ZV") // true (format + checksum)
GstinValidator.pan("27AAPFU0939F1ZV")     // "AAPFU0939F"

AadhaarValidator.isValid("234567890124")  // true
AadhaarValidator.mask("234567890124")     // "XXXX XXXX 0124"

MobileValidator.normalize("+91 98765 43210") // "9876543210"
IfscValidator.bankCode("HDFC0001234")        // "HDFC"
UpiValidator.handle("me@OKHDFCBANK")          // "okhdfcbank"
```

Every validator also returns a form-friendly `ValidationResult` whose
`message` is `nil` when valid — drops straight into a SwiftUI error label:

```swift
let result = PanValidator.validate(text)   // .valid or .invalid("...")
if let message = result.message {
    Text(message).foregroundStyle(.red)
}
```

## Test

```bash
swift test
```
