import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var appState: AppState
    @State private var email = ""
    @State private var password = ""
    @State private var isSubmitting = false
    @FocusState private var focusedField: Field?

    private enum Field { case email, password }

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                VStack(spacing: 10) {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(Theme.brandNavy.gradient)
                        .frame(width: 84, height: 84)
                        .overlay(Image(systemName: "bolt.fill").font(.system(size: 36)).foregroundStyle(.white))
                    Text("LJ Electrical").font(.title.bold())
                    Text("Staff Training").font(.subheadline).foregroundStyle(.secondary)
                }
                .padding(.top, 48)

                VStack(spacing: 14) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Email").font(.caption).foregroundStyle(.secondary)
                        TextField("you@ljelectrical.co.nz", text: $email)
                            .textInputAutocapitalization(.never)
                            .keyboardType(.emailAddress)
                            .autocorrectionDisabled()
                            .focused($focusedField, equals: .email)
                            .submitLabel(.next)
                            .onSubmit { focusedField = .password }
                            .padding(12)
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Password").font(.caption).foregroundStyle(.secondary)
                        SecureField("••••••••", text: $password)
                            .focused($focusedField, equals: .password)
                            .submitLabel(.go)
                            .onSubmit { Task { await submit() } }
                            .padding(12)
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }

                    if let error = appState.loginError {
                        Text(error).font(.footnote).foregroundStyle(.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    Button {
                        Task { await submit() }
                    } label: {
                        HStack {
                            if isSubmitting { ProgressView().tint(.white) }
                            Text(isSubmitting ? "Signing in…" : "Sign In")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.brandBlue)
                    .disabled(email.isEmpty || password.isEmpty || isSubmitting)
                }
                .padding(.horizontal, 24)

                DemoAccountsCard(email: $email, password: $password)
                    .padding(.horizontal, 24)

                Spacer(minLength: 24)
            }
        }
        .background(Theme.brandBackground)
        .scrollDismissesKeyboard(.interactively)
    }

    private func submit() async {
        focusedField = nil
        isSubmitting = true
        await appState.login(email: email, password: password)
        isSubmitting = false
    }
}

private struct DemoAccountsCard: View {
    @Binding var email: String
    @Binding var password: String

    private let accounts: [(label: String, email: String, icon: String)] = [
        ("Staff — Jamie Ngata", MockData.staffUser.email, "person.fill"),
        ("Manager — Priya Patel", MockData.managerUser.email, "person.badge.shield.checkmark.fill"),
        ("Admin — Sonny Nie", MockData.adminUser.email, "gearshape.fill"),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Demo Accounts").font(.caption).foregroundStyle(.secondary)
            VStack(spacing: 8) {
                ForEach(accounts, id: \.email) { account in
                    Button {
                        email = account.email
                        password = MockAuthService.demoPassword
                    } label: {
                        HStack {
                            Image(systemName: account.icon).foregroundStyle(Theme.brandBlue)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(account.label).font(.subheadline.weight(.medium)).foregroundStyle(.primary)
                                Text(account.email).font(.caption2).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right.circle.fill").foregroundStyle(.tertiary)
                        }
                        .padding(10)
                        .background(Color(.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .buttonStyle(.plain)
                }
            }
            Text("Tap an account to autofill, then Sign In. Password: \(MockAuthService.demoPassword)")
                .font(.caption2).foregroundStyle(.tertiary)
        }
    }
}
