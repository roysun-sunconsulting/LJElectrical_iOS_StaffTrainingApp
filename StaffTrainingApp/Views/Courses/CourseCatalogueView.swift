import SwiftUI

struct CourseCatalogueView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var progressStore: ProgressStore
    @State private var selectedCategory: CourseCategory?
    @State private var searchText = ""

    private var filteredCourses: [Course] {
        appState.courses.filter { course in
            (selectedCategory == nil || course.category == selectedCategory) &&
            (searchText.isEmpty || course.title.localizedCaseInsensitiveContains(searchText))
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                categoryFilter
                LazyVStack(spacing: 12) {
                    ForEach(filteredCourses) { course in
                        NavigationLink(value: course) {
                            CourseCardView(course: course, status: progressStore.status(for: course),
                                           percent: progressStore.progress(for: course.id)?.percentComplete(totalModules: course.moduleCount) ?? 0)
                        }
                        .buttonStyle(.plain)
                    }
                }
                if filteredCourses.isEmpty {
                    EmptyStateView(systemImage: "magnifyingglass", title: "No courses found",
                                   message: "Try a different search or category.")
                }
            }
            .padding(16)
        }
        .background(Theme.brandBackground)
        .navigationTitle("Course Catalogue")
        .navigationDestination(for: Course.self) { CourseDetailView(course: $0) }
        .searchable(text: $searchText, prompt: "Search courses")
        .task { if appState.courses.isEmpty { await appState.loadCourses() } }
    }

    private var categoryFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(title: "All", isSelected: selectedCategory == nil) { selectedCategory = nil }
                ForEach(CourseCategory.allCases, id: \.self) { category in
                    FilterChip(title: category.rawValue, isSelected: selectedCategory == category, color: category.color) {
                        selectedCategory = selectedCategory == category ? nil : category
                    }
                }
            }
        }
    }
}

private struct FilterChip: View {
    let title: String
    let isSelected: Bool
    var color: Color = Theme.brandNavy
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.footnote.weight(.medium))
                .padding(.horizontal, 14).padding(.vertical, 7)
                .background(isSelected ? color : Color(.secondarySystemGroupedBackground))
                .foregroundStyle(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
