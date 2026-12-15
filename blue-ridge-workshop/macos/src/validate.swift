import CoreGraphics
import CryptoKit
import Foundation
import ImageIO

let W = 3840
let H = 2400
let w = 1600
let h = 1000
let space = CGColorSpace(name: CGColorSpace.sRGB)!
func require(_ test: Bool, _ note: String) {
  if !test {
    print("FAILED:", note)
    exit(1)
  }
}
func imageBytes(_ im: CGImage, _ width: Int, _ height: Int) -> Data {
  var a = Data(count: width * height * 4)
  a.withUnsafeMutableBytes { raw in
    let c = CGContext(
      data: raw.baseAddress!, width: width, height: height, bitsPerComponent: 8,
      bytesPerRow: width * 4, space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    c.interpolationQuality = .high
    c.draw(im, in: CGRect(x: 0, y: 0, width: width, height: height))
  }
  return a
}
func compare(_ d: Data, _ b: Data) -> (Double, Double, Double) {
  d.withUnsafeBytes { (p: UnsafeRawBufferPointer) in
    b.withUnsafeBytes { (q: UnsafeRawBufferPointer) in
      var err = 0
      var mag = 0
      var l = 0
      for i in stride(from: 0, to: d.count, by: 4) {
        for c in 0..<3 {
          let diff = Int(p[i + c]) - Int(q[i + c])
          err += diff * diff
          mag += abs(diff)
        }
        l += Int(p[i + 1])
      }
      let count = Double(d.count / 4)
      return (
        Double(mag) / count / 3, 10 * log10(65025 * count * 3 / Double(err)), Double(l) / count
      )
    }
  }
}
func check(_ path: String, _ key: String) throws {
  let s = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil)!
  let total = CGImageSourceGetCount(s)
  require(total == 16 && CGImageSourceGetPrimaryImageIndex(s) == 0, "frame count")
  let m = CGImageSourceCopyMetadataAtIndex(s, 0, nil)!
  let tag = "apple_desktop:" + key
  let raw = CGImageMetadataCopyStringValueWithPath(m, nil, tag as CFString)! as String
  let blob = Data(base64Encoded: raw)!
  let dict = try PropertyListSerialization.propertyList(from: blob, format: nil) as! [String: Any]
  require((dict["ap"] as! [String: Int]) == ["l": 0, "d": 10], "manual frames")
  let table = dict[key == "solar" ? "si" : "ti"] as! [[String: NSNumber]]
  let ids = table.map { $0["i"]!.intValue }
  require(Set(ids) == Set(0..<16), "all image indices used")
  if key == "solar" {
    for z in [90, 270] {
      let side = table.filter { $0["z"]!.intValue == z }
      require(side.count == 16, "pairs on each side")
      var track = [Int]()
      for a in stride(from: -89.99, through: 89.99, by: 0.05) {
        let t = side.min { abs($0["a"]!.doubleValue - a) < abs($1["a"]!.doubleValue - a) }!["i"]!
          .intValue
        if track.last != t { track.append(t) }
      }
      if z == 270 { track.reverse() }
      require(
        track == (z == 90 ? [10, 11, 12, 13, 14, 15, 0, 1, 2] : [2, 3, 4, 5, 6, 7, 8, 9, 10]),
        "solar walk")
      print("Solar", z, track)
    }
  } else {
    let ts = table.map { $0["t"]!.doubleValue }
    require(ts == ts.sorted() && ts.first == 0.0 && ts.last! < 1.0, "full day coverage")
    var visits = [Int]()
    for minute in 0..<1440 {
      let t = ids[ts.lastIndex(where: { $0 <= Double(minute) / 1440 })!]
      if visits.last != t { visits.append(t) }
      if minute < 300 || minute >= 1200 { require(t == 10, "lamp at night") }
    }
    require(
      visits == [10, 11, 12, 13, 14, 15, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10], "24-hour sequence")
    print("Clock", visits)
  }
  var hashes = Set<String>()
  for i in 0..<16 {
    try autoreleasepool {
      let frame = CGImageSourceCreateImageAtIndex(
        s, i, [kCGImageSourceShouldCacheImmediately: true] as CFDictionary)!
      require(
        frame.width == W && frame.height == H
          && CGImageSourceGetStatusAtIndex(s, i) == .statusComplete, "image shape and decode")
      let decoded = imageBytes(frame, W, H)
      let expected = try Data(
        contentsOf: URL(fileURLWithPath: "frames/\(i).rgba"), options: .mappedIfSafe)
      let metric = compare(decoded, expected)
      let digest = SHA256.hash(data: decoded).description
      print(
        String(format: "%02d  error %5.2f  psnr %5.2f  G %6.2f", i, metric.0, metric.1, metric.2),
        digest.suffix(8))
      fflush(stdout)
      require(metric.0 < 4 && metric.1 > 32, "roundtrip tolerance")
      hashes.insert(digest)
      if key == "solar" {
        try imageBytes(frame, w, h).write(to: URL(fileURLWithPath: "preview/\(i).rgba"))
      }
    }
  }
  require(hashes.count == 16, "distinct pictures")
  print(path, "PASS")
}
try check("blue-ridge-workshop-solar.heic", "solar")
try check("blue-ridge-workshop-clock.heic", "h24")
