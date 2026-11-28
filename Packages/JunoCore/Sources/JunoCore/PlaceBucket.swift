import Foundation

/// A coarse place-and-month cell: "somewhere in Lisbon, in August 2019".
///
/// The cell is a 0.25 degree latitude/longitude grid square (about 28 km north to south), so
/// it is roughly city sized. Coordinates stored here are always the cell centre, never the
/// exact photo coordinate, even in the local cache.
public struct PlaceBucket: Codable, Hashable, Sendable, Identifiable {
    public static let cellSizeDegrees: Double = 0.25

    public var cell: String
    public var month: String
    public var countryCode: String
    public var name: String
    public var latitude: Double
    public var longitude: Double
    /// Local only. Never encoded into a message.
    public var firstSeen: Date?
    /// Local only. Never encoded into a message.
    public var lastSeen: Date?
    /// Local only. Never encoded into a message.
    public var photoCount: Int

    public init(cell: String, month: String, countryCode: String, name: String,
                latitude: Double, longitude: Double,
                firstSeen: Date? = nil, lastSeen: Date? = nil, photoCount: Int = 0) {
        self.cell = cell
        self.month = month
        self.countryCode = countryCode.uppercased()
        self.name = name
        self.latitude = latitude
        self.longitude = longitude
        self.firstSeen = firstSeen
        self.lastSeen = lastSeen
        self.photoCount = photoCount
    }

    /// Buckets a raw point. The coordinate is snapped to the cell centre.
    public init(latitude: Double, longitude: Double, date: Date,
                countryCode: String, name: String, photoCount: Int = 1) {
        let cell = PlaceBucket.cell(latitude: latitude, longitude: longitude)
        let centre = PlaceBucket.centre(ofCell: cell) ?? (latitude, longitude)
        self.init(cell: cell, month: PlaceBucket.month(for: date), countryCode: countryCode,
                  name: name, latitude: centre.latitude, longitude: centre.longitude,
                  firstSeen: date, lastSeen: date, photoCount: photoCount)
    }

    public var id: String { key }
    public var key: String { "\(cell)|\(month)" }
    public var flag: String { Countries.flag(countryCode) }

    public var monthDate: Date? {
        let parts = month.split(separator: "-")
        guard parts.count == 2, let y = Int(parts[0]), let m = Int(parts[1]) else { return nil }
        return DateComponents(calendar: .utc, timeZone: .gmt, year: y, month: m, day: 1).date
    }

    /// "Aug 2019". Fixed English month names so the copy never depends on locale.
    public var monthLabel: String {
        let parts = month.split(separator: "-")
        guard parts.count == 2, let m = Int(parts[1]), (1...12).contains(m) else { return month }
        return "\(PlaceBucket.shortMonths[m - 1]) \(parts[0])"
    }

    static let shortMonths = ["Jan", "Feb", "Mar", "Apr", "May", "Jun",
                              "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]

    // MARK: - Grid

    public static func cell(latitude: Double, longitude: Double) -> String {
        let lat = min(max(latitude, -90), 89.999_999)
        var lon = longitude.truncatingRemainder(dividingBy: 360)
        if lon >= 180 { lon -= 360 }
        if lon < -180 { lon += 360 }
        let i = Int((lat / cellSizeDegrees).rounded(.down))
        let j = Int((lon / cellSizeDegrees).rounded(.down))
        return "g:\(i):\(j)"
    }

    static func indices(ofCell cell: String) -> (Int, Int)? {
        let parts = cell.split(separator: ":")
        guard parts.count == 3, parts[0] == "g", let i = Int(parts[1]), let j = Int(parts[2])
        else { return nil }
        return (i, j)
    }

    public static func centre(ofCell cell: String) -> (latitude: Double, longitude: Double)? {
        guard let (i, j) = indices(ofCell: cell) else { return nil }
        return ((Double(i) + 0.5) * cellSizeDegrees, (Double(j) + 0.5) * cellSizeDegrees)
    }

    /// The 3x3 block of cells around `cell`, including itself (first). Wraps at the antimeridian.
    public static func neighbourCells(of cell: String) -> [String] {
        guard let (i, j) = indices(ofCell: cell) else { return [cell] }
        let columns = Int(360 / cellSizeDegrees)
        let half = columns / 2
        var result = [cell]
        for di in -1...1 {
            for dj in -1...1 where !(di == 0 && dj == 0) {
                var nj = j + dj
                if nj >= half { nj -= columns }
                if nj < -half { nj += columns }
                result.append("g:\(i + di):\(nj)")
            }
        }
        return result
    }

    public static func month(for date: Date) -> String {
        let c = Calendar.utc.dateComponents([.year, .month], from: date)
        return String(format: "%04d-%02d", c.year ?? 1970, c.month ?? 1)
    }
}

extension Calendar {
    static let utc: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = .gmt
        return c
    }()
}
