import AppKit
import Foundation

struct Exam: Codable {
    var name: String
    var day: Int
    var year: Int?
    var month: Int?
    var minutes: Int? = nil
    var date: Date {
        Calendar.current.date(from: DateComponents(year: year ?? 2027, month: month ?? 1, day: day, hour: (minutes ?? 0)/60, minute: (minutes ?? 0)%60))!
    }
    func upcoming(_ now: Date) -> Bool {
        if minutes != nil { return date > now }
        return Calendar.current.date(byAdding: .day, value: 1, to: date)! > now
    }
}
let defaults = UserDefaults.standard
func color(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> NSColor {
    NSColor(calibratedRed:r, green:g, blue:b, alpha:a)
}
let paper = color(0.995,0.965,0.89)
let ink = color(0.24,0.20,0.29)
let pencil = color(0.42,0.36,0.44)
let lavender = color(0.86,0.81,0.97)
let peach = color(1.0,0.82,0.72)
let yellow = color(1.0,0.90,0.57)
let blue = color(0.76,0.88,0.94)
let pink = color(0.98,0.79,0.83)
let sage = color(0.79,0.88,0.74)
let stickers = [lavender, peach, blue, sage, pink, yellow]
func formatted(_ date: Date, _ format: String) -> String {
    let f = DateFormatter(); f.dateFormat = format; return f.string(from: date)
}
final class DeskView: NSView {
    weak var owner: DeskDelegate?
    override var isFlipped: Bool { true }
    override var mouseDownCanMoveWindow: Bool { true }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    func box(_ r: NSRect, _ c: NSColor, _ radius: CGFloat) {
        c.setFill(); NSBezierPath(roundedRect:r,xRadius:radius,yRadius:radius).fill()
    }
    func stroke(_ points: [NSPoint], _ c: NSColor = ink, _ thickness: CGFloat = 1.4) {
        guard let first = points.first else { return }
        let p = NSBezierPath(); p.move(to:first)
        for point in points.dropFirst() { p.line(to:point) }
        p.lineWidth = thickness; p.lineCapStyle = .round; p.lineJoinStyle = .round
        c.setStroke(); p.stroke()
    }
    func line(_ x: CGFloat, _ y: CGFloat, _ xx: CGFloat, _ yy: CGFloat, _ c: NSColor, _ w: CGFloat = 1) {
        stroke([NSPoint(x:x,y:y),NSPoint(x:xx,y:yy)],c,w)
    }
    func label(_ s: String, _ x: CGFloat, _ y: CGFloat, _ size: CGFloat, _ c: NSColor, bold: Bool = false, mono: Bool = false, width: CGFloat = 350) {
        let font: NSFont
        if mono { font = NSFont.monospacedDigitSystemFont(ofSize:size,weight:.semibold) }
        else {
            font = NSFont(name: bold ? "Noteworthy-Bold" : "ChalkboardSE-Regular", size:size)
                ?? NSFont.systemFont(ofSize:size,weight:bold ? .bold : .regular)
        }
        (s as NSString).draw(in:NSRect(x:x,y:y,width:width,height:size*1.65),withAttributes:[.font:font,.foregroundColor:c])
    }
    func sparkle(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ fill: NSColor) {
        let p = NSBezierPath()
        p.move(to:NSPoint(x:x,y:y-r))
        p.line(to:NSPoint(x:x+r*0.25,y:y-r*0.23))
        p.line(to:NSPoint(x:x+r,y:y))
        p.line(to:NSPoint(x:x+r*0.22,y:y+r*0.23))
        p.line(to:NSPoint(x:x,y:y+r))
        p.line(to:NSPoint(x:x-r*0.24,y:y+r*0.22))
        p.line(to:NSPoint(x:x-r,y:y))
        p.line(to:NSPoint(x:x-r*0.22,y:y-r*0.25))
        p.close(); fill.setFill(); p.fill(); ink.setStroke(); p.lineWidth = 1.2; p.stroke()
    }
    func sketchBox(_ r: NSRect, _ fill: NSColor) {
        box(NSRect(x:r.minX+2,y:r.minY+3,width:r.width,height:r.height),color(0.32,0.25,0.35,0.15),12)
        box(r,fill,12)
        let p = NSBezierPath(roundedRect:r.insetBy(dx:0.5,dy:0.5),xRadius:12,yRadius:12)
        ink.setStroke(); p.lineWidth = 1.3; p.stroke()
        line(r.minX+15,r.maxY-3,r.maxX-17,r.maxY-2,ink.withAlphaComponent(0.35),0.7)
    }
    func book(_ x: CGFloat, _ y: CGFloat) {
        let points = [(0.0,4.0),(9,1),(17,5),(26,2),(35,5),(34,22),(25,19),(17,23),(9,19),(1,21),(0,4)]
        stroke(points.map { NSPoint(x:x+$0.0,y:y+$0.1) },ink,1.4)
        line(x+17,y+5,x+17,y+23,ink)
        line(x+4,y+8,x+12,y+9,pencil,0.8)
        line(x+22,y+10,x+30,y+8,pencil,0.8)
    }
    override func draw(_ dirtyRect: NSRect) {
        NSBezierPath(roundedRect:bounds,xRadius:32,yRadius:32).addClip()
        paper.setFill(); bounds.fill()
        // Faint notebook ruling and fixed paper grain.
        for y in stride(from: 12, through: 570, by: 18) {
            line(0,CGFloat(y),390,CGFloat(y)+0.5,color(0.59,0.69,0.75,0.25),0.7)
        }
        line(13,0,13,570,color(0.89,0.52,0.53,0.45),1)
        for i in 0..<600 {
            let x = CGFloat((i*137+19)%390), y = CGFloat((i*97+31)%570)
            box(NSRect(x:x,y:y,width:0.7,height:0.7),ink.withAlphaComponent(0.10),0.3)
        }
        guard let owner else { return }
        let now = Date()
        label("Exam Desk", 25, 11, 28, ink, bold:true, width:210)
        stroke([NSPoint(x:27,y:55),NSPoint(x:79,y:52),NSPoint(x:141,y:54),NSPoint(x:175,y:51)],color(0.71,0.54,0.83),2)
        let phase = Date().timeIntervalSinceReferenceDate * 2.4
        let hour = Calendar.current.component(.hour, from:Date())
        DoodleArt.lamp(in:NSRect(x:217,y:5,width:43,height:43),phase:CGFloat(phase),glowing:hour >= 18 || hour < 6)
        label("✧", 260, 13 + 2 * CGFloat(sin(phase)), 13, pencil, width:17)
        label("▣", 308, 19, 17, ink, width:24)
        label("⚙", 347, 15, 22, ink, width:30)
        if owner.compact {
            drawCompact(owner, now:now)
            return
        }
        let hero = NSRect(x:22,y:70,width:347,height:188)
        sketchBox(hero,color(0.92,0.88,0.98))
        // A piece of washi tape across the top edge.
        let tape = NSBezierPath()
        tape.move(to:NSPoint(x:143,y:63)); tape.line(to:NSPoint(x:213,y:65))
        tape.line(to:NSPoint(x:211,y:77)); tape.line(to:NSPoint(x:142,y:75)); tape.close()
        yellow.setFill(); tape.fill()
        for x in stride(from: 147, through: 205, by: 8) {
            line(CGFloat(x),66,CGFloat(x+4),73,ink.withAlphaComponent(0.25),0.7)
        }
        if let exam = owner.nextExam(now) {
            label("Next exam", 36, 82, 13, pencil, bold:true, width:120)
            label(formatted(exam.date,"EEE, d MMM"), 274, 85, 11, pencil, width:90)
            label(exam.name, 36, 103, exam.name.count > 20 ? 19 : 25, ink, bold:true, width:325)
            if let index = owner.exams.firstIndex(where: { $0.name == exam.name }), exam.name.count < 14 {
                DoodleArt.mascot(index,in:NSRect(x:329,y:104,width:27,height:27))
            }
            let seconds = max(0, Int(ceil(exam.date.timeIntervalSince(now))))
            let vals = [seconds/86400,seconds/3600%24,seconds/60%60,seconds%60]
            if exam.minutes == nil && Calendar.current.isDate(now,inSameDayAs:exam.date) {
                label("Exam day!",36,157,28,ink,bold:true)
            } else {
                for i in 0..<4 {
                    let x = CGFloat(35+i*81)
                    box(NSRect(x:x,y:151,width:74,height:69),[peach,yellow,sage,blue][i],9)
                    let outline = NSBezierPath(roundedRect:NSRect(x:x,y:151,width:74,height:69),xRadius:9,yRadius:9)
                    ink.setStroke(); outline.lineWidth = 1; outline.stroke()
                    label(String(format:"%02d",vals[i]),x+9,153,23,ink,bold:true,mono:true,width:63)
                    label(["days","hrs","min","sec"][i],x+12,186,12,pencil,width:57)
                }
            }
            label(exam.minutes == nil ? "Midnight estimate · set exam time" : "Starts at " + formatted(exam.date,"h:mm a"),36,228,11,pencil,width:310)
        } else {
            label("All exams complete!",36,130,24,ink,bold:true)
            sparkle(314,156,17,yellow)
        }
        label("Exam schedule", 25, 268, 18, ink, bold:true, width:170)
        label("Study checklist ↗", 196, 274, 11, pencil, width:122)
        book(320,270)
        stroke([NSPoint(x:26,y:298),NSPoint(x:103,y:296),NSPoint(x:188,y:299),NSPoint(x:283,y:297)],pencil,1)
        for (i,index) in owner.ordered.enumerated() {
            let exam = owner.exams[index]
            let y = CGFloat(307+i*42)
            box(NSRect(x:24,y:y+1,width:39,height:34),stickers[index%6],8)
            label(String(format:"%02d",exam.day),29,y+3,17,ink,bold:true,mono:true,width:34)
            label(exam.name,73,y-1,14,ink,bold:true,width:270)
            label(formatted(exam.date,"MMM yyyy") + "  ·  " + (exam.minutes == nil ? "Time unset" : formatted(exam.date,"h:mm a")),74,y+19,10,pencil,width:230)
            DoodleArt.mascot(index,in:NSRect(x:338,y:y+3,width:25,height:25))
            if earnedUnits(for:index) > 0 { DoodleArt.star(325,y+15,7) }
            if i < 5 {
                stroke([NSPoint(x:73,y:y+40),NSPoint(x:175,y:y+39),NSPoint(x:350,y:y+40)],pencil.withAlphaComponent(0.25),0.7)
            }
        }
    }
    func drawCompact(_ owner: DeskDelegate, now: Date) {
        sketchBox(NSRect(x:22,y:68,width:347,height:132),color(0.92,0.88,0.98))
        if let exam = owner.nextExam(now) {
            label("Next exam",35,74,12,pencil,bold:true,width:100)
            label(formatted(exam.date,"EEE, d MMM"),267,77,11,pencil,width:95)
            label(exam.name,35,94,exam.name.count > 20 ? 17 : 22,ink,bold:true,width:323)
            if let index = owner.exams.firstIndex(where: { $0.name == exam.name }), exam.name.count < 14 {
                DoodleArt.mascot(index,in:NSRect(x:333,y:95,width:25,height:25))
            }
            let seconds = max(0,Int(ceil(exam.date.timeIntervalSince(now))))
            let values = [seconds/86400,seconds/3600%24,seconds/60%60,seconds%60]
            if exam.minutes == nil && Calendar.current.isDate(now,inSameDayAs:exam.date) {
                label("Exam day!",35,133,24,ink,bold:true)
            } else {
                for i in 0..<4 {
                    let x = CGFloat(35+i*81)
                    box(NSRect(x:x,y:132,width:75,height:51),[peach,yellow,sage,blue][i],8)
                    label("\(String(format:"%02d",values[i])) \(["d","h","m","s"][i])",x+6,140,16,ink,mono:true,width:66)
                }
            }
        } else { label("All exams complete!",35,112,23,ink,bold:true) }
    }
    override func mouseDown(with event: NSEvent) {
        let p = convert(event.locationInWindow,from:nil)
        if p.y < 55 && p.x > 337 { owner?.editTimes(nil) }
        else if p.y < 55 && p.x > 293 && p.x <= 337 { owner?.toggleCompact(nil) }
        else if owner?.compact == false && p.y >= 265 && p.y < 300 { owner?.showStudy(nil) }
        else if owner?.compact == false && p.y >= 305 && p.y < 559 {
            if let owner { owner.showStudyIndex(owner.ordered[min(5,Int((p.y-307)/42))]) }
        }
        else { super.mouseDown(with:event) }
    }
}
final class DeskWindow: NSPanel {
    override var canBecomeKey: Bool { false }
}
final class DeskDelegate: NSObject, NSApplicationDelegate {
    var exams: [Exam] = [
        Exam(name:"Maths",day:4), Exam(name:"Problem Visualisation",day:6),
        Exam(name:"Problem Solving",day:8), Exam(name:"Physics",day:11),
        Exam(name:"Professional Communication",day:13), Exam(name:"IKS",day:15)
    ]
    var compact = false
    var study: StudyController?
    var animationTimer: Timer?
    var window: NSWindow!
    var view: DeskView!
    var status: NSStatusItem!
    var timer: Timer?
    func applicationDidFinishLaunching(_ notification: Notification) {
        if let url = Bundle.main.url(forResource:"Notebook", withExtension:"png"), let art = NSImage(contentsOf:url) {
            NSApp.applicationIconImage = art
        }
        if let data = defaults.data(forKey: "examTimes"), let saved = try? JSONDecoder().decode([Exam].self, from:data), saved.count == 6 { exams = saved }
        if let data = defaults.data(forKey:"customUnits"),
           let units = try? JSONDecoder().decode([[StudyUnit]].self,from:data), units.count == exams.count {
            studyUnits = units
        }
        compact = defaults.bool(forKey:"compact")
        window = DeskWindow(contentRect: NSRect(x: 0,y: 0,width: 390,height: 570), styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.isMovableByWindowBackground = true
        window.backgroundColor = .clear
        window.hidesOnDeactivate = false
        window.hasShadow = true
        window.isOpaque = false
        window.contentView?.wantsLayer = true
        window.contentView?.layer?.cornerRadius = 30
        window.contentView?.layer?.cornerCurve = .continuous
        window.contentView?.layer?.masksToBounds = true
        view = DeskView(frame: NSRect(x:0,y:0,width:390,height:570)); view.owner = self
        view.wantsLayer = true; view.layer?.cornerRadius = 30; view.layer?.cornerCurve = .continuous; view.layer?.masksToBounds = true
        window.contentView = view
        if let screen = NSScreen.main {
            let r = screen.visibleFrame
            window.setFrameOrigin(NSPoint(x:r.maxX-410,y:r.maxY-590))
        } else { window.center() }
        window.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopIconWindow)) + 1)
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenNone]
        if compact { resizeForMode() }
        status = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        let menu = NSMenu()
        for (title, action) in [("Show Exam Desk", #selector(showWindow(_:))), ("Edit Exams & Syllabus…", #selector(editTimes(_:))), ("Study Checklist…", #selector(showStudy(_:))), ("Toggle Compact Mode", #selector(toggleCompact(_:))), ("Quit Exam Desk", #selector(quit(_:)))] {
            let item = NSMenuItem(title:title, action:action, keyEquivalent:""); item.target = self; menu.addItem(item)
        }
        status.menu = menu
        showWindow(nil)
        timer = Timer.scheduledTimer(withTimeInterval:1, repeats:true) { [weak self] _ in self?.tick() }
        animationTimer = Timer.scheduledTimer(withTimeInterval:0.16,repeats:true) { [weak self] _ in
            guard let self, self.window.isVisible else { return }
            self.view.setNeedsDisplay(NSRect(x:218,y:0,width:58,height:58))
        }
        tick()
    }
    func tick() {
        view.needsDisplay = true
        if let e = nextExam(Date()) {
            let s = max(0, Int(ceil(e.date.timeIntervalSinceNow)))
            status.button?.title = e.minutes == nil && Calendar.current.isDate(Date(), inSameDayAs:e.date) ? "\(e.name) · Today" : "\(e.name) · \(s/86400)d \(s/3600%24)h \(s/60%60)m \(s%60)s"
        } else { status.button?.title = "Exams complete" }
    }
    func resizeForMode() {
        let old = window.frame
        let height: CGFloat = compact ? 214 : 570
        window.setFrame(NSRect(x:old.minX,y:old.maxY-height,width:390,height:height),display:true)
        view.frame = NSRect(x:0,y:0,width:390,height:height)
        view.needsDisplay = true
    }
    @objc func toggleCompact(_ sender: Any?) {
        compact.toggle()
        defaults.set(compact,forKey:"compact")
        resizeForMode()
    }
    func showStudyIndex(_ index: Int) {
        let safe = max(0,min(5,index))
        if study == nil { study = StudyController(subjects:exams.map { $0.name },selected:safe) }
        study?.selectSubject(safe)
        NSApp.activate(ignoringOtherApps:true)
        study?.showWindow(nil)
    }
    @objc func showStudy(_ sender: Any?) {
        let index = ordered.first(where: { exams[$0].upcoming(Date()) }) ?? 0
        showStudyIndex(index)
    }
    @objc func showWindow(_ sender: Any?) { window.orderFront(nil) }
    @objc func quit(_ sender: Any?) { NSApp.terminate(nil) }
    var ordered: [Int] { exams.indices.sorted { exams[$0].date < exams[$1].date } }
    func nextExam(_ now: Date) -> Exam? {
        ordered.map { exams[$0] }.first { $0.upcoming(now) }
    }
    @objc func editTimes(_ sender: Any?) {
        NSApp.activate(ignoringOtherApps:true)
        let menu = NSMenu()
        for i in ordered {
            let item = NSMenuItem(title:exams[i].name + " · " + formatted(exams[i].date,"d MMM yyyy"),action:#selector(editSubject(_:)),keyEquivalent:"")
            item.target = self
            item.tag = i
            menu.addItem(item)
        }
        menu.popUp(positioning:nil,at:NSEvent.mouseLocation,in:nil)
    }
    @objc func editSubject(_ sender: NSMenuItem) {
        let i = sender.tag
        let exam = exams[i]
        let alert = NSAlert()
        alert.messageText = "Edit exam"
        alert.informativeText = "Enter the subject, date and optional start time. Start each unit with # followed by its title. Write one topic per line."
        alert.addButton(withTitle:"Save")
        alert.addButton(withTitle:"Cancel")
        let panel = NSView(frame:NSRect(x:0,y:0,width:440,height:350))
        let name = NSTextField(string:exam.name)
        name.frame = NSRect(x:0,y:320,width:440,height:26)
        panel.addSubview(name)
        let date = NSDatePicker(frame:NSRect(x:0,y:278,width:155,height:28))
        date.datePickerElements = .yearMonthDay
        date.dateValue = exam.date
        panel.addSubview(date)
        let useTime = NSButton(checkboxWithTitle:"Start time",target:nil,action:nil)
        useTime.state = exam.minutes == nil ? .off : .on
        useTime.frame = NSRect(x:165,y:278,width:115,height:28)
        panel.addSubview(useTime)
        let time = NSDatePicker(frame:NSRect(x:290,y:278,width:150,height:28))
        time.datePickerElements = .hourMinute
        time.dateValue = exam.date
        panel.addSubview(time)
        let scroll = NSTextView.scrollableTextView()
        scroll.frame = NSRect(x:0,y:0,width:440,height:264)
        let editor = scroll.documentView as! NSTextView
        editor.isRichText = false
        editor.font = .systemFont(ofSize:14)
        editor.string = studyUnits[i].map { (["# " + $0.title] + $0.topics).joined(separator:"\n") }.joined(separator:"\n\n")
        panel.addSubview(scroll)
        alert.accessoryView = panel
        while alert.runModal() == .alertFirstButtonReturn {
            let title = name.stringValue.trimmingCharacters(in:.whitespacesAndNewlines)
            var units = [StudyUnit]()
            var heading = "Revision"
            var topics = [String]()
            for raw in editor.string.components(separatedBy:.newlines) {
                let line = raw.trimmingCharacters(in:.whitespaces)
                if line.hasPrefix("#") {
                    if !topics.isEmpty { units.append(StudyUnit(heading,topics)) }
                    topics = []
                    heading = String(line.dropFirst()).trimmingCharacters(in:.whitespaces)
                } else if !line.isEmpty { topics.append(line) }
            }
            if !topics.isEmpty { units.append(StudyUnit(heading,topics)) }
            guard !title.isEmpty, !units.isEmpty, !exams.indices.contains(where:{ $0 != i && exams[$0].name == title }) else {
                alert.informativeText = "Enter a unique subject name and at least one topic."
                continue
            }
            let calendar = Calendar.current
            let d = calendar.dateComponents([.year,.month,.day],from:date.dateValue)
            let minutes = calendar.component(.hour,from:time.dateValue)*60 + calendar.component(.minute,from:time.dateValue)
            exams[i] = Exam(name:title,day:d.day!,year:d.year,month:d.month,minutes:useTime.state == .on ? minutes : nil)
            var done = Set(defaults.stringArray(forKey:"studyDone") ?? [])
            var completed = [String]()
            for (u,unit) in studyUnits[i].enumerated() {
                for (t,topic) in unit.topics.enumerated() {
                    if done.remove("\(i).\(u).\(t)") != nil { completed.append(topic) }
                }
            }
            for (u,unit) in units.enumerated() {
                for (t,topic) in unit.topics.enumerated() {
                    if let match = completed.firstIndex(of:topic) {
                        completed.remove(at:match)
                        done.insert("\(i).\(u).\(t)")
                    }
                }
            }
            studyUnits[i] = units
            defaults.set(Array(done),forKey:"studyDone")
            defaults.set(try? JSONEncoder().encode(studyUnits),forKey:"customUnits")
            defaults.set(try? JSONEncoder().encode(exams),forKey:"examTimes")
            study?.close()
            study = nil
            tick()
            break
        }
    }
}
@main struct ExamDeskMain {
    static func main() throws {
if CommandLine.arguments.count > 2 && CommandLine.arguments[1] == "--preview" {
    let short = CommandLine.arguments.contains("--compact")
    let h = short ? 214 : 570
    let rep = NSBitmapImageRep(bitmapDataPlanes:nil, pixelsWide:390, pixelsHigh:h, bitsPerSample:8, samplesPerPixel:4, hasAlpha:true, isPlanar:false, colorSpaceName:.deviceRGB, bytesPerRow:0, bitsPerPixel:0)!
    let ctx = NSGraphicsContext(bitmapImageRep:rep)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext:ctx.cgContext, flipped:true)
    ctx.cgContext.translateBy(x:0,y:CGFloat(h))
    ctx.cgContext.scaleBy(x:1,y:-1)
    let previewOwner = DeskDelegate()
    previewOwner.compact = short
    let preview = DeskView(frame:NSRect(x:0,y:0,width:390,height:CGFloat(h)))
    preview.owner = previewOwner
    preview.draw(preview.bounds)
    NSGraphicsContext.restoreGraphicsState()
    try rep.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:CommandLine.arguments[2]))
    exit(0)
}
let app = NSApplication.shared
let delegate = DeskDelegate()
app.delegate = delegate
app.setActivationPolicy(.regular)
app.run()

    }
}
