
import Foundation
import Vision
import UIKit

enum TextRecognitionError: LocalizedError {
    case noTextFound
    case recognitionFailed

    var errorDescription: String? {
        switch self {
        case .noTextFound:
            return "No readable text was found. Try another image with clearer text."
        case .recognitionFailed:
            return "Text recognition failed. Please try again."
        }
    }
}

final class TextRecognitionService {

    func recognizeText(in image: UIImage) async throws -> String {

        guard let cgImage = image.cgImage else {
            throw TextRecognitionError.recognitionFailed
        }

        return try await withCheckedThrowingContinuation { continuation in

            let request = VNRecognizeTextRequest { request, error in

                if error != nil {
                    continuation.resume(
                        throwing: TextRecognitionError.recognitionFailed
                    )
                    return
                }

                guard let observations = request.results as? [VNRecognizedTextObservation] else {
                    continuation.resume(
                        throwing: TextRecognitionError.noTextFound
                    )
                    return
                }

                let recognizedStrings = observations.compactMap {
                    $0.topCandidates(1).first?.string
                }

                let result = recognizedStrings.joined(separator: "\n")

                guard !result.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                    continuation.resume(
                        throwing: TextRecognitionError.noTextFound
                    )
                    return
                }

                continuation.resume(returning: result)
            }

            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true

            let handler = VNImageRequestHandler(
                cgImage: cgImage,
                options: [:]
            )

            do {
                try handler.perform([request])
            } catch {
                continuation.resume(
                    throwing: TextRecognitionError.recognitionFailed
                )
            }
        }
    }
}
