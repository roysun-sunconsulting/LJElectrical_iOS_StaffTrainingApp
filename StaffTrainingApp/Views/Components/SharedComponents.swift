import SwiftUI

struct AvatarView: View {
    let initials: String
    var color: Color = Theme.brandBlue
    var diameter: CGFloat = 44

    var body: some View {
        Circle()
            .fill(color.gradient)
            .frame(width: diameter, height: diameter)
            .overlay(
                Text(initials)
                    .font(.system(size: diameter * 0.38, weight: .semibold))
                    .foregroundStyle(.white)
            )
    }
}

struct PillBadge: View {
    let text: String
    var color: Color
    var filled: Bool = false

    var body: some View {
        Text(text)
            .font(.caption).fontWeight(.semibold)
            .padding(.horizontal, 10).padding(.vertical, 4)
            .background(filled ? color : color.opacity(0.15))
            .foregroundStyle(filled ? .white : color)
            .clipShape(Capsule())
    }
}

struct SectionHeaderView: View {
    let title: String
    var subtitle: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.title2.bold())
            if let subtitle {
                Text(subtitle).font(.subheadline).foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct ProgressBarView: View {
    let value: Double // 0...1
    var color: Color = Theme.brandBlue
    var height: CGFloat = 8

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(color.opacity(0.15))
                Capsule().fill(color.gradient)
                    .frame(width: max(0, geo.size.width * min(max(value, 0), 1)))
            }
        }
        .frame(height: height)
    }
}

struct CourseCardView: View {
    let course: Course
    let status: ProgressStatus
    let percent: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                PillBadge(text: course.category.rawValue, color: course.category.color)
                Spacer()
                if status != .notStarted {
                    PillBadge(text: status.label, color: status.color, filled: status == .completed)
                }
            }
            Text(course.title)
                .font(.headline)
                .foregroundStyle(.primary)
                .multilineTextAlignment(.leading)
            Text(course.summary)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .lineLimit(2)

            HStack(spacing: 14) {
                Label("\(course.moduleCount) modules", systemImage: "square.stack.3d.up")
                Label("\(course.estimatedMinutes) min", systemImage: "clock")
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            if status != .notStarted {
                ProgressBarView(value: percent, color: status.color)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

struct EmptyStateView: View {
    let systemImage: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.system(size: 38))
                .foregroundStyle(.secondary)
            Text(title).font(.headline)
            Text(message).font(.subheadline).foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(32)
        .frame(maxWidth: .infinity)
    }
}
