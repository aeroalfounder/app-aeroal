import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var session: UserSession

    @State private var email = ""
    @State private var code = ""
    @State private var requestedCode = false
    @State private var isSubmitting = false
    @State private var message = ""
    @State private var debugCode: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    VStack(spacing: 12) {
                        Image("A-ob3707")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 96, height: 96)

                        Text("Sign in to AEROAL")
                            .font(.largeTitle.bold())
                            .multilineTextAlignment(.center)

                        Text("Enter your email to receive a secure sign-in code.")
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 40)

                    VStack(alignment: .leading, spacing: 14) {
                        TextField("Email", text: $email)
                            .keyboardType(.emailAddress)
                            .textContentType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .textFieldStyle(.roundedBorder)

                        if requestedCode {
                            SecureField("6-digit code", text: $code)
                                .keyboardType(.numberPad)
                                .textFieldStyle(.roundedBorder)
                        }

                        Button {
                            Task {
                                await handlePrimaryAction()
                            }
                        } label: {
                            HStack {
                                if isSubmitting {
                                    ProgressView()
                                        .tint(.white)
                                }
                                Text(primaryButtonTitle)
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(isSubmitting)

                        if requestedCode {
                            Button("Send code again") {
                                Task {
                                    await requestCode()
                                }
                            }
                            .disabled(isSubmitting)
                        }

                        if let debugCode, !debugCode.isEmpty {
                            Text("Your code: \(debugCode)")
                                .font(.footnote.monospaced())
                                .foregroundStyle(.secondary)
                        }

                        if !message.isEmpty {
                            Text(message)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(18)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 24))

                    VStack(alignment: .leading, spacing: 10) {
                        Label("Fast sign-in with a one-time code.", systemImage: "checkmark.circle")
                        Label("Your account is ready in just a few taps.", systemImage: "person.crop.circle.badge.plus")
                        Label("Your bookings appear automatically after sign-in.", systemImage: "arrow.trianglehead.2.clockwise")
                    }
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                    Spacer(minLength: 40)
                }
                .padding()
            }
            .navigationBarHidden(true)
        }
    }

    private var primaryButtonTitle: String {
        requestedCode ? "Verify Code" : "Send Code"
    }

    private func handlePrimaryAction() async {
        if requestedCode {
            await verifyCode()
        } else {
            await requestCode()
        }
    }

    private func requestCode() async {
        let cleanedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !cleanedEmail.isEmpty else {
            message = "Enter your email."
            return
        }

        isSubmitting = true
        defer { isSubmitting = false }

        do {
            debugCode = try await session.requestCode(email: cleanedEmail)
            requestedCode = true
            message = "A sign-in code has been sent to \(cleanedEmail)."
        } catch {
            message = localizedAuthError(error)
        }
    }

    private func verifyCode() async {
        let cleanedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let cleanedCode = code.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !cleanedEmail.isEmpty, cleanedCode.count == 6 else {
            message = "Enter the same email and a 6-digit code."
            return
        }

        isSubmitting = true
        defer { isSubmitting = false }

        do {
            try await session.verifyCode(email: cleanedEmail, code: cleanedCode)
            message = ""
        } catch {
            message = localizedAuthError(error)
        }
    }

    private func localizedAuthError(_ error: Error) -> String {
        let text = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        if text == "Invalid email" {
            return "The server did not accept this email. Check for spaces and make sure you only used Latin characters."
        }
        if text == "Invalid code format" {
            return "The code must be 6 digits."
        }
        return text
    }
}
