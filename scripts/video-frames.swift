// Extracts frames from a simulator recording (no ffmpeg needed): swift scripts/video-frames.swift in.mp4 outDir [fps]
// Used for the interaction comparison with Apple (F22).
import AVFoundation
import AppKit

let args = CommandLine.arguments
let asset = AVURLAsset(url: URL(fileURLWithPath: args[1]))
let out = URL(fileURLWithPath: args[2])
let fps = args.count > 3 ? Double(args[3])! : 30
try? FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
let generator = AVAssetImageGenerator(asset: asset)
generator.requestedTimeToleranceBefore = .zero
generator.requestedTimeToleranceAfter = .zero
let duration = CMTimeGetSeconds(asset.duration)
print("duration \(duration)s")
var index = 0
var t = 0.0
while t < duration {
    let time = CMTime(seconds: t, preferredTimescale: 600)
    if let image = try? generator.copyCGImage(at: time, actualTime: nil) {
        let rep = NSBitmapImageRep(cgImage: image)
        let data = rep.representation(using: .png, properties: [:])!
        try data.write(to: out.appendingPathComponent(String(format: "f%04d_%05.0fms.png", index, t * 1000)))
    }
    index += 1
    t += 1 / fps
}
print("\(index) frames")
