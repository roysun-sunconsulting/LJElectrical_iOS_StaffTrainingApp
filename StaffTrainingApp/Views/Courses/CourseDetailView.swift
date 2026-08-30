import SwiftUI

struct CourseDetailView: View {
    let course: Course
    @EnvironmentObject private var progressStore: ProgressStore

    private var percent: Double {
        progressStore.progress(for: course.id)?.percentComplete(totalModules: course.moduleCount) ?? 0
    }
    private var status: ProgressStatus { progressStore.status(for: course) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header

                if status != .notStarted {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("Your Progress").font(.subheadline.weight(.medium))
                            Spacer()
                            Text("\(Int(percent * 100))%").font(.subheadline.weight(.semibold)).foregroundStyle(status.color)
                        }
                        ProgressBarView(value: percent, color: status.color)
                    }
                    .padding(14)
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }

                if status == .completed, let cert = progressStore.certificate(for: course.id) {
                    NavigationLink(value: cert) {
                        HStack {
                            Image(systemName: "rosette").font(.title2)
                            VStack(alignment: .leading) {
                                Text("Certificate earned").font(.subheadline.weight(.semibold))
                                Text("Tap to view").font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").foregroundStyle(.tertiary)
                        }
                        .padding(14)
                        .background(Theme.brandBlue.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }

                VStack(alignment: .leading, spacing: 10) {
                    SectionHeaderView(title: "Modules")
                    ForEach(course.modules.sorted(by: { $0.order < $1.order })) { module in
                        NavigationLink(value: module) {
                            ModuleRow(module: module, isComplete: progressStore.isModuleComplete(module.id, in: course.id))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(16)
        }
        .background(Theme.brandBackground)
        .navigationTitle(course.title)
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(for: CourseModule.self) { module in
            ContentPlayerView(course: course, module: module)
        }
        .navigationDestination(for: Certificate.self) { CertificateView(certificate: $0) }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            PillBadge(text: course.category.rawValue, color: course.category.color)
            Text(course.summary).font(.subheadline).foregroundStyle(.secondary)
            HStack(spacing: 14) {
                Label("\(course.moduleCount) modules", systemImage: "square.stack.3d.up")
                Label("\(course.estimatedMinutes) min", systemImage: "clock")
            }
            .font(.caption).foregroundStyle(.secondary)
        }
    }
}

private struct ModuleRow: View {
    let module: CourseModule
    let isComplete: Bool

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(isComplete ? Color.green.opacity(0.15) : Color(.tertiarySystemFill))
                    .frame(width: 40, height: 40)
                Image(systemName: isComplete ? "checkmark" : module.type.iconName)
                    .foregroundStyle(isComplete ? .green : .secondary)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(module.title).font(.subheadline.weight(.medium)).foregroundStyle(.primary)
                HStack(spacing: 6) {
                    Text(module.quiz != nil ? "Knowledge Check" : module.type.label)
                    if let duration = module.content.durationSeconds {
                        Text("· \(duration / 60) min")
                    }
                }
                .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.footnote).foregroundStyle(.tertiary)
        }
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
