import AppKit

final class FlippedStudyView: NSView {
    override var isFlipped: Bool { true }
}

final class StudyController: NSWindowController {
    private let subjects: [String]
    private var selected: Int
    private var done: Set<String>
    private let root = FlippedStudyView(frame:NSRect(x:0,y:0,width:560,height:620))
    private let scroll = NSScrollView()
    private let progress = NSProgressIndicator()
    private let progressText = NSTextField(labelWithString:"")
    private let rewardText = NSTextField(labelWithString:"")
    private let popup = NSPopUpButton(frame:.zero,pullsDown:false)

    init(subjects: [String], selected: Int) {
        self.subjects = subjects
        self.selected = selected
        self.done = Set(UserDefaults.standard.stringArray(forKey:"studyDone") ?? [])
        let win = NSWindow(contentRect:NSRect(x:0,y:0,width:560,height:620),
                           styleMask:[.titled,.closable,.miniaturizable],backing:.buffered,defer:false)
        win.title = "Study Notebook"
        win.isReleasedWhenClosed = false
        win.backgroundColor = paper
        super.init(window:win)
        root.wantsLayer = true
        root.layer?.backgroundColor = paper.cgColor
        win.contentView = root
        let title = NSTextField(labelWithString:"Study Notebook")
        title.font = NSFont(name:"Noteworthy-Bold",size:28) ?? .boldSystemFont(ofSize:26)
        title.textColor = ink
        title.frame = NSRect(x:22,y:12,width:310,height:45)
        root.addSubview(title)
        let badge = StickerBadge(frame:NSRect(x:365,y:18,width:32,height:32))
        root.addSubview(badge)
        rewardText.font = .systemFont(ofSize:13,weight:.semibold)
        rewardText.textColor = ink
        rewardText.frame = NSRect(x:405,y:24,width:142,height:22)
        root.addSubview(rewardText)
        let subtitle = NSTextField(labelWithString:"Tick each topic as you finish it.")
        subtitle.font = .systemFont(ofSize:12)
        subtitle.textColor = pencil
        subtitle.frame = NSRect(x:24,y:57,width:400,height:20)
        root.addSubview(subtitle)
        popup.addItems(withTitles:subjects)
        popup.selectItem(at:selected)
        popup.target = self
        popup.action = #selector(changeSubject(_:))
        popup.frame = NSRect(x:22,y:86,width:305,height:28)
        root.addSubview(popup)
        progressText.font = .monospacedDigitSystemFont(ofSize:12,weight:.medium)
        progressText.textColor = ink
        progressText.frame = NSRect(x:340,y:91,width:200,height:20)
        root.addSubview(progressText)
        progress.style = .bar
        progress.isIndeterminate = false
        progress.minValue = 0
        progress.maxValue = 100
        progress.frame = NSRect(x:24,y:119,width:512,height:8)
        root.addSubview(progress)
        scroll.frame = NSRect(x:14,y:138,width:532,height:468)
        scroll.hasVerticalScroller = true
        scroll.drawsBackground = false
        root.addSubview(scroll)
        render()
        win.center()
    }
    required init?(coder: NSCoder) { fatalError() }

    func selectSubject(_ index: Int) {
        selected = min(max(index,0),subjects.count-1)
        popup.selectItem(at:selected)
        render()
        scroll.contentView.scroll(to:.zero)
        window?.makeKeyAndOrderFront(nil)
    }
    @objc private func changeSubject(_ sender: NSPopUpButton) {
        selected = sender.indexOfSelectedItem
        render()
        scroll.contentView.scroll(to:.zero)
    }
    private func key(_ unit: Int, _ topic: Int) -> String { "\(selected).\(unit).\(topic)" }
    private func updateProgress() {
        let units = studyUnits[selected]
        let total = units.reduce(0) { $0 + $1.topics.count }
        var count = 0
        for (u,unit) in units.enumerated() {
            for t in unit.topics.indices where done.contains(key(u,t)) { count += 1 }
        }
        let unlocked = units.enumerated().filter { u, unit in
            unit.topics.indices.allSatisfy { done.contains(key(u,$0)) }
        }.count
        rewardText.stringValue = "\(unlocked) / \(units.count) stickers"
        progress.doubleValue = Double(count)*100/Double(total)
        progressText.stringValue = "\(count) / \(total) topics · \(Int(progress.doubleValue))%"
    }
    private func text(_ string: String, font: NSFont, color: NSColor, frame: NSRect) -> NSTextField {
        let field = NSTextField(wrappingLabelWithString:string)
        field.font = font
        field.textColor = color
        field.frame = frame
        field.maximumNumberOfLines = 0
        return field
    }
    private func render() {
        let previousY = scroll.contentView.bounds.origin.y
        let doc = FlippedStudyView(frame:NSRect(x:0,y:0,width:510,height:1))
        var y: CGFloat = 8
        for (u,unit) in studyUnits[selected].enumerated() {
            let heading = text("Unit \(u+1)  ·  \(unit.title)",
                font:NSFont(name:"Noteworthy-Bold",size:17) ?? .boldSystemFont(ofSize:15),
                color:ink,frame:NSRect(x:12,y:y,width:445,height:48))
            doc.addSubview(heading)
            if unit.topics.indices.allSatisfy({ done.contains(key(u,$0)) }) {
                let badge = StickerBadge(frame:NSRect(x:470,y:y,width:26,height:26))
                badge.subject = selected
                badge.design = u
                badge.toolTip = "Unit \(u+1) sticker unlocked · \(unit.title)"
                doc.addSubview(badge)
            }
            y += 42
            for (t,topic) in unit.topics.enumerated() {
                let font = NSFont.systemFont(ofSize:13)
                let rect = (topic as NSString).boundingRect(with:NSSize(width:448,height:1000),
                    options:[.usesLineFragmentOrigin,.usesFontLeading],attributes:[.font:font])
                let height = max(23,ceil(rect.height)+5)
                let check = NSButton(checkboxWithTitle:"",target:self,action:#selector(toggleTopic(_:)))
                check.tag = u*1000000+t
                check.state = done.contains(key(u,t)) ? .on : .off
                check.setAccessibilityLabel(topic)
                check.frame = NSRect(x:14,y:y,width:22,height:22)
                doc.addSubview(check)
                doc.addSubview(text(topic,font:font,color:ink,frame:NSRect(x:40,y:y,width:455,height:height)))
                y += height + 7
            }
            let divider = NSBox(frame:NSRect(x:12,y:y+3,width:485,height:1))
            divider.boxType = .separator
            doc.addSubview(divider)
            y += 16
        }
        doc.setFrameSize(NSSize(width:510,height:max(y+12,scroll.contentSize.height)))
        scroll.documentView = doc
        scroll.contentView.scroll(to:NSPoint(x:0,y:previousY))
        scroll.reflectScrolledClipView(scroll.contentView)
        updateProgress()
    }
    @objc private func toggleTopic(_ sender: NSButton) {
        let k = key(sender.tag/1000000,sender.tag%1000000)
        if sender.state == .on { done.insert(k) } else { done.remove(k) }
        UserDefaults.standard.set(Array(done).sorted(),forKey:"studyDone")
        render()
    }
}
