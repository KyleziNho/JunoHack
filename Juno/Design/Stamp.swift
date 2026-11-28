import SwiftUI

// MARK: - Handwriting

enum Handwriting {
    /// Caveat Brush (SIL OFL, bundled from Google Fonts).
    static let fontName = "CaveatBrush-Regular"
    static func font(_ size: CGFloat) -> Font { .custom(fontName, fixedSize: size) }
    static func relative(_ size: CGFloat, to style: Font.TextStyle = .body) -> Font {
        .custom(fontName, size: size, relativeTo: style)
    }
}

/// A short handwritten line, lowercased like a note on the back of a photo.
struct HandwrittenText: View {
    var text: String
    var size: CGFloat = 18
    var color: Color = JN.Palette.ink
    var body: some View {
        Text(text.lowercased())
            .font(Handwriting.font(size))
            .foregroundStyle(color)
    }
}

// MARK: - Stamp

/// A photo cut into a postage stamp: cream paper edge, the photo inset, an
/// optional small handwritten caption under it. Paper, not glass.
struct StampView: View {
    var asset: String
    var edge: StampShape.Edge
    var width: CGFloat
    var aspect: CGFloat = 1.22            // height / width
    var caption: String? = nil
    var captionColor: Color = JN.Palette.ink
    var paper: Color = JN.Palette.paper
    var shadow = true

    private var height: CGFloat { width * aspect }

    var body: some View {
        VStack(spacing: width * 0.06) {
            stamp
            if let caption {
                HandwrittenText(text: caption, size: max(11, width * 0.15), color: captionColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(width: width * 1.3)
            }
        }
    }

    private var stamp: some View {
        let shape = StampShape(edge: edge)
        let rect = CGRect(x: 0, y: 0, width: width, height: height)
        let tooth = shape.toothRadius(for: rect)
        let inset: CGFloat = {
            switch edge {
            case .perforated: return tooth * 2.1
            case .scalloped: return tooth * 2.6
            case .starburst: return tooth * 2.8
            }
        }()
        return ZStack {
            shape.fill(paper)
            ArtImage(name: asset)
                .frame(width: width - inset * 2, height: height - inset * 2)
                .clipShape(innerClip)
                .overlay(innerClip.stroke(.black.opacity(0.08), lineWidth: 0.5))
        }
        .frame(width: width, height: height)
        .compositingGroup()
        .shadow(color: shadow ? .black.opacity(0.22) : .clear, radius: width * 0.05, y: width * 0.035)
    }

    private var innerClip: AnyShape {
        switch edge {
        case .starburst: AnyShape(RoundedRectangle(cornerRadius: width * 0.16, style: .continuous))
        default: AnyShape(RoundedRectangle(cornerRadius: max(1.5, width * 0.02), style: .continuous))
        }
    }
}

/// An inky circular postmark, for passport pages and the share card.
struct Postmark: View {
    var top: String
    var bottom: String
    var color: Color = JN.Palette.cobalt
    var size: CGFloat = 96

    var body: some View {
        ZStack {
            Circle().strokeBorder(color, lineWidth: size * 0.035)
            Circle().strokeBorder(color, lineWidth: size * 0.015).padding(size * 0.08)
            VStack(spacing: size * 0.02) {
                Text(top.uppercased())
                    .font(.system(size: size * 0.12, weight: .heavy, design: .rounded))
                    .tracking(1.5)
                Image(systemName: "airplane")
                    .font(.system(size: size * 0.16, weight: .bold))
                Text(bottom.uppercased())
                    .font(.system(size: size * 0.1, weight: .bold, design: .rounded))
                    .tracking(1)
            }
            .foregroundStyle(color)
        }
        .frame(width: size, height: size)
        .opacity(0.8)
    }
}

#Preview {
    HStack(spacing: 20) {
        StampView(asset: "stamp-lisbon", edge: .perforated, width: 100, caption: "aug 2019 lisbon")
        StampView(asset: "stamp-tokyo", edge: .scalloped, width: 100, caption: "apr 2016 tokyo")
        StampView(asset: "stamp-bali", edge: .starburst, width: 100, aspect: 1, caption: "jul 2023 bali")
    }
    .padding(30)
    .background(JN.Palette.paperShade)
}
