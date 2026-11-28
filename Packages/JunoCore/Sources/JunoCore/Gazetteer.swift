import Foundation

/// A tiny offline list of big cities, so most buckets get a name with no network call.
public enum Gazetteer {
    public struct City: Sendable, Hashable {
        public let name: String
        public let countryCode: String
        public let latitude: Double
        public let longitude: Double
    }

    /// Nearest listed city within `km` of the point, or nil.
    public static func nearest(latitude: Double, longitude: Double, within km: Double = 40) -> City? {
        var best: (City, Double)?
        for city in cities {
            let d = distanceKm(latitude, longitude, city.latitude, city.longitude)
            if d <= km, d < (best?.1 ?? .infinity) { best = (city, d) }
        }
        return best?.0
    }

    public static func city(named name: String) -> City? {
        cities.first { $0.name.caseInsensitiveCompare(name) == .orderedSame }
    }

    static func distanceKm(_ lat1: Double, _ lon1: Double, _ lat2: Double, _ lon2: Double) -> Double {
        let r = 6371.0
        let dLat = (lat2 - lat1) * .pi / 180
        let dLon = (lon2 - lon1) * .pi / 180
        let a = sin(dLat / 2) * sin(dLat / 2)
            + cos(lat1 * .pi / 180) * cos(lat2 * .pi / 180) * sin(dLon / 2) * sin(dLon / 2)
        return 2 * r * asin(min(1, sqrt(a)))
    }

    private static let raw = """
    Lisbon|PT|38.7223|-9.1393
    Porto|PT|41.1579|-8.6291
    Paris|FR|48.8566|2.3522
    Nice|FR|43.7102|7.2620
    Lyon|FR|45.7640|4.8357
    Tokyo|JP|35.6762|139.6503
    Kyoto|JP|35.0116|135.7681
    Osaka|JP|34.6937|135.5023
    New York|US|40.7128|-74.0060
    Los Angeles|US|34.0522|-118.2437
    San Francisco|US|37.7749|-122.4194
    Chicago|US|41.8781|-87.6298
    Miami|US|25.7617|-80.1918
    Austin|US|30.2672|-97.7431
    Seattle|US|47.6062|-122.3321
    Boston|US|42.3601|-71.0589
    Las Vegas|US|36.1699|-115.1398
    Honolulu|US|21.3069|-157.8583
    Washington|US|38.9072|-77.0369
    Barcelona|ES|41.3874|2.1686
    Madrid|ES|40.4168|-3.7038
    Seville|ES|37.3891|-5.9845
    Ibiza|ES|38.9067|1.4206
    Mallorca|ES|39.5696|2.6502
    London|GB|51.5072|-0.1276
    Edinburgh|GB|55.9533|-3.1883
    Manchester|GB|53.4808|-2.2426
    Bristol|GB|51.4545|-2.5879
    Brighton|GB|50.8225|-0.1372
    Glasgow|GB|55.8642|-4.2518
    Dublin|IE|53.3498|-6.2603
    Bali|ID|-8.6500|115.2167
    Jakarta|ID|-6.2088|106.8456
    Berlin|DE|52.5200|13.4050
    Munich|DE|48.1351|11.5820
    Hamburg|DE|53.5511|9.9937
    Amsterdam|NL|52.3676|4.9041
    Brussels|BE|50.8503|4.3517
    Copenhagen|DK|55.6761|12.5683
    Stockholm|SE|59.3293|18.0686
    Oslo|NO|59.9139|10.7522
    Helsinki|FI|60.1699|24.9384
    Reykjavik|IS|64.1466|-21.9426
    Rome|IT|41.9028|12.4964
    Florence|IT|43.7696|11.2558
    Milan|IT|45.4642|9.1900
    Venice|IT|45.4408|12.3155
    Naples|IT|40.8518|14.2681
    Vienna|AT|48.2082|16.3738
    Prague|CZ|50.0755|14.4378
    Budapest|HU|47.4979|19.0402
    Warsaw|PL|52.2297|21.0122
    Kraków|PL|50.0647|19.9450
    Zurich|CH|47.3769|8.5417
    Geneva|CH|46.2044|6.1432
    Athens|GR|37.9838|23.7275
    Santorini|GR|36.3932|25.4615
    Istanbul|TR|41.0082|28.9784
    Dubrovnik|HR|42.6507|18.0944
    Split|HR|43.5081|16.4402
    Marrakesh|MA|31.6295|-7.9811
    Cairo|EG|30.0444|31.2357
    Cape Town|ZA|-33.9249|18.4241
    Nairobi|KE|-1.2921|36.8219
    Dubai|AE|25.2048|55.2708
    Tel Aviv|IL|32.0853|34.7818
    Mumbai|IN|19.0760|72.8777
    Delhi|IN|28.7041|77.1025
    Bangkok|TH|13.7563|100.5018
    Chiang Mai|TH|18.7883|98.9853
    Phuket|TH|7.8804|98.3923
    Singapore|SG|1.3521|103.8198
    Kuala Lumpur|MY|3.1390|101.6869
    Hanoi|VN|21.0278|105.8342
    Ho Chi Minh City|VN|10.8231|106.6297
    Hong Kong|HK|22.3193|114.1694
    Seoul|KR|37.5665|126.9780
    Taipei|TW|25.0330|121.5654
    Shanghai|CN|31.2304|121.4737
    Beijing|CN|39.9042|116.4074
    Manila|PH|14.5995|120.9842
    Sydney|AU|-33.8688|151.2093
    Melbourne|AU|-37.8136|144.9631
    Auckland|NZ|-36.8485|174.7633
    Queenstown|NZ|-45.0312|168.6626
    Toronto|CA|43.6532|-79.3832
    Vancouver|CA|49.2827|-123.1207
    Montreal|CA|45.5017|-73.5673
    Mexico City|MX|19.4326|-99.1332
    Tulum|MX|20.2114|-87.4654
    Havana|CU|23.1136|-82.3666
    Bogotá|CO|4.7110|-74.0721
    Lima|PE|-12.0464|-77.0428
    Cusco|PE|-13.5319|-71.9675
    Rio de Janeiro|BR|-22.9068|-43.1729
    São Paulo|BR|-23.5505|-46.6333
    Buenos Aires|AR|-34.6037|-58.3816
    Santiago|CL|-33.4489|-70.6693
    """

    public static let cities: [City] = raw.split(separator: "\n").compactMap { line in
        let f = line.trimmingCharacters(in: .whitespaces).split(separator: "|").map(String.init)
        guard f.count == 4, let lat = Double(f[2]), let lon = Double(f[3]) else { return nil }
        return City(name: f[0], countryCode: f[1], latitude: lat, longitude: lon)
    }
}
