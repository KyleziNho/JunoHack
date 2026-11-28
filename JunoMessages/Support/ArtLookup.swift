import SwiftUI
import UIKit
import ImageIO

/// The one place art is looked up. Every asset has a file name (from the art
/// agent's `Art/` folder, copied into the extension bundle as loose files) and
/// a drawn placeholder, so a missing or renamed file never breaks a bubble.
/// Swap art by changing the file names here.
enum JunoArt: String, CaseIterable {
    case envelopeSealed
    case envelopeTilt
    case scratchClay
    case scratchMint
    case icon

    var fileNames: [String] {
        switch self {
        case .envelopeSealed: ["envelope_sealed.png"]
        case .envelopeTilt: ["envelope_sealed_tilt.png", "envelope_sealed.png"]
        case .scratchClay: ["scratch_lilac.jpg"]
        case .scratchMint: ["scratch_mint.jpg"]
        case .icon: ["imessage_icon_1024x768.png"]
        }
    }

    /// Longest side the art is decoded at (points x 3). Keeps the extension's
    /// memory small: transcript bubbles each run their own view controller.
    var maxPixels: CGFloat {
        switch self {
        case .scratchClay, .scratchMint: 600
        case .icon: 700
        default: 540
        }
    }

    var uiImage: UIImage? { ArtCache.image(files: fileNames, maxPixels: maxPixels) }

    /// A crossing photo by place name: the shared catalog's "stamp-lisbon"
    /// (or "stamp-lisbon-friend"), else a loose crossing_lisbon.jpg.
    static func crossingPhoto(for place: String, friend: Bool = false) -> UIImage? {
        let slug = place.lowercased().filter { $0.isLetter }
        let catalog = friend ? ["stamp-\(slug)-friend", "stamp-\(slug)"] : ["stamp-\(slug)"]
        let names = friend ? ["crossing_\(slug)_friend.jpg", "crossing_\(slug).jpg"] : ["crossing_\(slug).jpg"]
        return ArtCache.image(catalog: catalog, files: names, maxPixels: 360)
    }

    /// The OnlyBills 3D faces (Art/faces) assigned to the demo cast, as in
    /// Art/manifest.json. "You"
    /// and the demo sender's display name share a face.
    static let faces: [String: String] = [
        "you": "blue-1", "sam": "blue-1", "maya": "pink-1", "leo": "green-2",
        "sofia": "purple-1", "kenji": "orange-2",
    ]

    /// A face for a person's name. Unknown names get a stable face from the
    /// same set (FNV-1a of the name), never initials.
    static func avatar(for name: String) -> UIImage? {
        let slug = name.lowercased().filter { $0.isLetter }
        let file: String
        if let known = faces[slug] {
            file = known
        } else {
            let all = ["blue", "purple", "pink", "red", "orange", "yellow", "green", "teal"]
                .flatMap { c in (1...3).map { "\(c)-\($0)" } }
            var h: UInt32 = 2166136261
            for b in slug.utf8 { h = (h ^ UInt32(b)) &* 16777619 }
            file = all[Int(h % UInt32(all.count))]
        }
        return ArtCache.image(catalog: ["face-\(slug)", "face-\(file)"], files: ["\(file).png"], maxPixels: 240)
    }
}

/// Downsampled, memoised loads of loose bundle files.
enum ArtCache {
    private static let cache = NSCache<NSString, UIImage>()

    static func image(catalog: [String] = [], files: [String], maxPixels: CGFloat) -> UIImage? {
        for name in catalog {
            let key = "catalog:\(name)@\(Int(maxPixels))" as NSString
            if let hit = cache.object(forKey: key) { return hit }
            guard let full = UIImage(named: name) else { continue }
            let longest = max(full.size.width * full.scale, full.size.height * full.scale)
            let factor = min(1, maxPixels / max(1, longest))
            let target = CGSize(width: full.size.width * full.scale * factor / 3,
                                height: full.size.height * full.scale * factor / 3)
            let image = full.preparingThumbnail(of: CGSize(width: target.width * 3, height: target.height * 3))
                .map { UIImage(cgImage: $0.cgImage!, scale: 3, orientation: .up) } ?? full
            cache.setObject(image, forKey: key)
            return image
        }
        for file in files {
            let key = "\(file)@\(Int(maxPixels))" as NSString
            if let hit = cache.object(forKey: key) { return hit }
            let parts = file.split(separator: ".", maxSplits: 1).map(String.init)
            guard parts.count == 2 else { continue }
            let url = Bundle.main.url(forResource: parts[0], withExtension: parts[1])
                ?? Bundle.main.url(forResource: parts[0], withExtension: parts[1], subdirectory: "Art")
            guard let url, let image = downsample(url, maxPixels: maxPixels) else { continue }
            cache.setObject(image, forKey: key)
            return image
        }
        return nil
    }

    private static func downsample(_ url: URL, maxPixels: CGFloat) -> UIImage? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, [kCGImageSourceShouldCache: false] as CFDictionary)
        else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixels,
        ]
        guard let cg = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else { return nil }
        return UIImage(cgImage: cg, scale: 3, orientation: .up)
    }
}

/// An art image with its drawn placeholder.
struct ArtImage<Placeholder: View>: View {
    var art: JunoArt
    var contentMode: ContentMode = .fit
    @ViewBuilder var placeholder: () -> Placeholder

    var body: some View {
        if let image = art.uiImage {
            Image(uiImage: image).resizable().aspectRatio(contentMode: contentMode)
        } else {
            placeholder()
        }
    }
}
