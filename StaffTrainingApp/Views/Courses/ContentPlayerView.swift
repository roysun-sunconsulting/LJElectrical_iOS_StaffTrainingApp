import SwiftUI

/// Renders a module's content (video / document / reading) and, once viewed, lets the learner
/// either mark the module complete or continue into its knowledge-check quiz. Mirrors the
/// `GET /modules/{id}/content` + `PUT /progress` flow from Sequence Diagram 2.
struct ContentPlayerView: View {
    let course: Course
    let module: CourseModule

    @EnvironmentObject private var progressStore: ProgressStore
    @Environment(\.dismiss) private var dismiss
    @State private var hasFinishedViewing = false

    private var isAlreadyComplete: Bool {
        progressStore.isModuleComplete(module.id, in: course.id)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                switch module.type {
                case .video:
                    MockVideoPlayerView(title: module.title, durationSeconds: module.content.durationSeconds ?? 180) {
                        hasFinishedViewing = true
                    }
                case .pdf:
                    DocumentReaderView(title: module.title, body: module.content.body) {
                        hasFinishedViewing = true
                    }
                case .text:
                    ReadingView(body: module.content.body) {
                        hasFinishedViewing = true
                    }
                }

                actionArea
            }
            .padding(16)
        }
        .background(Theme.brandBackground)
        .navigationTitle(module.title)
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(for: QuizRoute.self) { route in
            QuizView(course: route.course, module: route.module, quiz: route.quiz)
        }
        .onAppear { if isAlreadyComplete { hasFinishedViewing = true } }
    }

    @ViewBuilder
    private var actionArea: some View {
        if let quiz = module.quiz {
            NavigationLink(value: QuizRoute(course: course, module: module, quiz: quiz)) {
                Text("Continue to Knowledge Check")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.borderedProminent)
            .tint(Theme.brandBlue)
            .disabled(!hasFinishedViewing)
            if !hasFinishedViewing {
                Text(module.type == .video ? "Finish watching to unlock the knowledge check." : "Finish reading to unlock the knowledge check.")
                    .font(.caption).foregroundStyle(.secondary)
            }
        } else if isAlreadyComplete {
            Label("Module completed", systemImage: "checkmark.circle.fill")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.green)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
        } else {
            Button {
                progressStore.markModuleComplete(course: course, module: module)
                dismiss()
            } label: {
                Text("Mark as Complete")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.borderedProminent)
            .tint(Theme.brandBlue)
            .disabled(!hasFinishedViewing)
        }
    }
}

/// Hashable wrapper so a Quiz (which can be reused conceptually) still routes to a unique
/// navigation destination alongside its owning course/module.
struct QuizRoute: Hashable {
    let course: Course
    let module: CourseModule
    let quiz: Quiz
}

// MARK: - Video

private struct MockVideoPlayerView: View {
    let title: String
    let durationSeconds: Int
    let onFinished: () -> Void

    @State private var isPlaying = false
    @State private var elapsed: Double = 0
    @State private var timer: Timer?

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(LinearGradient(colors: [Theme.brandNavy, Theme.brandBlue], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .aspectRatio(16 / 9, contentMode: .fit)
                VStack(spacing: 10) {
                    Image(systemName: "play.rectangle.fill").font(.system(size: 44)).foregroundStyle(.white.opacity(0.85))
                    Text(title).font(.subheadline.weight(.medium)).foregroundStyle(.white).multilineTextAlignment(.center).padding(.horizontal, 20)
                }
                Button(action: toggle) {
                    Image(systemName: isPlaying ? "pause.circle.fill" : "play.circle.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(.white)
                        .shadow(radius: 6)
                }
                .buttonStyle(.plain)
                .offset(y: 60)
            }

            VStack(spacing: 6) {
                ProgressBarView(value: durationSeconds == 0 ? 0 : elapsed / Double(durationSeconds), color: .white.opacity(0.9))
                HStack {
                    Text(timeString(Int(elapsed)))
                    Spacer()
                    Text(timeString(durationSeconds))
                }
                .font(.caption2.monospacedDigit()).foregroundStyle(.secondary)
            }
        }
        .onDisappear { timer?.invalidate() }
    }

    private func toggle() {
        isPlaying.toggle()
        if isPlaying {
            timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
                Task { @MainActor in
                    elapsed = min(Double(durationSeconds), elapsed + Double(durationSeconds) / 40)
                    if elapsed >= Double(durationSeconds) {
                        timer?.invalidate()
                        isPlaying = false
                        onFinished()
                    }
                }
            }
        } else {
            timer?.invalidate()
        }
    }

    private func timeString(_ seconds: Int) -> String {
        String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}

// MARK: - Document (PDF stand-in)

private struct DocumentReaderView: View {
    let title: String
    let body_: String
    let onFinished: () -> Void

    init(title: String, body: String, onFinished: @escaping () -> Void) {
        self.title = title
        self.body_ = body
        self.onFinished = onFinished
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Image(systemName: "doc.richtext.fill").foregroundStyle(Theme.brandBlue)
                Text("Document").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                Spacer()
            }
            .padding(12)
            .background(Color(.tertiarySystemFill))

            Text(body_)
                .font(.system(.subheadline, design: .serif))
                .lineSpacing(5)
                .padding(16)
        }
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color(.separator), lineWidth: 0.5))
        .onAppear { onFinished() }
    }
}

// MARK: - Reading (plain text lesson)

private struct ReadingView: View {
    let body_: String
    let onFinished: () -> Void

    init(body: String, onFinished: @escaping () -> Void) {
        self.body_ = body
        self.onFinished = onFinished
    }

    var body: some View {
        Text(body_)
            .font(.subheadline)
            .lineSpacing(6)
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .onAppear { onFinished() }
    }
}
