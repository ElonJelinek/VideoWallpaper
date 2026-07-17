import Foundation
import AVFoundation

guard CommandLine.arguments.count == 2 else {
    fputs("usage: inspect_video.swift <movie>\n", stderr)
    exit(2)
}

let asset = AVURLAsset(url: URL(fileURLWithPath: CommandLine.arguments[1]))
guard let track = asset.tracks(withMediaType: .video).first else {
    fputs("no video track\n", stderr)
    exit(1)
}
let transformed = track.naturalSize.applying(track.preferredTransform)
print("duration=\(String(format: "%.3f", CMTimeGetSeconds(asset.duration)))")
print("dimensions=\(Int(abs(transformed.width)))x\(Int(abs(transformed.height)))")
print("fps=\(String(format: "%.3f", track.nominalFrameRate))")
print("audioTracks=\(asset.tracks(withMediaType: .audio).count)")
