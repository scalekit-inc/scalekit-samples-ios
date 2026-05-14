import ScalekitAuth
import SwiftUI

@main
struct ScalekitDemoApp: App {
    @StateObject private var client = ScalekitClient(
        // Your Scalekit environment URL — found in the dashboard under Settings → API Credentials
        // Example: "acme.scalekit.cloud"
        environmentURL: "YOUR_ENV_URL",

        // Your client ID — found in the dashboard under Applications (DEVELOPERS section)
        // Click your Native Application to copy the Client ID
        clientId: "YOUR_CLIENT_ID",

        // Your app's bundle identifier — must match CFBundleURLSchemes in Info.plist
        // Example: "com.example.myapp"
        redirectScheme: "YOUR_BUNDLE_ID"
    )

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(client)
        }
    }
}
