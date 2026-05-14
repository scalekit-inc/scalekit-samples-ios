import ScalekitAuth
import SwiftUI

struct ContentView: View {
    @EnvironmentObject var client: ScalekitClient

    var body: some View {
        Group {
            if client.isAuthenticated {
                HomeView()
            } else {
                LoginView()
            }
        }
        .task {
            await refreshOrLogout()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)) { _ in
            Task { await refreshOrLogout() }
        }
    }

    private func refreshOrLogout() async {
        guard client.isAuthenticated else { return }
        do {
            try await client.renew()
        } catch ScalekitError.sessionRevoked {
            await client.logout()
        } catch {
            // network error etc — don't log out, try again next foreground
        }
    }
}
