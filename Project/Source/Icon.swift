import Cocoa
let image = NSImage(size:NSSize(width:1024,height:1024))
image.lockFocus()
NSBezierPath(roundedRect:NSRect(x:80,y:80,width:864,height:864),xRadius:194,yRadius:194).addClip()
func rgb(_ r:CGFloat,_ g:CGFloat,_ b:CGFloat)->NSColor{ NSColor(srgbRed:r,green:g,blue:b,alpha:1) }
NSGradient(starting:rgb(0.41,0.92,1),ending:rgb(0,0.25,0.75))!.draw(in:NSRect(x:0,y:0,width:1024,height:1024),angle:90)
rgb(1,0.91,0.57).setFill()
NSBezierPath(ovalIn:NSRect(x:295,y:239,width:434,height:434)).fill()
for i in 0...2 {
    let y = CGFloat(446-i*104)
    let path = NSBezierPath()
    path.move(to:NSPoint(x:0,y:y))
    path.curve(to:NSPoint(x:1024,y:y),controlPoint1:NSPoint(x:340,y:y+155),controlPoint2:NSPoint(x:680,y:y-155))
    path.line(to:NSPoint(x:1024,y:0))
    path.line(to:.zero)
    [rgb(0.05,0.81,0.85),rgb(0.01,0.57,0.8),rgb(0.01,0.34,0.62)][i].setFill()
    path.fill()
    NSColor.white.setStroke()
    path.lineWidth = i==0 ? 19:6
    path.stroke()
}
image.unlockFocus()
try NSBitmapImageRep(data:image.tiffRepresentation!)!.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:"icon.png"))
