
import SwiftUI
import PhotosUI

struct ScannerView: View {

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var viewModel: StudyNotesViewModel

    @State private var selectedPhoto: PhotosPickerItem?
    @State private var showingCamera = false

    var body: some View {

        NavigationStack {

            VStack(spacing: 24) {

                Spacer()

                Image(systemName: "doc.viewfinder")
                    .font(.system(size: 75))
                    .foregroundStyle(.purple)

                Text("Scan Your Study Material")
                    .font(.title2.bold())

                Text("Take a picture of a textbook page, lecture slide, or printed notes. StudySnap will recognize the text directly on your device.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                Spacer()

                if viewModel.isRecognizing {

                    ProgressView("Recognizing text...")
                        .padding()

                } else {

                    VStack(spacing: 14) {

                        // Camera
                        Button {
                            showingCamera = true
                        } label: {

                            Label("Take a Photo", systemImage: "camera.fill")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .foregroundStyle(.white)
                                .background(.purple)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        }

                        // Photo Library
                        PhotosPicker(
                            selection: $selectedPhoto,
                            matching: .images
                        ) {

                            Label("Choose from Photos", systemImage: "photo.fill")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .foregroundStyle(.purple)
                                .background(Color.purple.opacity(0.12))
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }
                }

                if let error = viewModel.errorMessage {

                    Text(error)
                        .font(.subheadline)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                Spacer()
            }
            .padding()
            .navigationTitle("New Scan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {

                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .onChange(of: selectedPhoto) { _, newPhoto in

                guard let newPhoto else {
                    return
                }

                Task {
                    await loadSelectedPhoto(newPhoto)
                }
            }
            .sheet(isPresented: $showingCamera) {

                CameraPicker { image in

                    Task {
                        await viewModel.recognizeText(from: image)
                    }
                }
            }
            .navigationDestination(
                isPresented: Binding(
                    get: {
                        !viewModel.recognizedText.isEmpty
                    },
                    set: { _ in }
                )
            ) {

                ReviewNoteView()
                    .environmentObject(viewModel)
            }
        }
    }

    // MARK: - Load Photo

    private func loadSelectedPhoto(_ photo: PhotosPickerItem) async {

        do {

            guard let data = try await photo.loadTransferable(type: Data.self),
                  let image = UIImage(data: data) else {

                viewModel.errorMessage = "The selected image could not be loaded."
                return
            }

            await viewModel.recognizeText(from: image)

        } catch {

            viewModel.errorMessage = "Unable to load the selected photo."
        }
    }
}

// MARK: - Camera Picker

struct CameraPicker: UIViewControllerRepresentable {

    @Environment(\.dismiss) private var dismiss

    var onImagePicked: (UIImage) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {

        let picker = UIImagePickerController()

        picker.sourceType = .camera
        picker.delegate = context.coordinator

        return picker
    }

    func updateUIViewController(
        _ uiViewController: UIImagePickerController,
        context: Context
    ) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    final class Coordinator: NSObject,
                             UINavigationControllerDelegate,
                             UIImagePickerControllerDelegate {

        let parent: CameraPicker

        init(_ parent: CameraPicker) {
            self.parent = parent
        }

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
        ) {

            if let image = info[.originalImage] as? UIImage {
                parent.onImagePicked(image)
            }

            parent.dismiss()
        }

        func imagePickerControllerDidCancel(
            _ picker: UIImagePickerController
        ) {
            parent.dismiss()
        }
    }
}
