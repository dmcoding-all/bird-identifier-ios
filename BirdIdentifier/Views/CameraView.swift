import SwiftUI
import AVFoundation

struct CameraView: View {
    @State private var cameraManager = CameraManager()
    @State private var service = BirdIdentifierService()
    @State private var selectedImage: UIImage?
    @State private var identifiedBird: Bird?
    @State private var confidence: Double = 0.0
    @State private var isIdentifying = false
    @State private var showBirdDetail = false
    @State private var showError = false
    @State private var errorMessage = ""
    @Environment(\.modelContext) private var modelContext

    private var currentImage: UIImage? { selectedImage ?? cameraManager.capturedImage }

    var body: some View {
        NavigationStack {
            ZStack {
                if let image = currentImage {
                    capturedImageLayer(image: image)
                } else {
                    cameraLayer
                }
            }
            .ignoresSafeArea()
            .navigationTitle("Bird Identifier")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if currentImage != nil {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Retake") { resetState() }
                            .foregroundStyle(.white)
                    }
                }
            }
            .sheet(isPresented: $showBirdDetail) {
                if let bird = identifiedBird, let image = currentImage {
                    BirdDetailView(bird: bird, image: image, confidence: confidence) {
                        PersistenceManager.shared.saveResult(
                            bird, image: image, confidence: confidence, context: modelContext
                        )
                    }
                }
            }
            .alert("Identification Error", isPresented: $showError) {
                Button("OK") {}
            } message: {
                Text(errorMessage)
            }
            .alert("Camera Access Required", isPresented: Bindable(cameraManager).showPermissionAlert) {
                Button("Open Settings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Please allow camera access in Settings to take photos for identification.")
            }
            .onAppear { cameraManager.startSession() }
            .onDisappear { cameraManager.stopSession() }
        }
    }

    // MARK: - Layers

    private var cameraLayer: some View {
        ZStack(alignment: .bottom) {
            CameraPreviewView(session: cameraManager.session)
            bottomGradient
            cameraControls
        }
    }

    private func capturedImageLayer(image: UIImage) -> some View {
        ZStack(alignment: .bottom) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
            bottomGradient
            identifyPanel(image: image)
        }
    }

    private var bottomGradient: some View {
        LinearGradient(
            colors: [.clear, .black.opacity(0.65)],
            startPoint: .center,
            endPoint: .bottom
        )
    }

    // MARK: - Controls

    private var cameraControls: some View {
        HStack(spacing: 0) {
            ImagePickerView(selectedImage: $selectedImage)
                .padding(.leading, 30)
            Spacer()
            shutterButton
            Spacer()
            Color.clear.frame(width: 90)
        }
        .padding(.bottom, 48)
    }

    private var shutterButton: some View {
        Button {
            Task { await capturePhoto() }
        } label: {
            ZStack {
                Circle().fill(Color.white.opacity(0.25)).frame(width: 84, height: 84)
                Circle().stroke(Color.white, lineWidth: 3).frame(width: 76, height: 76)
                Circle().fill(Color.white).frame(width: 64, height: 64)
            }
        }
        .disabled(!cameraManager.isAuthorized)
    }

    private func identifyPanel(image: UIImage) -> some View {
        VStack(spacing: 14) {
            if isIdentifying {
                LoadingView(message: "Identifying bird…")
            } else if let bird = identifiedBird {
                BirdCardView(bird: bird, confidence: confidence, compact: true)
                    .onTapGesture { showBirdDetail = true }
            } else {
                Button {
                    Task { await identify(image: image) }
                } label: {
                    Label("Identify Bird", systemImage: "wand.and.stars")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor)
                        .cornerRadius(16)
                }
            }
        }
        .padding(.horizontal)
        .padding(.bottom, 48)
    }

    // MARK: - Actions

    private func resetState() {
        selectedImage = nil
        cameraManager.capturedImage = nil
        identifiedBird = nil
        isIdentifying = false
    }

    private func capturePhoto() async {
        guard cameraManager.isAuthorized else { return }
        do {
            _ = try await cameraManager.capturePhoto()
        } catch {
            await MainActor.run { showAlert(error.localizedDescription) }
        }
    }

    private func identify(image: UIImage) async {
        await MainActor.run { isIdentifying = true }
        do {
            let result = try await service.identifyBird(from: image)
            await MainActor.run {
                identifiedBird = result.bird
                confidence = result.confidence
                isIdentifying = false
            }
        } catch {
            await MainActor.run {
                isIdentifying = false
                showAlert(error.localizedDescription)
            }
        }
    }

    private func showAlert(_ message: String) {
        errorMessage = message
        showError = true
    }
}

// MARK: - Camera Preview

struct CameraPreviewView: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> PreviewUIView {
        let view = PreviewUIView()
        view.session = session
        return view
    }

    func updateUIView(_ uiView: PreviewUIView, context: Context) {}
}

final class PreviewUIView: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }

    var session: AVCaptureSession? {
        get { previewLayer.session }
        set { previewLayer.session = newValue }
    }

    private var previewLayer: AVCaptureVideoPreviewLayer {
        layer as! AVCaptureVideoPreviewLayer
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        previewLayer.videoGravity = .resizeAspectFill
        previewLayer.frame = bounds
    }
}
