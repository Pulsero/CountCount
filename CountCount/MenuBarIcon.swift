import AppKit

enum MenuBarIcon {
    static let image: NSImage = {
        let image = NSImage(size: NSSize(width: 16, height: 16), flipped: false) { _ in
            NSColor.black.set()
            let card = NSBezierPath(roundedRect: NSRect(x: 2.2, y: 1.6, width: 11.6, height: 11.2),
                                     xRadius: 2.2, yRadius: 2.2)
            card.lineWidth = 1.15
            card.stroke()

            let ticks = NSBezierPath()
            ticks.lineWidth = 1.15
            ticks.lineCapStyle = .butt
            for x in [5.4, 10.6] {
                ticks.move(to: NSPoint(x: x, y: 11.4))
                ticks.line(to: NSPoint(x: x, y: 14.2))
            }
            ticks.stroke()
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = "CountCount"
        return image
    }()
}
