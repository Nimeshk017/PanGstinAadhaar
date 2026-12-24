# Changelog

## 1.0.0

Initial release. Offline validators for PAN, GSTIN (format + mod-36 checksum),
IFSC, UPI VPA, Aadhaar (Verhoeff checksum) and Indian mobile numbers, each
with `isValid`, a form-friendly `validate`, and helpers (mask / normalize /
derived fields). Pure Swift, no dependencies. Swift sibling of the Dart
package `pan_gstin_aadhaar`.
