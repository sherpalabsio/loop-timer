import AppKit
// Draws the app icon: swift icon.swift <out.png>
let n = 1024.0
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 1024, pixelsHigh: 1024, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
NSGradient(colors: [NSColor(red: 1, green: 0.08, blue: 0.55, alpha: 1), NSColor(red: 1, green: 0.6, blue: 0.1, alpha: 1)])!
    .draw(in: NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: 185, yRadius: 185), angle: -90)
func ring(_ c: NSColor, _ from: Double, _ to: Double) {
    let p = NSBezierPath()
    p.appendArc(withCenter: NSPoint(x: n / 2, y: n / 2), radius: 250, startAngle: from, endAngle: to, clockwise: true)
    p.lineWidth = 90; p.lineCapStyle = .round; c.setStroke(); p.stroke()
}
ring(NSColor(red: 0.17, green: 0.02, blue: 0.2, alpha: 1), 90, -269.9)
ring(NSColor(red: 1, green: 0.9, blue: 0.15, alpha: 1), 90, -170)
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
