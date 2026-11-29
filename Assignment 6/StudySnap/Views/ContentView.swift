
import SwiftUI
import SwiftData

struct ContentView: View {

    @Environment(\.modelContext) private var modelContext

    @Query(sort: \StudyNote.createdAt, order: .reverse)
    private var notes: [StudyNote]

    @StateObject private var viewModel = StudyNotesViewModel()
    @State private var showingScanner = false

    private var filteredNotes: [StudyNote] {
        viewModel.filteredNotes(notes)
    }

    private var subjectCount: Int {
        Set(notes.map { $0.subject }).count
    }

    var body: some View {

        NavigationStack {

            ScrollView {

                VStack(alignment: .leading, spacing: 22) {

                    // Header
                    VStack(alignment: .leading, spacing: 6) {
                        Text("StudySnap")
                            .font(.largeTitle.bold())

                        Text("Your study materials, organized.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    // Statistics
                    HStack(spacing: 12) {

                        statisticCard(
                            title: "Saved Notes",
                            value: "\(notes.count)",
                            icon: "book.closed.fill",
                            color: .purple
                        )

                        statisticCard(
                            title: "Subjects",
                            value: "\(subjectCount)",
                            icon: "folder.fill",
                            color: .green
                        )
                    }

                    // Scan Button
                    Button {
                        viewModel.resetScanner()
                        showingScanner = true
                    } label: {

                        HStack(spacing: 14) {

                            Image(systemName: "camera.viewfinder")
                                .font(.system(size: 30))

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Scan Study Material")
                                    .font(.headline)

                                Text("Extract text from a photo")
                                    .font(.caption)
                                    .opacity(0.85)
                            }

                            Spacer()

                            Image(systemName: "arrow.right")
                        }
                        .foregroundStyle(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(
                            LinearGradient(
                                colors: [.purple, .indigo],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                    }
                    .buttonStyle(.plain)

                    // Search
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(.secondary)

                        TextField("Search your study notes...", text: $viewModel.searchText)
                    }
                    .padding(12)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                    // Subject Filters
                    VStack(alignment: .leading, spacing: 10) {

                        Text("Subjects")
                            .font(.headline)

                        ScrollView(.horizontal, showsIndicators: false) {

                            HStack(spacing: 8) {

                                ForEach(viewModel.subjects, id: \.self) { subject in

                                    Button {
                                        viewModel.selectedSubject = subject
                                    } label: {

                                        Text(subject)
                                            .font(.subheadline.weight(.medium))
                                            .padding(.horizontal, 14)
                                            .padding(.vertical, 9)
                                            .background(
                                                viewModel.selectedSubject == subject
                                                ? Color.purple
                                                : Color(.secondarySystemBackground)
                                            )
                                            .foregroundStyle(
                                                viewModel.selectedSubject == subject
                                                ? .white
                                                : .primary
                                            )
                                            .clipShape(Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }

                    // Recent Notes
                    HStack {
                        Text("Your Study Notes")
                            .font(.title3.bold())

                        Spacer()

                        Text("\(filteredNotes.count) notes")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    if filteredNotes.isEmpty {

                        VStack(spacing: 12) {

                            Image(systemName: notes.isEmpty ? "book.closed" : "magnifyingglass")
                                .font(.system(size: 38))
                                .foregroundStyle(.secondary)

                            Text(notes.isEmpty ? "No Study Notes Yet" : "No Matching Notes")
                                .font(.headline)

                            Text(
                                notes.isEmpty
                                ? "Scan your first textbook page or lecture slide to get started."
                                : "Try another search term or select a different subject."
                            )
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 35)

                    } else {

                        LazyVStack(spacing: 12) {

                            ForEach(filteredNotes) { note in

                                NavigationLink {
                                    NoteDetailView(note: note)
                                        .environmentObject(viewModel)
                                } label: {

                                    noteCard(note)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showingScanner) {
                ScannerView()
                    .environmentObject(viewModel)
            }
        }
    }

    // MARK: - Statistic Card

    private func statisticCard(
        title: String,
        value: String,
        icon: String,
        color: Color
    ) -> some View {

        VStack(alignment: .leading, spacing: 10) {

            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)

            Text(value)
                .font(.largeTitle.bold())

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Note Card

    private func noteCard(_ note: StudyNote) -> some View {

        HStack(spacing: 14) {

            Image(systemName: "doc.text.fill")
                .font(.title2)
                .foregroundStyle(.purple)
                .frame(width: 48, height: 48)
                .background(Color.purple.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 5) {

                Text(note.title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                Text(note.subject)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.purple)

                Text(note.createdAt, style: .date)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 15))
    }
}
