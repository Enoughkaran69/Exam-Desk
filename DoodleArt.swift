import AppKit

// Small vector illustrations, drawn in a 32-point square.
enum DoodleArt {
    static func line(_ points: [NSPoint], _ color: NSColor = ink, _ weight: CGFloat = 1.5) {
        guard let first = points.first else { return }
        let p = NSBezierPath()
        p.move(to:first)
        for point in points.dropFirst() { p.line(to:point) }
        p.lineWidth = weight
        p.lineCapStyle = .round
        p.lineJoinStyle = .round
        color.setStroke(); p.stroke()
    }
    static func shape(_ rect: NSRect, _ fill: NSColor, radius: CGFloat = 0) {
        let path = radius > 0 ? NSBezierPath(roundedRect:rect,xRadius:radius,yRadius:radius) : NSBezierPath(ovalIn:rect)
        fill.setFill(); path.fill()
        ink.setStroke(); path.lineWidth = 1.3; path.stroke()
    }
    static func face(_ x: CGFloat, _ y: CGFloat, _ scale: CGFloat = 1) {
        for dx: CGFloat in [-4,4] {
            ink.setFill()
            NSBezierPath(ovalIn:NSRect(x:x+dx*scale-1,y:y-1,width:2,height:2)).fill()
        }
        line([NSPoint(x:x-2*scale,y:y+3*scale),NSPoint(x:x,y:y+4.5*scale),NSPoint(x:x+2*scale,y:y+3*scale)],ink,1)
    }
    static func star(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) {
        let points: [NSPoint] = (0..<10).map { i in
            let a = CGFloat(i)*CGFloat.pi/5-CGFloat.pi/2
            let d = i%2 == 0 ? r : r*0.45
            return NSPoint(x:x+cos(a)*d,y:y+sin(a)*d)
        }
        let path = NSBezierPath()
        path.move(to:points[0])
        for point in points.dropFirst() { path.line(to:point) }
        path.close()
        yellow.setFill(); path.fill()
        ink.setStroke(); path.lineWidth = 1.1; path.stroke()
    }
    static func mascot(_ index: Int, in rect: NSRect) {
        NSGraphicsContext.saveGraphicsState()
        let transform = NSAffineTransform()
        transform.translateX(by:rect.minX,yBy:rect.minY)
        transform.scaleX(by:rect.width/32,yBy:rect.height/32)
        transform.concat()
        switch index {
        case 0: // Calculator
            shape(NSRect(x:6,y:3,width:20,height:26),lavender,radius:4)
            shape(NSRect(x:9,y:6,width:14,height:7),paper,radius:2)
            face(16,9,0.65)
            for y: CGFloat in [17,22] {
                for x: CGFloat in [10,15,20] {
                    shape(NSRect(x:x,y:y,width:3,height:3),yellow,radius:1)
                }
            }
        case 1: // Curious eye and pencil
            shape(NSRect(x:2,y:7,width:26,height:18),blue)
            shape(NSRect(x:9,y:9,width:12,height:14),paper)
            face(15,15,0.8)
            line([NSPoint(x:22,y:27),NSPoint(x:30,y:18)],ink,3)
            line([NSPoint(x:22,y:27),NSPoint(x:29,y:19)],yellow,1.6)
        case 2: // Friendly robot
            line([NSPoint(x:16,y:7),NSPoint(x:16,y:3)])
            shape(NSRect(x:14,y:1,width:4,height:4),pink)
            shape(NSRect(x:4,y:8,width:24,height:19),peach,radius:6)
            shape(NSRect(x:1,y:14,width:3,height:6),yellow,radius:1)
            shape(NSRect(x:28,y:14,width:3,height:6),yellow,radius:1)
            face(16,15)
        case 3: // Atom
            for angle: CGFloat in [0,60,120] {
                NSGraphicsContext.saveGraphicsState()
                let t = NSAffineTransform()
                t.translateX(by:16,yBy:16); t.rotate(byDegrees:angle); t.concat()
                let p = NSBezierPath(ovalIn:NSRect(x:-14,y:-6,width:28,height:12))
                ink.setStroke(); p.lineWidth = 1.2; p.stroke()
                NSGraphicsContext.restoreGraphicsState()
            }
            shape(NSRect(x:11,y:11,width:10,height:10),sage)
            face(16,15,0.55)
        case 4: // Speech bubble
            line([NSPoint(x:11,y:23),NSPoint(x:8,y:29),NSPoint(x:19,y:24)],ink,2)
            shape(NSRect(x:3,y:4,width:26,height:22),pink)
            face(16,13)
            line([NSPoint(x:7,y:3),NSPoint(x:5,y:1)],pencil,1)
        default: // Lotus
            for x: CGFloat in [3,10,17,24] {
                shape(NSRect(x:x-2,y:10,width:8,height:15),pink)
            }
            shape(NSRect(x:12,y:5,width:8,height:19),lavender)
            shape(NSRect(x:5,y:19,width:22,height:8),sage)
            face(16,19,0.65)
        }
        NSGraphicsContext.restoreGraphicsState()
    }
    static func lamp(in rect: NSRect, phase: CGFloat, glowing: Bool) {
        NSGraphicsContext.saveGraphicsState()
        let t = NSAffineTransform()
        t.translateX(by:rect.minX,yBy:rect.minY)
        t.scaleX(by:rect.width/44,yBy:rect.height/44); t.concat()
        if glowing {
            let path = NSBezierPath(ovalIn:NSRect(x:13,y:7,width:31,height:33))
            NSGraphicsContext.saveGraphicsState()
            path.addClip()
            let gradient = NSGradient(starting:color(1,0.80,0.29,0.65),ending:color(1,0.84,0.40,0.03))!
            gradient.draw(from:NSPoint(x:29,y:20),to:NSPoint(x:43,y:32),options:[])
            NSGraphicsContext.restoreGraphicsState()
        }
        line([NSPoint(x:6,y:38),NSPoint(x:27,y:38)],ink,2)
        line([NSPoint(x:16,y:37),NSPoint(x:9,y:19),NSPoint(x:20,y:8)],ink,2)
        shape(NSRect(x:7,y:17,width:4,height:4),yellow)
        NSGraphicsContext.saveGraphicsState()
        let swing = NSAffineTransform()
        swing.translateX(by:20,yBy:8); swing.rotate(byDegrees:Double(sin(phase))*4); swing.concat()
        let shade = NSBezierPath()
        shade.move(to:NSPoint(x:-2,y:0))
        shade.line(to:NSPoint(x:7,y:0))
        shade.line(to:NSPoint(x:13,y:11))
        shade.line(to:NSPoint(x:0,y:15))
        shade.close()
        lavender.setFill(); shade.fill()
        ink.setStroke(); shade.lineWidth = 1.4; shade.stroke()
        line([NSPoint(x:3,y:15),NSPoint(x:9,y:13)],yellow,2.5)
        NSGraphicsContext.restoreGraphicsState()
        if glowing {
            line([NSPoint(x:35,y:24),NSPoint(x:39,y:26)],pencil,1)
            line([NSPoint(x:30,y:28),NSPoint(x:31,y:32)],pencil,1)
        }
        NSGraphicsContext.restoreGraphicsState()
    }
}

func earnedUnits(for subject: Int) -> Int {
    let done = Set(UserDefaults.standard.stringArray(forKey:"studyDone") ?? [])
    return studyUnits[subject].enumerated().filter { index, unit in
        unit.topics.indices.allSatisfy { done.contains("\(subject).\(index).\($0)") }
    }.count
}

final class StickerBadge: NSView {
    var subject = -1
    var design = 0
    override var isFlipped: Bool { true }
    override func draw(_ dirtyRect: NSRect) {
        NSGraphicsContext.saveGraphicsState()
        let t = NSAffineTransform()
        t.translateX(by:bounds.midX-16,yBy:bounds.midY-16)
        t.concat()
        if subject >= 0 {
            let colors = [lavender,peach,blue,sage,pink,yellow]
            DoodleArt.shape(NSRect(x:1,y:1,width:30,height:30),colors[design%colors.count])
            DoodleArt.mascot(subject,in:NSRect(x:5,y:5,width:22,height:22))
            DoodleArt.star(25,6,5)
        } else {
            DoodleArt.shape(NSRect(x:1,y:1,width:30,height:30),yellow)
            DoodleArt.star(16,16,10)
        }
        NSGraphicsContext.restoreGraphicsState()
    }
}
