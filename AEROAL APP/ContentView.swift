import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var session: UserSession

    var body: some View {
        Group {
            if session.isAuthenticated {
                HomeView()
            } else if session.isRestoringSession {
                ZStack {
                    LinearGradient(
                        colors: [Color.accentColor.opacity(0.25), Color.black.opacity(0.08)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .ignoresSafeArea()

                    ProgressView("Restoring session...")
                }
            } else {
                LoginView()
            }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .environmentObject(UserSession.shared)
    }
}
