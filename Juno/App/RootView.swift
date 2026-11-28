import SwiftUI

/// Every beat lives in one ZStack so the demo can cut between them with
/// fixed timings. The globe stage sits at the bottom from launch (hidden) so
/// its clay texture is rendered before the clip reaches it.
struct RootView: View {
    @Bindable var model: AppModel

    var body: some View {
        ZStack {
            JN.Palette.nightDeep.ignoresSafeArea()

            GlobeScreen(model: model)
                .opacity(model.phase >= .globe ? 1 : 0.001)
                .allowsHitTesting(model.phase == .globe)

            if model.phase == .onboarding || model.phase == .picker {
                LuminousBackground()
                    .transition(.opacity)
            }

            if model.phase == .onboarding {
                OnboardingView(model: model)
                    .transition(.asymmetric(insertion: .opacity,
                                            removal: .opacity.combined(with: .offset(y: -40))))
            }
            if model.phase == .picker {
                FriendPickerView(model: model)
                    .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 50)),
                                            removal: .opacity))
            }
            if model.phase == .scanning {
                ScanningView(model: model)
                    .transition(.opacity)
            }
            if model.phase == .passport {
                PassportView(model: model)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(2)
            }

            if model.isDemo, let point = model.tapPoint {
                TapRipple(point: point, serial: model.tapSerial)
                    .ignoresSafeArea()
                    .zIndex(10)
            }
        }
        .sheet(isPresented: $model.showShare) {
            ShareSheetView(model: model)
                .presentationDetents([.large])
                .presentationCornerRadius(JN.Radius.xl)
        }
        .preferredColorScheme(.dark)
        .statusBarHidden(false)
    }
}
