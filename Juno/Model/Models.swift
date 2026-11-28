import SwiftUI
import ClayGlobe

struct Friend: Identifiable, Hashable {
    var id: String
    var name: String
    var face: FaceStyle
    var crossings: Int
    var isYou = false
    /// Fallback 3D face ("teal-2") for people the art manifest doesn't list.
    var faceName: String

    /// Asset catalog name. "face-maya" comes from Art/manifest.json via
    /// Tools/import_art.py; then the colour face; then the drawn cartoon.
    var faceAsset: String {
        ArtLibrary.image(named: "face-\(id)") != nil ? "face-\(id)" : "face-\(faceName)"
    }
}

/// One place and time you and a friend were both at.
struct Crossing: Identifiable, Hashable {
    var id: String                 // JunoCore bucket key when available
    var cityKey: String            // "lisbon", used for asset names
    var place: String              // "Lisbon"
    var spot: String               // "Rua da Rosa, Bairro Alto"
    var countryAlpha3: String      // "PRT" for ClayGlobe flags
    var flag: String
    var latitude: Double
    var longitude: Double
    var month: Date
    var monthLabel: String         // "aug 2019"
    var caption: String            // "lisbon, aug 2019. same street, 2 hours apart"
    var detail: String             // "same street, 2 hours apart"
    var distancePill: String       // "200m apart"
    var timePill: String           // "2 hours apart"
    var youTime: String            // "14:10"
    var friendTime: String         // "16:05"
    var edge: StampShape.Edge
    var frame: Color
    var tilt: Double               // degrees

    var stampAsset: String { "stamp-\(cityKey)" }
    var friendStampAsset: String { "stamp-\(cityKey)-friend" }
    var coordinate: GlobeCoordinate { GlobeCoordinate(latitude: latitude, longitude: longitude) }
    var year: String { month.formatted(.dateTime.year()) }
    /// "lisbon"
    var shortCaption: String { "\(monthLabel) \(place.lowercased())" }
}
