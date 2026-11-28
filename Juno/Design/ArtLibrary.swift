import SwiftUI
import UIKit

// MARK: - The one place art is looked up
//
// Every image in the app is asked for by name ("stamp-lisbon", "face-maya").
// If the asset catalog has an image with that name (imported from Art/), it is
// used; otherwise a generated placeholder (gradient scene + SF Symbol) is drawn.
// Swapping in real art is therefore one step: drop images into the catalog
// with these names (Tools/import_art.sh does it from Art/manifest.json).

enum ArtLibrary {
    @MainActor private static var cache: [String: UIImage?] = [:]

    @MainActor static func image(named name: String) -> UIImage? {
        if let hit = cache[name] { return hit }
        let image = UIImage(named: name)
        cache[name] = image
        return image
    }

    /// Placeholder look per asset name.
    struct Placeholder {
        var top: Color
        var bottom: Color
        var sun: Color
        var hill: Color
        var symbol: String
    }

    static func placeholder(for name: String) -> Placeholder {
        let key = name.replacingOccurrences(of: "stamp-", with: "")
        switch key {
        case "lisbon": return .init(top: Color(hex: 0xFFB36B), bottom: Color(hex: 0xFF5A1F), sun: Color(hex: 0xFFE27A), hill: Color(hex: 0xC2410C), symbol: "tram.fill")
        case "tokyo": return .init(top: Color(hex: 0xFF8CC6), bottom: Color(hex: 0x7A5CFF), sun: Color(hex: 0xFFF1A8), hill: Color(hex: 0x3B2A8F), symbol: "building.2.fill")
        case "newyork": return .init(top: Color(hex: 0x9FC6FF), bottom: Color(hex: 0x3A5BFF), sun: Color(hex: 0xFFD66B), hill: Color(hex: 0x1E2F9E), symbol: "building.columns.fill")
        case "bali": return .init(top: Color(hex: 0x8CF0D6), bottom: Color(hex: 0x15A6A0), sun: Color(hex: 0xFFE680), hill: Color(hex: 0x0B6E5A), symbol: "leaf.fill")
        case "capetown": return .init(top: Color(hex: 0xFFD3A1), bottom: Color(hex: 0xFF7A59), sun: Color(hex: 0xFFF4C2), hill: Color(hex: 0x7A3B2E), symbol: "mountain.2.fill")
        case "paris": return .init(top: Color(hex: 0xC9B6FF), bottom: Color(hex: 0xFF6FB5), sun: Color(hex: 0xFFE9F3), hill: Color(hex: 0x7B2E83), symbol: "music.note")
        case "mexicocity": return .init(top: Color(hex: 0xFFE07A), bottom: Color(hex: 0xFF8A3D), sun: Color(hex: 0xFFFFFF), hill: Color(hex: 0x2FA36B), symbol: "sun.max.fill")
        default:
            let h = abs(key.hashStable) % 5
            let sets: [Placeholder] = [
                .init(top: JN.Palette.skyTop, bottom: JN.Palette.cobalt, sun: .white, hill: JN.Palette.skyDeep, symbol: "camera.fill"),
                .init(top: Color(hex: 0xFFB36B), bottom: JN.Palette.tangerine, sun: .white, hill: Color(hex: 0xB83A0C), symbol: "mappin"),
                .init(top: Color(hex: 0x8CF0D6), bottom: JN.Palette.crossedDeep, sun: .white, hill: Color(hex: 0x0B6E3A), symbol: "airplane"),
                .init(top: Color(hex: 0xFF9ED2), bottom: JN.Palette.bubblegum, sun: .white, hill: Color(hex: 0x9E2A66), symbol: "heart.fill"),
                .init(top: Color(hex: 0xFFE27A), bottom: JN.Palette.sunshine, sun: .white, hill: Color(hex: 0xB87A00), symbol: "star.fill"),
            ]
            return sets[h]
        }
    }
}

extension String {
    /// FNV-1a, stable across launches (unlike `hashValue`).
    var hashStable: Int {
        var h: UInt32 = 2166136261
        for b in utf8 { h ^= UInt32(b); h = h &* 16777619 }
        return Int(h & 0x7FFF_FFFF)
    }
}

/// An image by asset name, falling back to the generated placeholder scene.
struct ArtImage: View {
    var name: String
    var body: some View {
        if let image = ArtLibrary.image(named: name) {
            Image(uiImage: image).resizable().scaledToFill()
        } else {
            PlaceholderScene(spec: ArtLibrary.placeholder(for: name))
        }
    }
}

/// A tiny abstract "photo": gradient sky, a sun, two hills, a symbol.
struct PlaceholderScene: View {
    var spec: ArtLibrary.Placeholder
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack {
                LinearGradient(colors: [spec.top, spec.bottom], startPoint: .top, endPoint: .bottom)
                Circle()
                    .fill(spec.sun)
                    .frame(width: w * 0.42, height: w * 0.42)
                    .shadow(color: spec.sun.opacity(0.8), radius: w * 0.08)
                    .position(x: w * 0.68, y: h * 0.34)
                Ellipse()
                    .fill(spec.hill.opacity(0.55))
                    .frame(width: w * 1.3, height: h * 0.55)
                    .position(x: w * 0.2, y: h * 0.98)
                Ellipse()
                    .fill(spec.hill)
                    .frame(width: w * 1.2, height: h * 0.45)
                    .position(x: w * 0.85, y: h * 1.04)
                Image(systemName: spec.symbol)
                    .font(.system(size: min(w, h) * 0.3, weight: .bold))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.18), radius: 4, y: 2)
                    .position(x: w * 0.36, y: h * 0.56)
            }
        }
        .clipped()
    }
}
