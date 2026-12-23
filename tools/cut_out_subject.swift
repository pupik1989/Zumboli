// Cuts the main subject out of each picture with the Mac's own Vision framework (free, on this computer).
// Build: swiftc -O tools/cut_out_subject.swift -o /tmp/cutout
import Foundation
import Vision
import CoreImage
// usage: cutout OUTDIR frame.png...
let args = CommandLine.arguments
let ctx = CIContext()
let cs = CGColorSpace(name: CGColorSpace.sRGB)!
DispatchQueue.concurrentPerform(iterations: args.count - 2) { i in
  autoreleasepool {
    let src = URL(fileURLWithPath: args[i + 2])
    let h = VNImageRequestHandler(url: src)
    let r = VNGenerateForegroundInstanceMaskRequest()
    do {
      try h.perform([r])
      guard let o = r.results?.first else { print("no subject", src.lastPathComponent); return }
      let b = try o.generateMaskedImage(ofInstances: o.allInstances, from: h, croppedToInstancesExtent: false)
      try ctx.writePNGRepresentation(of: CIImage(cvPixelBuffer: b), to: URL(fileURLWithPath: args[1]).appendingPathComponent(src.lastPathComponent), format: .RGBA8, colorSpace: cs)
    } catch { print("failed", src.lastPathComponent, error) }
  }
}
