import AVFoundation
import UIKit

@Observable
final class CameraManager: NSObject {
    var capturedImage: UIImage?
    var isAuthorized = false
    var showPermissionAlert = false

    let session = AVCaptureSession()
    private var photoOutput = AVCapturePhotoOutput()
    private var continuation: CheckedContinuation<UIImage, Error>?

    override init() {
        super.init()
        Task { await checkPermissions() }
    }

    func checkPermissions() async {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        switch status {
        case .authorized:
            await MainActor.run { isAuthorized = true }
            setupSession()
        case .notDetermined:
            let granted = await AVCaptureDevice.requestAccess(for: .video)
            await MainActor.run { isAuthorized = granted }
            if granted { setupSession() }
        default:
            await MainActor.run {
                isAuthorized = false
                showPermissionAlert = true
            }
        }
    }

    private func setupSession() {
        session.beginConfiguration()
        session.sessionPreset = .photo

        guard
            let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
            let input = try? AVCaptureDeviceInput(device: device)
        else {
            session.commitConfiguration()
            return
        }

        if session.canAddInput(input) { session.addInput(input) }
        if session.canAddOutput(photoOutput) { session.addOutput(photoOutput) }
        session.commitConfiguration()
    }

    func startSession() {
        guard !session.isRunning else { return }
        Task.detached { [weak self] in self?.session.startRunning() }
    }

    func stopSession() {
        guard session.isRunning else { return }
        Task.detached { [weak self] in self?.session.stopRunning() }
    }

    func capturePhoto() async throws -> UIImage {
        try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
            let settings = AVCapturePhotoSettings()
            photoOutput.capturePhoto(with: settings, delegate: self)
        }
    }
}

extension CameraManager: AVCapturePhotoCaptureDelegate {
    func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishProcessingPhoto photo: AVCapturePhoto,
        error: Error?
    ) {
        defer { continuation = nil }

        if let error {
            continuation?.resume(throwing: error)
            return
        }
        guard
            let data = photo.fileDataRepresentation(),
            let image = UIImage(data: data)
        else {
            continuation?.resume(throwing: CameraError.captureFailure)
            return
        }
        capturedImage = image
        continuation?.resume(returning: image)
    }
}

enum CameraError: LocalizedError {
    case captureFailure

    var errorDescription: String? { "Failed to capture photo. Please try again." }
}
