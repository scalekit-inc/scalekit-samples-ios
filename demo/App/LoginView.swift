import ScalekitAuth
import SwiftUI

struct LoginView: View {
    @EnvironmentObject var client: ScalekitClient
    @State private var orgId = ""
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            VStack(spacing: 8) {
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(.blue)
                Text("Scalekit Demo")
                    .font(.largeTitle.bold())
                Text(client.environmentURL)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 12) {
                TextField("Organization ID (optional)", text: $orgId)
                    .textFieldStyle(.roundedBorder)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                Button {
                    Task { await signIn() }
                } label: {
                    Group {
                        if isLoading {
                            ProgressView().tint(.white)
                        } else {
                            Text("Sign In")
                                .fontWeight(.semibold)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.blue)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .disabled(isLoading)

                if let errorMessage {
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(.horizontal, 32)

            Spacer()
        }
    }

    private func signIn() async {
        isLoading = true
        errorMessage = nil
        do {
            try await client.login(options: .init(organizationId: orgId.isEmpty ? nil : orgId))
        } catch ScalekitError.cancelled {
            // user dismissed — no error banner
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
