import AppKit

/// Draws the menu-bar status icon: a ring that fills with the current phase's
/// progress. Returned as a template image so macOS tints it for light/dark
/// menu bars automatically.
enum MenuBarIcon {
    static func ring(progress: Double) -> NSImage {
        let side: CGFloat = 18
        let image = NSImage(size: NSSize(width: side, height: side))
        image.lockFocus()
        defer { image.unlockFocus() }

        guard let ctx = NSGraphicsContext.current?.cgContext else { return image }

        let inset: CGFloat = 2.5
        let rect = CGRect(x: inset, y: inset, width: side - 2 * inset, height: side - 2 * inset)
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = rect.width / 2
        let lineWidth: CGFloat = 2.4

        // Background track (faint).
        ctx.setLineWidth(lineWidth)
        ctx.setStrokeColor(NSColor.black.withAlphaComponent(0.25).cgColor)
        ctx.addEllipse(in: rect.insetBy(dx: lineWidth / 2, dy: lineWidth / 2))
        ctx.strokePath()

        // Progress arc, clockwise from 12 o'clock.
        let clamped = min(1, max(0, progress))
        if clamped > 0 {
            ctx.setStrokeColor(NSColor.black.cgColor)
            ctx.setLineCap(.round)
            let start = CGFloat.pi / 2                       // 12 o'clock
            let end = start - 2 * .pi * CGFloat(clamped)     // clockwise
            ctx.addArc(center: center, radius: radius - lineWidth / 2,
                       startAngle: start, endAngle: end, clockwise: true)
            ctx.strokePath()
        }

        image.isTemplate = true
        return image
    }
}
