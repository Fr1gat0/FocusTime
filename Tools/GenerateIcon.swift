#!/usr/bin/env swift
import AppKit

// Draws the FocusTime app icon (a white timer glyph on a red squircle) at
// 1024×1024 and writes it next to this script. Run: `swift Tools/GenerateIcon.swift`
// The downscaled sizes are produced separately with `sips`.

let size: CGFloat = 1024
let image = NSImage(size: NSSize(width: size, height: size))
image.lockFocus()
let ctx = NSGraphicsContext.current!.cgContext

// Rounded-rect (squircle-ish) background, clipped.
let rect = CGRect(x: 0, y: 0, width: size, height: size)
let corner = size * 0.2237
ctx.addPath(CGPath(roundedRect: rect, cornerWidth: corner, cornerHeight: corner, transform: nil))
ctx.clip()

// Red gradient fill.
let colors = [
    NSColor(srgbRed: 0.95, green: 0.36, blue: 0.40, alpha: 1).cgColor,
    NSColor(srgbRed: 0.84, green: 0.18, blue: 0.27, alpha: 1).cgColor,
]
let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                          colors: colors as CFArray, locations: [0, 1])!
ctx.drawLinearGradient(gradient,
                       start: CGPoint(x: 0, y: size),
                       end: CGPoint(x: size, y: 0),
                       options: [])

let center = CGPoint(x: size / 2, y: size / 2)
let radius = size * 0.30
ctx.setStrokeColor(NSColor.white.cgColor)
ctx.setLineCap(.round)

// Timer ring with a small gap (progress-style arc).
ctx.setLineWidth(size * 0.055)
ctx.addArc(center: center, radius: radius,
           startAngle: .pi / 2,
           endAngle: .pi / 2 - 2 * .pi * 0.80,
           clockwise: true)
ctx.strokePath()

// Top button/nub of the timer.
ctx.setFillColor(NSColor.white.cgColor)
ctx.fill(CGRect(x: center.x - size * 0.035, y: center.y + radius + size * 0.005,
                width: size * 0.07, height: size * 0.055))

// Clock hands.
ctx.setLineWidth(size * 0.05)
ctx.move(to: center)
ctx.addLine(to: CGPoint(x: center.x, y: center.y + radius * 0.58))
ctx.strokePath()
ctx.setLineWidth(size * 0.045)
ctx.move(to: center)
ctx.addLine(to: CGPoint(x: center.x + radius * 0.42, y: center.y + radius * 0.16))
ctx.strokePath()

// Center pin.
ctx.fillEllipse(in: CGRect(x: center.x - size * 0.032, y: center.y - size * 0.032,
                           width: size * 0.064, height: size * 0.064))

image.unlockFocus()

guard let tiff = image.tiffRepresentation,
      let rep = NSBitmapImageRep(data: tiff),
      let png = rep.representation(using: .png, properties: [:]) else {
    fatalError("Failed to render icon")
}

let outURL = URL(fileURLWithPath: CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "icon_1024.png")
try! png.write(to: outURL)
print("Wrote \(outURL.path)")
