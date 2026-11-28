import SwiftUI

/// How a made-up person looks when there is no art yet. Original cartoon
/// characters only; never a real person's likeness.
struct FaceStyle: Hashable, Sendable {
    var background: UInt32
    var skin: UInt32
    var hair: UInt32
    var hairStyle: HairStyle
    var cheeks: Bool = true

    enum HairStyle: Hashable, Sendable { case bob, bun, short, curls, long }
}

/// A person as a face: imported art ("face-<id>") if present, else a drawn cartoon.
struct FaceView: View {
    var assetName: String
    var style: FaceStyle
    var size: CGFloat = 44
    var ring: Color? = .white

    var body: some View {
        Group {
            if let image = ArtLibrary.image(named: assetName) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                CartoonFace(style: style)
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .overlay {
            if let ring { Circle().strokeBorder(ring, lineWidth: max(1.5, size * 0.05)) }
        }
        .accessibilityHidden(true)
    }
}

/// A round, friendly cartoon head in a pastel circle.
struct CartoonFace: View {
    var style: FaceStyle

    var body: some View {
        GeometryReader { geo in
            let s = min(geo.size.width, geo.size.height)
            let skin = Color(hex: style.skin)
            let hair = Color(hex: style.hair)
            ZStack {
                Circle().fill(
                    RadialGradient(colors: [Color(hex: style.background).mix(with: .white, by: 0.35), Color(hex: style.background)],
                                   center: .init(x: 0.35, y: 0.3), startRadius: 0, endRadius: s * 0.8))

                // Hair behind the head.
                switch style.hairStyle {
                case .long:
                    RoundedRectangle(cornerRadius: s * 0.3)
                        .fill(hair)
                        .frame(width: s * 0.72, height: s * 0.78)
                        .offset(y: s * 0.12)
                case .bob:
                    RoundedRectangle(cornerRadius: s * 0.26)
                        .fill(hair)
                        .frame(width: s * 0.7, height: s * 0.6)
                        .offset(y: s * 0.04)
                case .bun:
                    Circle().fill(hair).frame(width: s * 0.28).offset(y: -s * 0.36)
                case .curls:
                    ForEach(0..<7, id: \.self) { i in
                        let a = Double(i) / 6 * .pi + .pi
                        Circle().fill(hair).frame(width: s * 0.26)
                            .offset(x: cos(a) * s * 0.26, y: sin(a) * s * 0.22 - s * 0.06)
                    }
                case .short:
                    EmptyView()
                }

                // Body / shoulders.
                Capsule()
                    .fill(Color(hex: style.background).mix(with: .black, by: 0.25))
                    .frame(width: s * 0.78, height: s * 0.5)
                    .offset(y: s * 0.5)

                // Neck and head.
                RoundedRectangle(cornerRadius: s * 0.05).fill(skin.mix(with: .black, by: 0.08))
                    .frame(width: s * 0.16, height: s * 0.16).offset(y: s * 0.24)
                Ellipse()
                    .fill(RadialGradient(colors: [skin.mix(with: .white, by: 0.15), skin],
                                         center: .init(x: 0.4, y: 0.35), startRadius: 0, endRadius: s * 0.35))
                    .frame(width: s * 0.5, height: s * 0.54)
                    .offset(y: -s * 0.02)

                // Fringe.
                Group {
                    switch style.hairStyle {
                    case .short:
                        Capsule().fill(hair).frame(width: s * 0.5, height: s * 0.2).offset(y: -s * 0.23)
                    case .curls:
                        Capsule().fill(hair).frame(width: s * 0.48, height: s * 0.16).offset(y: -s * 0.24)
                    default:
                        Ellipse().fill(hair).frame(width: s * 0.56, height: s * 0.26)
                            .offset(x: -s * 0.02, y: -s * 0.21)
                    }
                }

                // Eyes, cheeks, smile.
                HStack(spacing: s * 0.12) {
                    Capsule().fill(Color(hex: 0x1B1F3B)).frame(width: s * 0.045, height: s * 0.07)
                    Capsule().fill(Color(hex: 0x1B1F3B)).frame(width: s * 0.045, height: s * 0.07)
                }
                .offset(y: s * 0.0)
                if style.cheeks {
                    HStack(spacing: s * 0.22) {
                        Circle().fill(Color(hex: 0xFF7A9A).opacity(0.45)).frame(width: s * 0.08)
                        Circle().fill(Color(hex: 0xFF7A9A).opacity(0.45)).frame(width: s * 0.08)
                    }
                    .offset(y: s * 0.07)
                }
                SmileShape()
                    .stroke(Color(hex: 0x1B1F3B), style: StrokeStyle(lineWidth: max(1, s * 0.025), lineCap: .round))
                    .frame(width: s * 0.12, height: s * 0.05)
                    .offset(y: s * 0.11)
            }
            .frame(width: s, height: s)
        }
        .aspectRatio(1, contentMode: .fit)
    }
}

private struct SmileShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY), control: CGPoint(x: rect.midX, y: rect.maxY * 1.6))
        return p
    }
}

/// Two faces overlapping: you and your friend.
struct FacePair: View {
    var you: Friend
    var friend: Friend
    var size: CGFloat = 36
    var body: some View {
        HStack(spacing: -size * 0.3) {
            FaceView(assetName: you.faceAsset, style: you.face, size: size)
            FaceView(assetName: friend.faceAsset, style: friend.face, size: size)
        }
    }
}
