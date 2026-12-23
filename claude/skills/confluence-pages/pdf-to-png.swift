import Foundation
import Quartz
import AppKit
for path in CommandLine.arguments.dropFirst() {
  let doc = PDFDocument(url: URL(fileURLWithPath: path))!
  var pages:[NSImage]=[]
  for i in 0..<doc.pageCount { let p=doc.page(at:i)!; let b=p.bounds(for:.mediaBox); pages.append(p.thumbnail(of:NSSize(width:b.width*1.35,height:b.height*1.35),for:.mediaBox)) }
  let cols = min(4,pages.count); var k=0; var sheet=0
  while k < pages.count {
    let g=Array(pages[k..<min(k+cols,pages.count)]); let w=g.reduce(0){$0+$1.size.width}; let h=g.map{$0.size.height}.max()!
    let img=NSImage(size:NSSize(width:w,height:h)); img.lockFocus(); NSColor.white.set(); NSRect(x:0,y:0,width:w,height:h).fill(); var x:CGFloat=0
    for p in g { p.draw(at:NSPoint(x:x,y:h-p.size.height),from:.zero,operation:.sourceOver,fraction:1); x+=p.size.width }
    img.unlockFocus()
    let rep=NSBitmapImageRep(data:img.tiffRepresentation!)!
    let out=path.replacingOccurrences(of:".pdf",with:"-\(sheet).png")
    try! rep.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:out)); print(out,doc.pageCount)
    k+=cols; sheet+=1
  }
}
