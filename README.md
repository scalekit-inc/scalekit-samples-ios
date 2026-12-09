# Scalekit iOS Sample App

A working iOS demo app showing Scalekit authentication — login, user info display, access token claims, and logout — built with [ScalekitAuth](https://github.com/scalekit-inc/scalekit-sdk-ios) and SwiftUI.

## What it demonstrates

- Login via Scalekit OIDC (with optional SSO routing by organization ID)
- Displaying user info decoded from the ID token
- Extracting and displaying custom claims from the access token
- Silent token refresh on foreground
- Logout with server-side session termination

## Prerequisites

- Xcode 15+
- iOS 15+ simulator or device
- A Scalekit account — [sign up free](https://app.scalekit.com)

## Clone

```sh
git clone https://github.com/scalekit-inc/scalekit-samples-ios.git
cd scalekit-samples-ios
```

## Step 1 — Create a Native App in Scalekit

1. Log in to the [Scalekit dashboard](https://app.scalekit.com)
2. In the left sidebar under **DEVELOPERS**, click **Applications**
3. Click **Create Application**, give it a name (e.g. "iOS App"), and select **Native Application** as the type
4. Your **Client ID** (starts with `ntvc_`) is shown in the Applications list next to your app — click the copy icon to copy it
5. Your **Environment URL** is found under **Settings → API Credentials**

Full reference: [Native App setup guide](https://docs.scalekit.com/authenticate/fsa/multiapp/native-app/)

## Step 2 — Configure the Redirect URI

Scalekit needs to know where to redirect after login. The redirect URI for iOS uses your app's bundle identifier as a custom URL scheme:

```
YOUR_BUNDLE_ID:/scalekit/callback
```

For example, if your bundle ID is `com.example.myapp`, the redirect URI is `com.example.myapp:/scalekit/callback`.

To register it:

1. In the Scalekit dashboard, open your Native App under **Applications**
2. Under **Redirect URIs**, add `YOUR_BUNDLE_ID:/scalekit/callback`
3. Save

Also register the post-logout redirect URI:

```
YOUR_BUNDLE_ID:/logout
```

## Step 3 — Configure the URL Scheme in Xcode

Xcode must be told to handle the custom scheme so iOS routes the callback back to your app after login.

1. Open `demo.xcodeproj` in Xcode
2. Select the **demo** target → **Info** tab → **URL Types**
3. Click **+** and set **URL Schemes** to your bundle identifier (e.g. `com.example.myapp`)

Or edit `Info.plist` directly:

```xml
<key>CFBundleURLTypes</key>
<array>
  <dict>
    <key>CFBundleURLSchemes</key>
    <array>
      <string>YOUR_BUNDLE_ID</string>
    </array>
  </dict>
</array>
```

## Step 4 — Add Your Credentials

Open `demo/App/ScalekitDemoApp.swift` and replace the three placeholder values:

```swift
@StateObject private var client = ScalekitClient(
    environmentURL: "YOUR_ENV_URL",   // e.g. "acme.scalekit.cloud" — from Settings → API Credentials
    clientId: "YOUR_CLIENT_ID",       // from Applications page — starts with ntvc_
    redirectScheme: "YOUR_BUNDLE_ID"  // e.g. "com.example.myapp"
)
```

## Step 5 — Run

Select a simulator or connected device in Xcode and press **Cmd+R**.

- Leave the Organization ID field blank for default login
- Enter an organization ID to test SSO routing

## SDK

This app uses [ScalekitAuth](https://github.com/scalekit-inc/scalekit-sdk-ios), the official Scalekit iOS SDK, added via Swift Package Manager. No manual AppAuth setup is needed — the SDK handles OIDC discovery, PKCE, token storage, refresh, and JWT verification.

## License

MIT
