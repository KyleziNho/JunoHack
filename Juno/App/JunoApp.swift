import SwiftUI
import UIKit

@main
struct JunoApp: App {
    @State private var model: AppModel
    @State private var director: DemoDirector?

    init() {
        let args = ProcessInfo.processInfo.arguments
        let demo = args.contains("-demo")
        let reduce = UIAccessibility.isReduceMotionEnabled || args.contains("-reduceMotion")
        let model = AppModel(isDemo: demo, reduceMotion: reduce)
        _model = State(initialValue: model)
        _director = State(initialValue: demo ? DemoDirector(model: model) : nil)
    }

    var body: some Scene {
        WindowGroup {
            RootView(model: model)
                .task {
                    HitchLogger.shared.begin()
                    HitchLogger.mark("root appeared")
                    // Optional `-demoDelay 2` gives a screen recorder time to start.
                    let args = ProcessInfo.processInfo.arguments
                    var delay = 0.6
                    if let i = args.firstIndex(of: "-demoDelay"), i + 1 < args.count, let d = Double(args[i + 1]) {
                        delay = d
                    }
                    await director?.run(startDelay: delay)
                }
        }
    }
}
