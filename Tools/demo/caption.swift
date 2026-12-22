// caption.swift — burns captions into a screen recording of Andemos.
//
// Usage:
//   swift Tools/demo/caption.swift <input.mov|mp4> <captions.json> <output.mp4> [width] [segments]
//   swift Tools/demo/caption.swift --concat <output.mp4> <input1.mp4> <input2.mp4> ...
//
// The captions file is a JSON array of { "start": seconds, "end": seconds,
// "text": "…" }, with times measured on the edited clip. `segments` keeps
// only the listed parts of the recording, joined in order, e.g. "0-12.5,20-34"
// (the pauses between taps are cut); omit it to keep everything. Each caption is drawn
// with a CATextLayer on a translucent rounded band, in a strip added below the
// phone's screen, so a caption never covers the app's own controls. The video
// is scaled to `width` (default 720) and exported as H.264.

import AppKit
import AVFoundation
import CoreText
import Foundation
import QuartzCore

struct Caption: Decodable {
    let start: Double
    let end: Double
    let text: String
}

func fail(_ message: String) -> Never {
    FileHandle.standardError.write((message + "\n").data(using: .utf8)!)
    exit(1)
}

func export(_ session: AVAssetExportSession, to output: URL) async {
    try? FileManager.default.removeItem(at: output)
    do {
        try await session.export(to: output, as: .mp4)
    } catch {
        fail("Export failed: \(error)")
    }
}

/// The size presets (1280x720 and so on) fit a landscape box and would shrink a
/// portrait phone recording, and the quality presets pick their own bitrate. So
/// the captioned video is exported at the highest quality, at the render size
/// set on the video composition, and then re-encoded at a set bitrate.
/// VIA_DEMO_BITRATE overrides the default of 2.4 Mbit/s.
let bitrate = Int(ProcessInfo.processInfo.environment["VIA_DEMO_BITRATE"] ?? "") ?? 2_400_000

/// Re-encodes `input` as H.264 at `bitrate`, keeping its size and frame times.
func transcode(_ input: URL, to output: URL) async {
    let asset = AVURLAsset(url: input)
    guard let track = try? await asset.loadTracks(withMediaType: .video).first else { fail("No video in \(input.path)") }
    let size = try! await track.load(.naturalSize)
    try? FileManager.default.removeItem(at: output)

    let reader = try! AVAssetReader(asset: asset)
    let readerOutput = AVAssetReaderTrackOutput(track: track, outputSettings: [
        kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange,
    ])
    let provider = reader.outputProvider(for: readerOutput)

    let writer = try! AVAssetWriter(outputURL: output, fileType: .mp4)
    let writerInput = AVAssetWriterInput(mediaType: .video, outputSettings: [
        AVVideoCodecKey: AVVideoCodecType.h264,
        AVVideoWidthKey: Int(size.width),
        AVVideoHeightKey: Int(size.height),
        AVVideoCompressionPropertiesKey: [
            AVVideoAverageBitRateKey: bitrate,
            AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel,
            AVVideoMaxKeyFrameIntervalKey: 60,
        ],
    ])
    writer.shouldOptimizeForNetworkUse = true
    let receiver = writer.inputReceiver(for: writerInput)

    do {
        try reader.start()
        try writer.start()
        writer.startSession(atSourceTime: .zero)
        while let sample = try await provider.next() {
            try await receiver.append(sample)
        }
        receiver.finish()
    } catch {
        fail("Re-encoding failed: \(error)")
    }
    await writer.finishWriting()
    if writer.status != .completed { fail("Re-encoding failed: \(String(describing: writer.error))") }
}

@MainActor
func caption(input: URL, captionsURL: URL, output: URL, width: Int, segments: [(Double, Double)]) async {
    let asset = AVURLAsset(url: input)
    guard let track = try? await asset.loadTracks(withMediaType: .video).first else { fail("No video track in \(input.path)") }
    let naturalSize = try! await track.load(.naturalSize)
    let transform = try! await track.load(.preferredTransform)
    let duration = try! await asset.load(.duration).seconds
    let oriented = naturalSize.applying(transform)
    let sourceSize = CGSize(width: abs(oriented.width), height: abs(oriented.height))

    let parts = (segments.isEmpty ? [(0, duration)] : segments).map { (max(0, $0.0), min(duration, $0.1)) }
    guard parts.allSatisfy({ $0.1 > $0.0 }) else { fail("Empty segment in \(parts)") }

    let composition = AVMutableComposition()
    let compositionTrack = composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid)!
    var cursor = CMTime.zero
    for (start, end) in parts {
        let range = CMTimeRange(start: CMTime(seconds: start, preferredTimescale: 600),
                                end: CMTime(seconds: end, preferredTimescale: 600))
        try! compositionTrack.insertTimeRange(range, of: track, at: cursor)
        cursor = cursor + range.duration
    }

    // Even dimensions for H.264. The caption strip sits below the phone's
    // screen, so a caption never covers the app.
    let scale = Double(width) / sourceSize.width
    let W = Double(width)
    let videoHeight = (sourceSize.height * scale / 2).rounded() * 2
    let stripHeight = (W * 0.27 / 2).rounded() * 2
    let renderSize = CGSize(width: W, height: videoHeight + stripHeight)

    var layerConfiguration = AVVideoCompositionLayerInstruction.Configuration(assetTrack: compositionTrack)
    layerConfiguration.setTransform(transform.concatenating(CGAffineTransform(scaleX: scale, y: scale)), at: .zero)
    let instruction = AVVideoCompositionInstruction(configuration: .init(
        layerInstructions: [AVVideoCompositionLayerInstruction(configuration: layerConfiguration)],
        timeRange: CMTimeRange(start: .zero, duration: cursor)))

    var videoConfiguration = AVVideoComposition.Configuration()
    videoConfiguration.renderSize = renderSize
    videoConfiguration.frameDuration = CMTime(value: 1, timescale: 30)
    videoConfiguration.instructions = [instruction]

    // Core Animation's origin is the bottom left: the strip is at y = 0.
    let parent = CALayer()
    parent.frame = CGRect(origin: .zero, size: renderSize)
    let videoLayer = CALayer()
    videoLayer.frame = parent.frame
    parent.addSublayer(videoLayer)

    let strip = CALayer()
    strip.frame = CGRect(x: 0, y: 0, width: W, height: stripHeight)
    strip.backgroundColor = CGColor(red: 0.11, green: 0.10, blue: 0.13, alpha: 1)
    parent.addSublayer(strip)

    let data = (try? Data(contentsOf: captionsURL)) ?? Data()
    guard let captions = try? JSONDecoder().decode([Caption].self, from: data) else { fail("Could not read \(captionsURL.path)") }

    let fontSize = (W * 0.04).rounded()
    let font = CTFontCreateWithName("HelveticaNeue-Medium" as CFString, fontSize, nil)
    let margin = W * 0.035
    let padding = W * 0.03
    let textWidth = W - 2 * margin - 2 * padding
    let white = CGColor(red: 1, green: 1, blue: 1, alpha: 1)

    for c in captions {
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .center
        let attributed = NSAttributedString(string: c.text, attributes: [
            NSAttributedString.Key(kCTFontAttributeName as String): font,
            NSAttributedString.Key(kCTForegroundColorAttributeName as String): white,
            .paragraphStyle: paragraph,
        ])
        // Measure the wrapped text.
        let framesetter = CTFramesetterCreateWithAttributedString(attributed)
        let fit = CTFramesetterSuggestFrameSizeWithConstraints(framesetter, CFRange(location: 0, length: 0), nil,
                                                               CGSize(width: textWidth, height: .greatestFiniteMagnitude), nil)
        let textHeight = ceil(fit.height) + 2
        let bandHeight = min(stripHeight - 2 * margin * 0.5, textHeight + 2 * padding * 0.7)

        // A translucent rounded band, centered in the strip.
        let band = CALayer()
        band.frame = CGRect(x: margin, y: (stripHeight - bandHeight) / 2, width: W - 2 * margin, height: bandHeight)
        band.backgroundColor = CGColor(red: 1, green: 1, blue: 1, alpha: 0.13)
        band.borderColor = CGColor(red: 1, green: 1, blue: 1, alpha: 0.18)
        band.borderWidth = 1
        band.cornerRadius = fontSize * 0.8
        band.opacity = 0

        let text = CATextLayer()
        text.frame = CGRect(x: padding, y: (bandHeight - textHeight) / 2, width: textWidth, height: textHeight)
        text.string = attributed
        text.isWrapped = true
        text.alignmentMode = .center
        text.contentsScale = 2
        text.display()
        band.addSublayer(text)

        // Fade in, hold, fade out.
        let fade = 0.25
        let total = max(0.1, c.end - c.start)
        let animation = CAKeyframeAnimation(keyPath: "opacity")
        animation.values = [0, 1, 1, 0]
        animation.keyTimes = [0, NSNumber(value: min(0.5, fade / total)), NSNumber(value: max(0.5, 1 - fade / total)), 1]
        animation.beginTime = AVCoreAnimationBeginTimeAtZero + c.start
        animation.duration = total
        animation.isRemovedOnCompletion = false
        animation.fillMode = .both
        band.add(animation, forKey: "opacity")
        parent.addSublayer(band)
    }

    videoConfiguration.animationTool = AVVideoCompositionCoreAnimationTool(configuration: .init(postProcessingAsVideoLayer: videoLayer, containingLayer: parent))
    let videoComposition = AVVideoComposition(configuration: videoConfiguration)

    guard let session = AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetHighestQuality) else { fail("No export session") }
    session.videoComposition = videoComposition
    let intermediate = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".mp4")
    await export(session, to: intermediate)
    await transcode(intermediate, to: output)
    try? FileManager.default.removeItem(at: intermediate)
    print("Wrote \(output.path) (\(String(format: "%.1f", cursor.seconds)) s, \(Int(renderSize.width))×\(Int(renderSize.height)))")
}

@MainActor
func concat(output: URL, inputs: [URL]) async {
    let composition = AVMutableComposition()
    let track = composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid)!
    var cursor = CMTime.zero
    for url in inputs {
        let asset = AVURLAsset(url: url)
        guard let source = try? await asset.loadTracks(withMediaType: .video).first else { fail("No video in \(url.path)") }
        let duration = try! await asset.load(.duration)
        try! track.insertTimeRange(CMTimeRange(start: .zero, duration: duration), of: source, at: cursor)
        cursor = cursor + duration
    }
    guard let session = AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetPassthrough) else { fail("No export session") }
    await export(session, to: output)
    print("Wrote \(output.path) (\(String(format: "%.1f", cursor.seconds)) s)")
}

let args = CommandLine.arguments
if args.count >= 4, args[1] == "--concat" {
    await concat(output: URL(fileURLWithPath: args[2]), inputs: args[3...].map { URL(fileURLWithPath: $0) })
} else if args.count >= 4 {
    let width = args.count > 4 ? Int(args[4]) ?? 720 : 720
    // "0-12.5,20-34" → [(0, 12.5), (20, 34)]
    let segments: [(Double, Double)] = args.count > 5
        ? args[5].split(separator: ",").map { part in
            let bounds = part.split(separator: "-").compactMap { Double($0) }
            guard bounds.count == 2 else { fail("Bad segment: \(part)") }
            return (bounds[0], bounds[1])
        }
        : []
    await caption(input: URL(fileURLWithPath: args[1]), captionsURL: URL(fileURLWithPath: args[2]),
                  output: URL(fileURLWithPath: args[3]), width: width, segments: segments)
} else {
    fail("usage: swift caption.swift <input> <captions.json> <output.mp4> [width] [segments]\n       swift caption.swift --concat <output.mp4> <inputs…>")
}
