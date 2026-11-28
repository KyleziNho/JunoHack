import Foundation
import JunoCore

/// Which bucket cache this side of the conversation reads.
///
/// Xcode's Messages simulator runs both sides of the conversation ("Kate Bell"
/// and "John Appleseed") in one extension with one App Group, so a single real
/// cache would match itself. In `auto`, the simulator therefore uses the demo
/// seeds by role: whoever composes is the sender ("You"), whoever opens is the
/// receiver ("Maya"). A `-demoSeed sender|receiver` launch argument (or
/// JUNO_DEMO_SEED) and the hidden toggle in the compact view override it.
enum SeedChoice: String, CaseIterable, Identifiable {
    case auto, sender, receiver, photos
    var id: String { rawValue }
    var label: String {
        switch self {
        case .auto: "Auto"
        case .sender: "You"
        case .receiver: "Maya"
        case .photos: "Photos"
        }
    }
}

enum ViewerRole { case composer, opener }

enum DemoSettings {
    static let defaults = UserDefaults(suiteName: BucketCache.appGroupID) ?? .standard
    private static let choiceKey = "messages.seedChoice"

    /// The name the receiver sees for the demo sender. The seed's own name is
    /// "You", which reads oddly from Maya's side.
    static let demoSenderName = "Sam"

    static var choice: SeedChoice {
        get { SeedChoice(rawValue: defaults.string(forKey: choiceKey) ?? "") ?? .auto }
        set { defaults.set(newValue.rawValue, forKey: choiceKey) }
    }

    /// Opt-in three-turn ECDH-PSI (`-psi` on the JunoMessages scheme, or the
    /// hidden toggle). The hash mode stays the hero path.
    static var usePSI: Bool {
        get { PSI.isEnabled || defaults.bool(forKey: "messages.psiMode") }
        set { defaults.set(newValue, forKey: "messages.psiMode") }
    }

    static var isSimulator: Bool {
        #if targetEnvironment(simulator)
        true
        #else
        false
        #endif
    }

    /// The seed in force for a role, or nil when the real photo cache is used.
    static func seed(for role: ViewerRole) -> DemoSeed? {
        switch choice {
        case .sender: return .sender
        case .receiver: return .receiver
        case .photos: return nil
        case .auto:
            if let launched = DemoSeed.active { return launched }
            if !isSimulator, let real = BucketCache.shared.load(), real.source == "photos", !real.buckets.isEmpty {
                return nil
            }
            return role == .composer ? .sender : .receiver
        }
    }

    static func snapshot(for role: ViewerRole) -> BucketSnapshot {
        if let seed = seed(for: role) { return seed.snapshot }
        return BucketCache.shared.load() ?? BucketCache.shared.loadOrDemo()
    }

    static var isDemo: Bool { seed(for: .composer) != nil }

    /// A display name for a snapshot's owner, as the other person sees it.
    static func displayName(for snapshot: BucketSnapshot, role: ViewerRole) -> String {
        let name = snapshot.ownerName?.trimmingCharacters(in: .whitespaces) ?? ""
        if name.isEmpty || name.lowercased() == "you" {
            return role == .composer ? demoSenderName : "Your friend"
        }
        return name
    }

    /// Who the sender is waiting for, when it can be known (demo only:
    /// Messages never tells an extension a contact's name).
    static var expectedFriendName: String? {
        seed(for: .composer).map { $0.other.personName }
    }
}

/// Local-only state about invites on this device, in the App Group so the
/// transcript bubble and the expanded view (separate controllers) agree.
/// Keyed by invite and by the viewing participant, so both sides of the
/// simulator conversation keep their own scratch state.
enum RevealStore {
    private static var d: UserDefaults { DemoSettings.defaults }

    static func save(_ result: RevealResult) {
        if let data = try? JSONEncoder().encode(result) { d.set(data, forKey: "messages.result.\(result.inviteID)") }
    }

    static func result(inviteID: String) -> RevealResult? {
        guard let data = d.data(forKey: "messages.result.\(inviteID)") else { return nil }
        return try? JSONDecoder().decode(RevealResult.self, from: data)
    }

    static func markScratched(inviteID: String, viewer: String) {
        d.set(true, forKey: "messages.scratched.\(inviteID).\(viewer)")
    }

    static func isScratched(inviteID: String, viewer: String) -> Bool {
        d.bool(forKey: "messages.scratched.\(inviteID).\(viewer)")
    }

    static func markReplied(inviteID: String) { d.set(true, forKey: "messages.replied.\(inviteID)") }
    static func hasReplied(inviteID: String) -> Bool { d.bool(forKey: "messages.replied.\(inviteID)") }

    /// Forget every invite (hidden toggle: "Reset bubbles").
    static func reset() {
        for key in d.dictionaryRepresentation().keys where key.hasPrefix("messages.") && key != "messages.seedChoice" && key != "messages.psiMode" {
            d.removeObject(forKey: key)
        }
    }
}
