import SwiftUI

struct CertificateView: View {
    let certificate: Certificate
    @EnvironmentObject private var appState: AppState
    @State private var showingShareConfirmation = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                certificateCard
                Button {
                    showingShareConfirmation = true
                } label: {
                    Label("Share Certificate", systemImage: "square.and.arrow.up")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.brandBlue)
            }
            .padding(16)
        }
        .background(Theme.brandBackground)
        .navigationTitle("Certificate")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Demo Build", isPresented: $showingShareConfirmation) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Sharing/export would call the platform share sheet in a production build.")
        }
    }

    private var certificateCard: some View {
        VStack(spacing: 18) {
            Image(systemName: "rosette")
                .font(.system(size: 48))
                .foregroundStyle(.white)

            Text("Certificate of Completion")
                .font(.headline)
                .foregroundStyle(.white.opacity(0.85))
                .textCase(.uppercase)
                .tracking(1.5)

            Text(certificate.courseTitle)
                .font(.title2.bold())
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)

            Rectangle().fill(.white.opacity(0.3)).frame(width: 60, height: 2)

            VStack(spacing: 2) {
                Text("Awarded to").font(.caption).foregroundStyle(.white.opacity(0.7))
                Text(appState.currentUser?.name ?? "Staff Member").font(.headline).foregroundStyle(.white)
            }

            VStack(spacing: 2) {
                Text("Issued").font(.caption2).foregroundStyle(.white.opacity(0.7))
                Text(certificate.issuedAt.formatted(date: .long, time: .omitted))
                    .font(.footnote).foregroundStyle(.white.opacity(0.9))
            }

            Text("LJ Electrical Ltd · Staff Training")
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.6))
        }
        .padding(28)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(LinearGradient(colors: [Theme.brandNavy, Theme.brandBlue], startPoint: .topLeading, endPoint: .bottomTrailing))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(.white.opacity(0.25), lineWidth: 1)
        )
    }
}
