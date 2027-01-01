import AppKit

guard CommandLine.arguments.count == 2 else {
    fatalError("Kullanım: swift mac/icon.swift OUTPUT.iconset")
}
let directory = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)

func drawIcon(_ size: Int) -> Data {
    let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size,
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    let context = NSGraphicsContext(bitmapImageRep: bitmap)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = context
    defer { NSGraphicsContext.restoreGraphicsState() }
    let scale = CGFloat(size) / 1024
    context.cgContext.scaleBy(x: scale, y: scale)
    let top = NSColor(srgbRed: 0.06, green: 0.36, blue: 0.29, alpha: 1)
    let bottom = NSColor(srgbRed: 0.01, green: 0.14, blue: 0.125, alpha: 1)
    let ivory = NSColor(srgbRed: 1, green: 0.973, blue: 0.87, alpha: 1)
    let mint = NSColor(srgbRed: 0.42, green: 1, blue: 0.75, alpha: 1)
    let badge = NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824),
                             xRadius: 185, yRadius: 185)
    NSGradient(starting: bottom, ending: top)!.draw(in: badge, angle: 115)
    badge.lineWidth = 6
    ivory.withAlphaComponent(0.13).setStroke()
    badge.stroke()

    context.cgContext.translateBy(x: 512, y: 512)
    func disk(_ radius: CGFloat) -> NSBezierPath {
        NSBezierPath(ovalIn: NSRect(x: -radius, y: -radius, width: radius*2, height: radius*2))
    }
    let ring = disk(292)
    ring.lineWidth = size <= 32 ? 43 : 32
    ivory.setStroke()
    ring.stroke()
    if size >= 32 {
        for i in 0..<16 {
            if i % 4 == 0 || (size >= 128 && i % 2 == 1) {
                let mark = NSBezierPath()
                mark.move(to: NSPoint(x: 0, y: 284))
                mark.line(to: NSPoint(x: 0, y: i % 4 == 0 ? 230 : 256))
                mark.lineWidth = i % 4 == 0 ? 20 : 10
                mark.lineCapStyle = .round
                mark.stroke()
            }
            context.cgContext.rotate(by: .pi / 8)
        }
    }
    context.cgContext.rotate(by: -.pi / 4)
    for color in [mint, ivory] {
        let blade = NSBezierPath()
        blade.move(to: NSPoint(x: -89, y: 0))
        blade.line(to: NSPoint(x: 0, y: 237))
        blade.line(to: NSPoint(x: 89, y: 0))
        blade.close()
        color.setFill()
        blade.fill()
        context.cgContext.rotate(by: .pi)
    }
    bottom.setFill()
    disk(39).fill()
    if size >= 64 {
        ivory.setFill()
        disk(15).fill()
    }
    context.flushGraphics()
    return bitmap.representation(using: .png, properties: [:])!
}

for points in [16, 32, 128, 256, 512] {
    for multiplier in [1, 2] {
        let suffix = multiplier == 2 ? "@2x" : ""
        let name = "icon_\(points)x\(points)\(suffix).png"
        try drawIcon(points * multiplier).write(to: directory.appendingPathComponent(name))
    }
}
