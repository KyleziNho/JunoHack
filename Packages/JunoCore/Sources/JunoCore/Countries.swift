import Foundation

/// Small country helpers. JunoCore uses ISO 3166 alpha-2 everywhere; ClayGlobe uses alpha-3,
/// so `alpha3(fromAlpha2:)` bridges the two.
public enum Countries {
    /// "PT" -> "🇵🇹". Empty string for anything that is not two ASCII letters.
    public static func flag(_ alpha2: String) -> String {
        let code = alpha2.uppercased()
        guard code.count == 2, code.unicodeScalars.allSatisfy({ ("A"..."Z").contains($0) }) else { return "" }
        var flag = ""
        for scalar in code.unicodeScalars {
            if let s = Unicode.Scalar(127_397 + scalar.value) { flag.unicodeScalars.append(s) }
        }
        return flag
    }

    public static func alpha3(fromAlpha2 code: String) -> String? { a2to3[code.uppercased()] }
    public static func alpha2(fromAlpha3 code: String) -> String? { a3to2[code.uppercased()] }

    /// English (British) display name, "Portugal". Falls back to the code.
    public static func name(_ alpha2: String) -> String {
        let code = alpha2.uppercased()
        if let override = nameOverrides[code] { return override }
        return Locale(identifier: "en_GB").localizedString(forRegionCode: code) ?? code
    }

    private static let nameOverrides = ["GB": "UK", "US": "USA"]

    private static let table = """
    AD AND AE ARE AF AFG AG ATG AI AIA AL ALB AM ARM AO AGO AQ ATA AR ARG AS ASM AT AUT AU AUS \
    AW ABW AX ALA AZ AZE BA BIH BB BRB BD BGD BE BEL BF BFA BG BGR BH BHR BI BDI BJ BEN BL BLM \
    BM BMU BN BRN BO BOL BQ BES BR BRA BS BHS BT BTN BV BVT BW BWA BY BLR BZ BLZ CA CAN CC CCK \
    CD COD CF CAF CG COG CH CHE CI CIV CK COK CL CHL CM CMR CN CHN CO COL CR CRI CU CUB CV CPV \
    CW CUW CX CXR CY CYP CZ CZE DE DEU DJ DJI DK DNK DM DMA DO DOM DZ DZA EC ECU EE EST EG EGY \
    EH ESH ER ERI ES ESP ET ETH FI FIN FJ FJI FK FLK FM FSM FO FRO FR FRA GA GAB GB GBR GD GRD \
    GE GEO GF GUF GG GGY GH GHA GI GIB GL GRL GM GMB GN GIN GP GLP GQ GNQ GR GRC GS SGS GT GTM \
    GU GUM GW GNB GY GUY HK HKG HM HMD HN HND HR HRV HT HTI HU HUN ID IDN IE IRL IL ISR IM IMN \
    IN IND IO IOT IQ IRQ IR IRN IS ISL IT ITA JE JEY JM JAM JO JOR JP JPN KE KEN KG KGZ KH KHM \
    KI KIR KM COM KN KNA KP PRK KR KOR KW KWT KY CYM KZ KAZ LA LAO LB LBN LC LCA LI LIE LK LKA \
    LR LBR LS LSO LT LTU LU LUX LV LVA LY LBY MA MAR MC MCO MD MDA ME MNE MF MAF MG MDG MH MHL \
    MK MKD ML MLI MM MMR MN MNG MO MAC MP MNP MQ MTQ MR MRT MS MSR MT MLT MU MUS MV MDV MW MWI \
    MX MEX MY MYS MZ MOZ NA NAM NC NCL NE NER NF NFK NG NGA NI NIC NL NLD NO NOR NP NPL NR NRU \
    NU NIU NZ NZL OM OMN PA PAN PE PER PF PYF PG PNG PH PHL PK PAK PL POL PM SPM PN PCN PR PRI \
    PS PSE PT PRT PW PLW PY PRY QA QAT RE REU RO ROU RS SRB RU RUS RW RWA SA SAU SB SLB SC SYC \
    SD SDN SE SWE SG SGP SH SHN SI SVN SJ SJM SK SVK SL SLE SM SMR SN SEN SO SOM SR SUR SS SSD \
    ST STP SV SLV SX SXM SY SYR SZ SWZ TC TCA TD TCD TF ATF TG TGO TH THA TJ TJK TK TKL TL TLS \
    TM TKM TN TUN TO TON TR TUR TT TTO TV TUV TW TWN TZ TZA UA UKR UG UGA UM UMI US USA UY URY \
    UZ UZB VA VAT VC VCT VE VEN VG VGB VI VIR VN VNM VU VUT WF WLF WS WSM XK XKX YE YEM YT MYT \
    ZA ZAF ZM ZMB ZW ZWE
    """

    private static let pairs: [(String, String)] = {
        let parts = table.split(whereSeparator: { $0 == " " || $0 == "\n" }).map(String.init)
        return stride(from: 0, to: parts.count - 1, by: 2).map { (parts[$0], parts[$0 + 1]) }
    }()
    private static let a2to3: [String: String] = Dictionary(pairs, uniquingKeysWith: { a, _ in a })
    private static let a3to2: [String: String] = Dictionary(pairs.map { ($1, $0) }, uniquingKeysWith: { a, _ in a })
}
