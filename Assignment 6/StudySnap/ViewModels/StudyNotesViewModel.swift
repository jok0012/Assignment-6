
import Foundation
import SwiftUI
import SwiftData
import Combine

@MainActor
final class StudyNotesViewModel: ObservableObject {

    @Published var selectedImage: UIImage?
    @Published var recognizedText = ""
    @Published var isRecognizing = false
    @Published var errorMessage: String?
    @Published var searchText = ""
    @Published var selectedSubject = "All"

    private let recognitionService = TextRecognitionService()

    let subjects = [
        "All",
        "Biology",
        "Chemistry",
        "Mathematics",
        "Computer Science",
        "History",
        "English",
        "General"
    ]

    // MARK: - Text Recognition

    func recognizeText(from image: UIImage) async {
        selectedImage = image
        recognizedText = ""
        errorMessage = nil
        isRecognizing = true

        defer {
            isRecognizing = false
        }

        do {
            recognizedText = try await recognitionService.recognizeText(in: image)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Save Note

    func saveNote(
        context: ModelContext,
        title: String,
        subject: String,
        personalNotes: String
    ) -> Bool {

        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedText = recognizedText.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedTitle.isEmpty else {
            errorMessage = "Please enter a title for your study note."
            return false
        }

        guard !trimmedText.isEmpty else {
            errorMessage = "There is no recognized text to save. Please scan an image first."
            return false
        }

        let note = StudyNote(
            title: trimmedTitle,
            recognizedText: trimmedText,
            personalNotes: personalNotes,
            subject: subject
        )

        context.insert(note)

        do {
            try context.save()
            resetScanner()
            return true
        } catch {
            errorMessage = "Your note could not be saved. Please try again."
            return false
        }
    }

    // MARK: - Edit Note

    func updateNote(
        _ note: StudyNote,
        title: String,
        subject: String,
        recognizedText: String,
        personalNotes: String,
        context: ModelContext
    ) -> Bool {

        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedText = recognizedText.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedTitle.isEmpty else {
            errorMessage = "Please enter a title for your study note."
            return false
        }

        guard !trimmedText.isEmpty else {
            errorMessage = "Study note text cannot be empty."
            return false
        }

        note.title = trimmedTitle
        note.subject = subject
        note.recognizedText = trimmedText
        note.personalNotes = personalNotes

        do {
            try context.save()
            errorMessage = nil
            return true
        } catch {
            errorMessage = "Your changes could not be saved."
            return false
        }
    }

    // MARK: - Delete Note

    func deleteNote(
        _ note: StudyNote,
        context: ModelContext
    ) {
        context.delete(note)

        do {
            try context.save()
        } catch {
            errorMessage = "The note could not be deleted."
        }
    }

    // MARK: - Search and Filtering

    func filteredNotes(_ notes: [StudyNote]) -> [StudyNote] {

        notes.filter { note in

            let matchesSubject =
                selectedSubject == "All" ||
                note.subject == selectedSubject

            let matchesSearch =
                searchText.isEmpty ||
                note.title.localizedCaseInsensitiveContains(searchText) ||
                note.recognizedText.localizedCaseInsensitiveContains(searchText) ||
                note.personalNotes.localizedCaseInsensitiveContains(searchText)

            return matchesSubject && matchesSearch
        }
        .sorted { $0.createdAt > $1.createdAt }
    }

    // MARK: - Reset Scanner

    func resetScanner() {
        selectedImage = nil
        recognizedText = ""
        errorMessage = nil
    }
}
