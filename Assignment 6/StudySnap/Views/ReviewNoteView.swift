
import SwiftUI
import SwiftData

struct ReviewNoteView: View {

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var viewModel: StudyNotesViewModel

    @State private var title = ""
    @State private var subject = "General"
    @State private var personalNotes = ""

    @State private var showingSaveConfirmation = false

    var body: some View {

        Form {

            // MARK: - Note Information

            Section("Note Information") {

                TextField("Enter a title", text: $title)

                Picker("Subject", selection: $subject) {

                    ForEach(viewModel.subjects.filter { $0 != "All" }, id: \.self) { item in
                        Text(item).tag(item)
                    }
                }
            }

            // MARK: - Recognized Text

            Section {

                TextEditor(text: $viewModel.recognizedText)
                    .frame(minHeight: 220)

                Text("Review and correct any recognition mistakes before saving.")
                    .font(.caption)
                    .foregroundStyle(.secondary)

            } header: {
                Text("Recognized Text")
            }

            // MARK: - Personal Notes

            Section("Your Personal Notes") {

                TextEditor(text: $personalNotes)
                    .frame(minHeight: 120)

                Text("Add explanations, reminders, or additional information.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            // MARK: - Save Button

            Section {

                Button {
                    saveNote()
                } label: {

                    HStack {

                        Spacer()

                        Label("Save Study Note", systemImage: "square.and.arrow.down.fill")
                            .font(.headline)

                        Spacer()
                    }
                }
                .disabled(
                    title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                    viewModel.recognizedText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                )
            }

            if let error = viewModel.errorMessage {

                Section {
                    Text(error)
                        .foregroundStyle(.red)
                        .font(.subheadline)
                }
            }
        }
        .navigationTitle("Review Note")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if title.isEmpty {
                title = "Study Note \(Date.now.formatted(date: .abbreviated, time: .omitted))"
            }
        }
        .alert("Note Saved!", isPresented: $showingSaveConfirmation) {

            Button("Done") {
                dismiss()
            }

        } message: {
            Text("Your study note has been saved successfully.")
        }
    }

    // MARK: - Save Note

    private func saveNote() {

        let saved = viewModel.saveNote(
            context: modelContext,
            title: title,
            subject: subject,
            personalNotes: personalNotes
        )

        if saved {
            showingSaveConfirmation = true
        }
    }
}
