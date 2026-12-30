import AppKit
import Foundation

let side = 1024
let image = NSImage(size:NSSize(width:side,height:side))
image.lockFocus()
NSGraphicsContext.current?.imageInterpolation = .high
let bounds = NSRect(x:0,y:0,width:side,height:side)
let bg = NSColor(calibratedRed:0.93,green:0.87,blue:0.98,alpha:1)
let paper = NSColor(calibratedRed:1,green:0.968,blue:0.89,alpha:1)
let ink = NSColor(calibratedRed:0.27,green:0.22,blue:0.32,alpha:1)
let pastel = [
    NSColor(calibratedRed:1,green:0.82,blue:0.73,alpha:1),
    NSColor(calibratedRed:1,green:0.91,blue:0.60,alpha:1),
    NSColor(calibratedRed:0.78,green:0.89,blue:0.76,alpha:1)
]
func rounded(_ rect:NSRect,_ radius:CGFloat,_ color:NSColor) {
    color.setFill()
    NSBezierPath(roundedRect:rect,xRadius:radius,yRadius:radius).fill()
}
func line(_ pts:[NSPoint],_ color:NSColor = ink,_ width:CGFloat = 6) {
    guard let first=pts.first else{return}
    let p=NSBezierPath();p.move(to:first)
    for point in pts.dropFirst(){p.line(to:point)}
    p.lineWidth=width;p.lineCapStyle = .round;p.lineJoinStyle = .round
    color.setStroke();p.stroke()
}
func text(_ value:String,_ rect:NSRect,_ size:CGFloat,_ color:NSColor,_ weight:NSFont.Weight = .bold) {
    let font=NSFont(name:weight == .bold ? "Noteworthy-Bold" : "ChalkboardSE-Regular",size:size)
        ?? NSFont.systemFont(ofSize:size,weight:weight)
    let style=NSMutableParagraphStyle();style.alignment = .center
    (value as NSString).draw(in:rect,withAttributes:[.font:font,.foregroundColor:color,.paragraphStyle:style])
}
func star(_ x:CGFloat,_ y:CGFloat,_ r:CGFloat,_ color:NSColor) {
    let p=NSBezierPath()
    for i in 0..<10 {
        let a=CGFloat(i)*CGFloat.pi/5-CGFloat.pi/2
        let rr=i%2 == 0 ? r:r*0.43
        let point=NSPoint(x:x+cos(a)*rr,y:y+sin(a)*rr)
        if i == 0 {p.move(to:point)} else {p.line(to:point)}
    }
    p.close();color.setFill();p.fill();ink.setStroke();p.lineWidth=15;p.lineJoinStyle = .round;p.stroke()
}

let tile = NSBezierPath(roundedRect:bounds.insetBy(dx:82,dy:82),xRadius:195,yRadius:195)
NSGradient(starting:NSColor(srgbRed:0.79,green:0.71,blue:1,alpha:1),ending:NSColor(srgbRed:0.49,green:0.36,blue:0.83,alpha:1))!.draw(in:tile,angle:-90)
let t = NSAffineTransform()
t.translateX(by:500,yBy:510); t.rotate(byDegrees:9); t.translateX(by:-500,yBy:-510); t.concat()
func sticker(_ rect:NSRect,_ radius:CGFloat,_ fill:NSColor) {
    rounded(rect,radius,fill)
    let path=NSBezierPath(roundedRect:rect,xRadius:radius,yRadius:radius)
    ink.setStroke(); path.lineWidth=19; path.stroke()
}
sticker(NSRect(x:226,y:196,width:550,height:580),76,ink)
sticker(NSRect(x:226,y:220,width:550,height:580),76,paper)
rounded(NSRect(x:236,y:647,width:530,height:142),65,pastel[0])
rounded(NSRect(x:236,y:640,width:530,height:70),0,pastel[0])
line([NSPoint(x:236,y:640),NSPoint(x:766,y:640)],ink,18)
for x:CGFloat in [334,477,620] {sticker(NSRect(x:x,y:722,width:48,height:123),24,pastel[1])}
for x:CGFloat in [387,601] {
    ink.setFill(); NSBezierPath(ovalIn:NSRect(x:x-22,y:446,width:44,height:65)).fill()
    pastel[0].setFill(); NSBezierPath(ovalIn:NSRect(x:x-48,y:389,width:96,height:46)).fill()
}
let smile=NSBezierPath()
smile.move(to:NSPoint(x:453,y:440)); smile.curve(to:NSPoint(x:535,y:440),controlPoint1:NSPoint(x:461,y:382),controlPoint2:NSPoint(x:527,y:382))
ink.setStroke(); smile.lineWidth=19; smile.lineCapStyle = .round; smile.stroke()
star(750,290,145,pastel[1])
star(182,606,56,pastel[1])
image.unlockFocus()
let rep=NSBitmapImageRep(data:image.tiffRepresentation!)!
let data=rep.representation(using:.png,properties:[:])!
try data.write(to:URL(fileURLWithPath:CommandLine.arguments[1]))
