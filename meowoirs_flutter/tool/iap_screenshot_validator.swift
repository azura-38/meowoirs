// MEOWOIRS — IAP review screenshot validator (macOS: CoreGraphics + Vision).
//
// Usage:
//   xcrun swift tool/iap_screenshot_validator.swift <input.png> <output.png> <expectedWidth> <expectedHeight>
//
// What it does:
//  1. Decodes the raw `xcrun simctl io screenshot` PNG and asserts the
//     expected native simulator resolution (1206x2622 for iPhone 16/17 Pro).
//  2. Flattens to an opaque RGB PNG (no alpha channel) at the output path.
//  3. Rejects blank/white screens via a non-white pixel ratio check.
//  4. OCRs the REAL screenshot (Vision framework) and requires the Premium
//     paywall content: MEOWOIRS PREMIUM heading, Monthly / 3 Months /
//     6 Months plans with $4.99 / $13.50 / $26.00, the 3-day free trial,
//     the renewal notice, Terms of Service, Privacy Policy and the purchase
//     CTA — and requires the StoreKit preview development warning to be
//     ABSENT (hidden in capture mode).
// Exits non-zero with an explicit reason when any check fails.
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
import Vision

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data((message + "\n").utf8))
    exit(1)
}

guard CommandLine.arguments.count == 5 else {
    fail("usage: iap_screenshot_validator.swift <input.png> <output.png> <expectedWidth> <expectedHeight>")
}
let inPath = CommandLine.arguments[1]
let outPath = CommandLine.arguments[2]
guard let expectedW = Int(CommandLine.arguments[3]),
      let expectedH = Int(CommandLine.arguments[4]) else {
    fail("ERROR: invalid expected dimensions arguments")
}

// 1. Decode
guard let source = CGImageSourceCreateWithURL(URL(fileURLWithPath: inPath) as CFURL, nil),
      let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
    fail("ERROR: cannot decode input PNG: \(inPath)")
}
print("INPUT \(inPath) size=\(image.width)x\(image.height) alphaInfo=\(image.alphaInfo.rawValue)")
if image.width != expectedW || image.height != expectedH {
    fail("ERROR: dimensions \(image.width)x\(image.height) != expected native \(expectedW)x\(expectedH)")
}

// 2. Flatten to opaque RGB (no alpha channel)
let w = image.width
let h = image.height
guard let ctx = CGContext(
    data: nil,
    width: w,
    height: h,
    bitsPerComponent: 8,
    bytesPerRow: 0,
    space: CGColorSpaceCreateDeviceRGB(),
    bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
) else {
    fail("ERROR: cannot create RGB bitmap context")
}
ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
ctx.fill(CGRect(x: 0, y: 0, width: w, height: h))
ctx.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))

// 3. Blank/white screen rejection (pixel analysis on the flattened bitmap)
guard let pixelData = ctx.data else {
    fail("ERROR: no pixel data available")
}
let bytesPerRow = ctx.bytesPerRow
let pixels = pixelData.bindMemory(to: UInt8.self, capacity: bytesPerRow * h)
var nonWhite = 0
var total = 0
let step = 6
for y in stride(from: 0, to: h, by: step) {
    for x in stride(from: 0, to: w, by: step) {
        let off = y * bytesPerRow + x * 4
        let r = pixels[off]
        let g = pixels[off + 1]
        let b = pixels[off + 2]
        total += 1
        if !(r >= 245 && g >= 245 && b >= 245) { nonWhite += 1 }
    }
}
let ratio = Double(nonWhite) / Double(max(total, 1))
print(String(format: "NON_WHITE_RATIO=%.3f", ratio))
if ratio < 0.05 {
    fail(String(format: "ERROR: screenshot is blank/white (non-white pixel ratio %.3f < 0.05)", ratio))
}

guard let rgbImage = ctx.makeImage() else {
    fail("ERROR: cannot create flattened RGB image")
}
guard let destination = CGImageDestinationCreateWithURL(
    URL(fileURLWithPath: outPath) as CFURL,
    UTType.png.identifier as CFString,
    1,
    nil
) else {
    fail("ERROR: cannot create output PNG destination: \(outPath)")
}
CGImageDestinationAddImage(destination, rgbImage, nil)
guard CGImageDestinationFinalize(destination) else {
    fail("ERROR: cannot write output PNG: \(outPath)")
}
print("OUTPUT \(outPath) \(w)x\(h) RGB (alpha flattened)")

// 4. OCR the real screenshot (Vision) and validate the paywall content.
let request = VNRecognizeTextRequest()
request.recognitionLevel = .accurate
request.recognitionLanguages = ["en-US"]
request.usesLanguageCorrection = false
let handler = VNImageRequestHandler(cgImage: image, options: [:])
do {
    try handler.perform([request])
} catch {
    fail("ERROR: Vision OCR failed: \(error)")
}
let lines = (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }
let joined = lines.joined(separator: " ")
let normalized = joined
    .lowercased()
    .replacingOccurrences(of: "[^a-z0-9]+", with: " ", options: .regularExpression)
print("OCR_TEXT: \(String(joined.prefix(800)))")

var missing: [String] = []
func requireNormalized(_ needle: String, _ label: String) {
    if !normalized.contains(needle) { missing.append(label) }
}

requireNormalized("premium", "Premium heading")
requireNormalized("monthly", "Monthly plan name")
requireNormalized("3 months", "3 Months plan name")
requireNormalized("6 months", "6 Months plan name")
requireNormalized("4 99", r"$4.99 price")
requireNormalized("13 50", r"$13.50 price")
requireNormalized("26 00", r"$26.00 price")
requireNormalized("free trial", "3-day free trial")
requireNormalized("start", "purchase CTA")
requireNormalized("renew automatically", "renewal notice")
requireNormalized("terms of service", "Terms of Service link")
requireNormalized("privacy policy", "Privacy Policy link")

// The StoreKit preview development warning must be hidden in capture mode.
if normalized.contains("purchases are disabled") || normalized.contains("storekit preview") {
    missing.append("StoreKit preview warning must be hidden in capture mode")
}

if !missing.isEmpty {
    fail("ERROR: OCR content checks failed: " + missing.joined(separator: "; "))
}
print("SCREENSHOT_VALIDATED: all content checks passed")
