import SwiftUI

@main
struct AEROALApp: App {
    @StateObject private var session = UserSession.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(session)
        }
    }
}
