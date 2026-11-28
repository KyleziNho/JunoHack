import Foundation

/// Codec for `MSMessage.url`. Every Juno bubble is one of these.
public enum JunoMessage: Hashable, Sendable {
    case invite(SealedInvite)
    case reveal(RevealResult)
    case psiInvite(PSI.Invite)
    case psiResponse(PSI.Response)
    case psiFinish(PSI.Finish)

    public static let baseURL = URL(string: "https://juno.app/m")!
    public static let maxURLLength = 4096

    public var kind: String {
        switch self {
        case .invite: "invite"
        case .reveal: "reveal"
        case .psiInvite: "psi1"
        case .psiResponse: "psi2"
        case .psiFinish: "psi3"
        }
    }

    /// The invite or session id shared by every turn of one conversation exchange.
    public var inviteID: String {
        switch self {
        case .invite(let i): i.id
        case .reveal(let r): r.inviteID
        case .psiInvite(let i): i.id
        case .psiResponse(let r): r.inviteID
        case .psiFinish(let f): f.inviteID
        }
    }

    public var url: URL {
        var c = URLComponents(url: Self.baseURL, resolvingAgainstBaseURL: false)!
        let items: [URLQueryItem] = switch self {
        case .invite(let i): i.queryItems
        case .reveal(let r): r.queryItems
        case .psiInvite(let i): i.queryItems
        case .psiResponse(let r): r.queryItems
        case .psiFinish(let f): f.queryItems
        }
        c.queryItems = [URLQueryItem(name: "k", value: kind)] + items
        return c.url!
    }

    public init?(url: URL?) {
        guard let url, let c = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let q = c.queryItems else { return nil }
        switch q["k"] {
        case "invite": guard let v = SealedInvite(queryItems: q) else { return nil }; self = .invite(v)
        case "reveal": guard let v = RevealResult(queryItems: q) else { return nil }; self = .reveal(v)
        case "psi1": guard let v = PSI.Invite(queryItems: q) else { return nil }; self = .psiInvite(v)
        case "psi2": guard let v = PSI.Response(queryItems: q) else { return nil }; self = .psiResponse(v)
        case "psi3": guard let v = PSI.Finish(queryItems: q) else { return nil }; self = .psiFinish(v)
        default: return nil
        }
    }
}
