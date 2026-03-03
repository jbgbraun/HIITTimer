#!/usr/bin/env swift

import Cocoa
import CoreGraphics

let size: CGFloat = 1024
let scale: CGFloat = 1

let colorSpace = CGColorSpaceCreateDeviceRGB()
guard let ctx = CGContext(
    data: nil,
    width: Int(size),
    height: Int(size),
    bitsPerComponent: 8,
    bytesPerRow: 0,
    space: colorSpace,
    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
) else {
    print("Failed to create context")
    exit(1)
}

let center = CGPoint(x: size / 2, y: size / 2)

// Background: near-black with subtle gradient
let bgColors = [
    CGColor(red: 0.039, green: 0.039, blue: 0.059, alpha: 1.0), // #0A0A0F
    CGColor(red: 0.047, green: 0.039, blue: 0.071, alpha: 1.0)  // slightly purple tint
]
if let bgGradient = CGGradient(colorsSpace: colorSpace, colors: bgColors as CFArray, locations: [0.0, 1.0]) {
    ctx.drawRadialGradient(
        bgGradient,
        startCenter: center, startRadius: 0,
        endCenter: center, endRadius: size * 0.7,
        options: [.drawsAfterEndLocation]
    )
}

// Breathing pulse glow (purple, behind everything) — wide ambient glow
let pulseColors = [
    CGColor(red: 0.545, green: 0.361, blue: 0.965, alpha: 0.5),  // #8B5CF6 core — much brighter
    CGColor(red: 0.545, green: 0.361, blue: 0.965, alpha: 0.2),
    CGColor(red: 0.545, green: 0.361, blue: 0.965, alpha: 0.0)
]
if let pulseGradient = CGGradient(colorsSpace: colorSpace, colors: pulseColors as CFArray, locations: [0.0, 0.45, 1.0]) {
    ctx.drawRadialGradient(
        pulseGradient,
        startCenter: center, startRadius: 0,
        endCenter: center, endRadius: size * 0.42,
        options: []
    )
}

// Inner glow (brighter purple core) — tighter, more intense
let innerColors = [
    CGColor(red: 0.769, green: 0.710, blue: 0.992, alpha: 0.7),  // #C4B5FD — much brighter
    CGColor(red: 0.545, green: 0.361, blue: 0.965, alpha: 0.3),
    CGColor(red: 0.545, green: 0.361, blue: 0.965, alpha: 0.0)
]
if let innerGradient = CGGradient(colorsSpace: colorSpace, colors: innerColors as CFArray, locations: [0.0, 0.35, 1.0]) {
    ctx.drawRadialGradient(
        innerGradient,
        startCenter: center, startRadius: 0,
        endCenter: center, endRadius: size * 0.25,
        options: []
    )
}

// Progress ring (green, partial arc ~75%)
let ringRadius: CGFloat = size * 0.34
let ringWidth: CGFloat = size * 0.028
let startAngle: CGFloat = -.pi / 2
let endAngle: CGFloat = startAngle + (.pi * 2 * 0.75)

// Ring background (dim)
ctx.setStrokeColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.06))
ctx.setLineWidth(ringWidth)
ctx.setLineCap(.round)
ctx.addArc(center: center, radius: ringRadius, startAngle: 0, endAngle: .pi * 2, clockwise: false)
ctx.strokePath()

// Ring progress (green)
ctx.setStrokeColor(CGColor(red: 0.133, green: 0.773, blue: 0.369, alpha: 1.0)) // #22C55E
ctx.setLineWidth(ringWidth)
ctx.setLineCap(.round)
ctx.addArc(center: center, radius: ringRadius, startAngle: startAngle, endAngle: endAngle, clockwise: false)
ctx.strokePath()

// Green glow on the ring
ctx.saveGState()
ctx.setStrokeColor(CGColor(red: 0.133, green: 0.773, blue: 0.369, alpha: 0.15))
ctx.setLineWidth(ringWidth * 3)
ctx.setLineCap(.round)
ctx.addArc(center: center, radius: ringRadius, startAngle: startAngle, endAngle: endAngle, clockwise: false)
ctx.strokePath()
ctx.restoreGState()

// Timer text "0:28" in center
let timerText = "0:28" as NSString
let fontSize: CGFloat = size * 0.22
let font = NSFont.systemFont(ofSize: fontSize, weight: .ultraLight)
let attributes: [NSAttributedString.Key: Any] = [
    .font: font,
    .foregroundColor: NSColor.white
]
let textSize = timerText.size(withAttributes: attributes)
let textRect = CGRect(
    x: center.x - textSize.width / 2,
    y: center.y - textSize.height / 2,
    width: textSize.width,
    height: textSize.height
)

// Draw text using NSGraphicsContext (handles coordinate flipping properly)
let nsImage = NSImage(size: NSSize(width: size, height: size))
nsImage.lockFocus()
if let currentCtx = NSGraphicsContext.current?.cgContext {
    currentCtx.draw(ctx.makeImage()!, in: CGRect(x: 0, y: 0, width: size, height: size))
}
let paragraphStyle = NSMutableParagraphStyle()
paragraphStyle.alignment = .center
let drawAttributes: [NSAttributedString.Key: Any] = [
    .font: font,
    .foregroundColor: NSColor.white,
    .paragraphStyle: paragraphStyle
]
let textSize2 = timerText.size(withAttributes: drawAttributes)
let textRect2 = CGRect(
    x: center.x - textSize2.width / 2,
    y: center.y - textSize2.height / 2,
    width: textSize2.width,
    height: textSize2.height
)
timerText.draw(in: textRect2, withAttributes: drawAttributes)
nsImage.unlockFocus()

// Convert back to CGImage
guard let finalTiff = nsImage.tiffRepresentation,
      let finalBitmap = NSBitmapImageRep(data: finalTiff),
      let finalImage = finalBitmap.cgImage else {
    print("Failed to create final image")
    exit(1)
}

// Save to file
guard let pngData = NSBitmapImageRep(cgImage: finalImage).representation(using: .png, properties: [:]) else {
    print("Failed to create PNG")
    exit(1)
}

let outputPath = "./HIITTimer/Assets.xcassets/AppIcon.appiconset/AppIcon.png"
let url = URL(fileURLWithPath: outputPath)
try! pngData.write(to: url)
print("Icon saved to \(outputPath)")

