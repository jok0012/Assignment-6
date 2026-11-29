
import SwiftUI
import SwiftData

struct NoteDetailView: View {

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var viewModel: StudyNotesViewModel

    @Bindable var note: StudyNote

    @State private var isEditing = false
    @State private var showingDeleteConfirmation = false
    @State private var showingSaveConfirmation = false

    @State private var editedTitle = ""
    @State private var editedSubject = "General"
    @State private var editedText = ""
    @State private var editedPersonalNotes = ""

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 22) {

                // MARK: - Header

                VStack(alignment: .leading, spacing: 8) {

                    Text(note.title)
                        .font(.largeTitle.bold())

                    HStack {

                        Label(note.subject, systemImage: "folder.fill")

                        Spacer()

                        Text(note.createdAt, style: .date)
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }

                Divider()

                if isEditing {

                    editForm

                } else {

                    noteContent
                }
            }
            .padding()
        }
        .navigationTitle("Study Note")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {

            ToolbarItem(placement: .topBarTrailing) {

                Button(isEditing ? "Cancel" : "Edit") {

                    if isEditing {
                        cancelEditing()
                    } else {
                        startEditing()
                    }
                }
            }

            ToolbarItem(placement: .topBarTrailing) {

                if isEditing {

                    Button("Save") {
                        saveChanges()
                    }
                    .fontWeight(.bold)

                } else {

                    Button(role: .destructive) {
                        showingDeleteConfirmation = true
                    } label: {
                        Image(systemName: "trash")
                    }
                }
            }
        }
        .confirmationDialog(
            "Delete this study note?",
            isPresented: $showingDeleteConfirmation,
            titleVisibility: .visible
        ) {

            Button("Delete Note", role: .destructive) {
                viewModel.deleteNote(note, context: modelContext)
                dismiss()
            }

            Button("Cancel", role: .cancel) {}
        } message: {

            Text("This action cannot be undone.")
        }
        .alert("Changes Saved", isPresented: $showingSaveConfirmation) {

            Button("Done", role: .cancel) {}

        } message: {

            Text("Your study note has been updated.")
        }
    }

    // MARK: - Note Content

    private var noteContent: some View {

        VStack(alignment: .leading, spacing: 20) {

            VStack(alignment: .leading, spacing: 10) {

                Label("Recognized Text", systemImage: "text.alignleft")
                    .font(.headline)

                Text(note.recognizedText)
                    .font(.body)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }

            if !note.personalNotes.isEmpty {

                VStack(alignment: .leading, spacing: 10) {

                    Label("Personal Notes", systemImage: "pencil")
                        .font(.headline)

                    Text(note.personalNotes)
                        .font(.body)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(Color.purple.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }
        }
    }

    // MARK: - Edit Form

    private var editForm: some View {

        VStack(alignment: .leading, spacing: 18) {

            VStack(alignment: .leading, spacing: 8) {

                Text("Title")
                    .font(.headline)

                TextField("Note title", text: $editedTitle)
                    .textFieldStyle(.roundedBorder)
            }

            VStack(alignment: .leading, spacing: 8) {

                Text("Subject")
                    .font(.headline)

                Picker("Subject", selection: $editedSubject) {

                    ForEach(viewModel.subjects.filter { $0 != "All" }, id: \.self) { subject in
                        Text(subject).tag(subject)
                    }
                }
                .pickerStyle(.menu)
            }

            VStack(alignment: .leading, spacing: 8) {

                Text("Recognized Text")
                    .font(.headline)

                TextEditor(text: $editedText)
                    .frame(minHeight: 220)
                    .padding(4)
                    .overlay {
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.gray.opacity(0.3))
                    }
            }

            VStack(alignment: .leading, spacing: 8) {

                Text("Personal Notes")
                    .font(.headline)

                TextEditor(text: $editedPersonalNotes)
                    .frame(minHeight: 120)
                    .padding(4)
                    .overlay {
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.gray.opacity(0.3))
                    }
            }

            if let error = viewModel.errorMessage {

                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
    }

    // MARK: - Start Editing

    private func startEditing() {

        editedTitle = note.title
        editedSubject = note.subject
        editedText = note.recognizedText
        editedPersonalNotes = note.personalNotes

        viewModel.errorMessage = nil
        isEditing = true
    }

    // MARK: - Cancel Editing

    private func cancelEditing() {

        isEditing = false
        viewModel.errorMessage = nil
    }

    // MARK: - Save Changes

    private func saveChanges() {

        let saved = viewModel.updateNote(
            note,
            title: editedTitle,
            subject: editedSubject,
            recognizedText: editedText,
            personalNotes: editedPersonalNotes,
            context: modelContext
        )

        if saved {
            isEditing = false
            showingSaveConfirmation = true
        }
    }
}
