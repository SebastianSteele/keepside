import AppKit
import CoreGraphics

let size = 1024
let output = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "icon.png"
let space = CGColorSpace(name: CGColorSpace.sRGB)!
let context = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
func color(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat, _ alpha: CGFloat = 1) -> CGColor { CGColor(red: red, green: green, blue: blue, alpha: alpha) }

let tile = CGRect(x: 100, y: 100, width: 824, height: 824)
let shape = CGPath(roundedRect: tile, cornerWidth: 184, cornerHeight: 184, transform: nil)
context.setShadow(offset: CGSize(width: 0, height: -14), blur: 34, color: color(0, 0, 0, 0.34))
context.addPath(shape); context.setFillColor(color(0.055, 0.063, 0.075)); context.fillPath()
context.setShadow(offset: .zero, blur: 0)
context.addPath(shape); context.clip()

let glow = CGGradient(colorsSpace: space, colors: [color(0.48, 0.86, 0.71, 0.20), color(0.48, 0.86, 0.71, 0)] as CFArray, locations: [0, 1])!
context.drawRadialGradient(glow, startCenter: CGPoint(x: 700, y: 760), startRadius: 0, endCenter: CGPoint(x: 700, y: 760), endRadius: 620, options: [])

context.setStrokeColor(color(0.48, 0.86, 0.71)); context.setLineWidth(34); context.setLineCap(.round); context.setLineJoin(.round)
let person = CGMutablePath(); person.addEllipse(in: CGRect(x: 432, y: 574, width: 160, height: 160)); context.addPath(person); context.strokePath()
let shoulders = CGMutablePath(); shoulders.move(to: CGPoint(x: 330, y: 330)); shoulders.addCurve(to: CGPoint(x: 694, y: 330), control1: CGPoint(x: 350, y: 520), control2: CGPoint(x: 674, y: 520)); context.addPath(shoulders); context.strokePath()
context.setStrokeColor(color(1, 1, 1, 0.22)); context.setLineWidth(18)
context.stroke(CGRect(x: 270, y: 250, width: 484, height: 544))

let image = context.makeImage()!
let data = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])!
try data.write(to: URL(fileURLWithPath: output))
