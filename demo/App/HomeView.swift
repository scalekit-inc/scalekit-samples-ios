import ScalekitAuth
import SwiftUI

struct HomeView: View {
    @EnvironmentObject var client: ScalekitClient
    @State private var isSigningOut = false
    @State private var isRefreshing = false
    @State private var refreshStatus: String?
    @State private var accessTokenClaims: [(key: String, value: String)] = []
    @State private var claimsError: String?
    @State private var isLoadingClaims = false

    private var user: UserInfo? { client.credentials?.userInfo }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 16) {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 52))
                            .foregroundStyle(.blue)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(user?.name ?? "User")
                                .font(.headline)
                            Text(user?.email ?? "")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 8)
                }

                Section("Profile") {
                    InfoRow(label: "Name", value: user?.name)
                    InfoRow(label: "Email", value: user?.email)
                    InfoRow(label: "Subject", value: user?.sub)
                }

                Section("Access Token Claims") {
                    if isLoadingClaims {
                        HStack {
                            ProgressView()
                            Text("Verifying & decoding…")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    } else if let claimsError {
                        Text(claimsError)
                            .font(.caption)
                            .foregroundStyle(.red)
                    } else if accessTokenClaims.isEmpty {
                        Text("No claims")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(accessTokenClaims, id: \.key) { entry in
                            InfoRow(label: entry.key, value: entry.value)
                        }
                    }
                }

                Section("Tokens") {
                    InfoRow(label: "Access Token", value: truncated(client.credentials?.accessToken))
                    InfoRow(label: "ID Token", value: truncated(client.credentials?.idToken))
                }

                Section("Session Debug") {
                    if let expiry = client.credentials?.accessTokenExpiryDate {
                        InfoRow(label: "Access Token Expires", value: expiry.formatted(.dateTime))
                        InfoRow(label: "Status", value: client.credentials?.accessTokenExpired == true ? "EXPIRED" : "Valid")
                    }
                    InfoRow(label: "Refresh Token", value: client.credentials?.refreshToken != nil ? "Present" : "Missing")

                    Button {
                        Task { await forceRefresh() }
                    } label: {
                        HStack {
                            if isRefreshing { ProgressView() }
                            Text(isRefreshing ? "Refreshing…" : "Force Refresh Now")
                        }
                    }
                    .disabled(isRefreshing)

                    if let refreshStatus {
                        Text(refreshStatus)
                            .font(.caption)
                            .foregroundStyle(refreshStatus.contains("✓") ? .green : .red)
                    }
                }

                Section {
                    Button(role: .destructive) {
                        Task { await signOut() }
                    } label: {
                        HStack {
                            if isSigningOut { ProgressView() }
                            Text(isSigningOut ? "Signing out…" : "Sign Out")
                        }
                    }
                    .disabled(isSigningOut)
                }
            }
            .navigationTitle("Profile")
            .task { await loadClaims() }
        }
    }

    private func loadClaims() async {
        guard let token = client.credentials?.accessToken else { return }
        isLoadingClaims = true
        claimsError = nil
        do {
            let raw = try await client.decodedClaims(from: token)
            accessTokenClaims = raw
                .sorted { $0.key < $1.key }
                .map { (key: $0.key, value: stringValue($0.value)) }
        } catch {
            claimsError = error.localizedDescription
        }
        isLoadingClaims = false
    }

    private func signOut() async {
        isSigningOut = true
        await client.logout()
        isSigningOut = false
    }

    private func forceRefresh() async {
        isRefreshing = true
        refreshStatus = nil
        let beforeToken = client.credentials?.accessToken
        do {
            try await client.renew()
            let afterToken = client.credentials?.accessToken
            refreshStatus = beforeToken != afterToken ? "✓ Tokens rotated" : "✓ Token still valid (no refresh needed)"
            await loadClaims()
        } catch {
            refreshStatus = "✗ \(error.localizedDescription)"
        }
        isRefreshing = false
    }

    private func truncated(_ value: String?) -> String {
        guard let v = value, v.count > 24 else { return value ?? "—" }
        return String(v.prefix(24)) + "…"
    }

    private func stringValue(_ value: Any) -> String {
        switch value {
        case let s as String:   return s
        case let n as NSNumber: return n.stringValue
        case let a as [Any]:    return a.map { "\($0)" }.joined(separator: ", ")
        default:                return "\(value)"
        }
    }
}

struct InfoRow: View {
    let label: String
    let value: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value ?? "—")
                .font(.body)
                .lineLimit(2)
        }
        .padding(.vertical, 2)
    }
}
