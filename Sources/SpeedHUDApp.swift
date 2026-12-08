import SwiftUI
import UIKit

@main
struct SpeedHUDApp: App {
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
                .statusBar(hidden: true)
                .onAppear {
                    UIApplication.shared.isIdleTimerDisabled = true
                }
                .onChange(of: scenePhase) { phase in
                    UIApplication.shared.isIdleTimerDisabled = (phase == .active)
                }
        }
    }
}
