import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let W = 3840
let H = 2400
let count = 16
// Each clock entry pairs minutes since local midnight with a frame index.
let times = [
  (0, 10), (300, 11), (340, 12), (375, 13), (410, 14), (450, 15), (540, 0), (630, 1), (720, 2),
  (810, 3), (900, 4), (1005, 5), (1070, 6), (1095, 7), (1125, 8), (1155, 9), (1200, 10),
]
// Each solar entry pairs an elevation threshold in degrees with the next frame.
let rise: [(Double, Int)] = [
  (-11, 11), (-6.5, 12), (-0.8, 13), (3.5, 14), (8, 15), (15, 0), (25, 1), (36, 2),
]
let fall: [(Double, Int)] = [
  (36, 3), (25, 4), (14, 5), (4, 6), (-0.8, 7), (-4, 8), (-7.5, 9), (-12, 10),
]
func makeSolar() -> [[String: Any]] {
  var positions = [[String: Any]]()
  func add(_ z: Double, _ alt: Double, _ i: Int) {
    positions.append(["i": i, "a": alt, "z": z])
  }
  // A pair of anchors places the change halfway between them. East is rising, west is setting.
  var last = 10
  for (angle, frame) in rise {
    add(90, angle - 0.5, last)
    add(90, angle + 0.5, frame)
    last = frame
  }
  for (angle, frame) in fall {
    add(270, angle + 0.5, last)
    add(270, angle - 0.5, frame)
    last = frame
  }
  return positions
}
func makeMetadata(_ kind: String) throws -> CGImageMetadata {
  var plist: [String: Any] = ["ap": ["l": 0, "d": 10]]
  if kind == "solar" {
    plist["si"] = makeSolar()
  } else {
    plist["ti"] = times.map { minute, index -> [String: Any] in
      ["i": index, "t": Double(minute) / 1440.0]
    }
  }
  let data = try PropertyListSerialization.data(
    fromPropertyList: plist, format: .binary, options: 0)
  let meta = CGImageMetadataCreateMutable()
  let uri = "http://ns.apple.com/namespace/1.0/" as CFString
  let prefix = "apple_desktop" as CFString
  precondition(CGImageMetadataRegisterNamespaceForPrefix(meta, uri, prefix, nil))
  let tag = CGImageMetadataTagCreate(
    uri, prefix, kind as CFString, .string, data.base64EncodedString() as CFString)!
  precondition(CGImageMetadataSetTagWithPath(meta, nil, "apple_desktop:\(kind)" as CFString, tag))
  return meta
}
func raw(_ index: Int) throws -> CGImage {
  let url = URL(fileURLWithPath: "frames/\(index).rgba")
  let data = try Data(contentsOf: url, options: .mappedIfSafe)
  precondition(data.count == W * H * 4)
  return CGImage(
    width: W, height: H, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: W * 4,
    space: CGColorSpace(name: CGColorSpace.sRGB)!,
    bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue),
    provider: CGDataProvider(data: data as CFData)!, decode: nil, shouldInterpolate: true,
    intent: .defaultIntent)!
}
func encode(_ kind: String, _ path: String, _ quality: Double) throws {
  let url = URL(fileURLWithPath: path)
  let meta = try makeMetadata(kind)
  guard
    let dest = CGImageDestinationCreateWithURL(
      url as CFURL, UTType.heic.identifier as CFString, count, nil)
  else { fatalError("HEIC unavailable") }
  let opts = [kCGImageDestinationLossyCompressionQuality: quality] as CFDictionary
  for index in 0..<count {
    try autoreleasepool {
      let im = try raw(index)
      if index == 0 {
        CGImageDestinationAddImageAndMetadata(dest, im, meta, opts)
      } else {
        CGImageDestinationAddImage(dest, im, opts)
      }
    }
  }
  precondition(CGImageDestinationFinalize(dest), "encoding failed")
  print("Saved", path)
}
try encode("solar", "blue-ridge-workshop-solar.heic", 0.91)
try encode("h24", "blue-ridge-workshop-clock.heic", 0.91)
