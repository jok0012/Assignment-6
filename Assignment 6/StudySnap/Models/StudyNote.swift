
import Foundation
import SwiftData

@Model
final class StudyNote {
    var id: UUID
    var title: String
    var recognizedText: String
    var personalNotes: String
    var subject: String
    var createdAt: Date

    init(
        title: String,
        recognizedText: String,
        personalNotes: String = "",
        subject: String = "General"
    ) {
        self.id = UUID()
        self.title = title
        self.recognizedText = recognizedText
        self.personalNotes = personalNotes
        self.subject = subject
        self.createdAt = Date()
    }
}
