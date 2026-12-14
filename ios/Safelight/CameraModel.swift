import AVFoundation
import Photos
import SwiftUI

/// Owns the capture session: back wide camera, a BGRA video stream into the Metal renderer, and a photo output.
final class CameraModel: NSObject, ObservableObject {
    @Published var status = "Starting…"
    @Published var ready = false

    let renderer = PreviewRenderer()

    private let session = AVCaptureSession()
    private let sessionQueue = DispatchQueue(label: "safelight.session")
    private let videoQueue = DispatchQueue(label: "safelight.video", qos: .userInteractive)
    private let videoOutput = AVCaptureVideoDataOutput()
    private let photoOutput = AVCapturePhotoOutput()
    private var configured = false

    func start() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            sessionQueue.async { self.configureAndRun() }
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { ok in
                if ok { self.sessionQueue.async { self.configureAndRun() } } else { self.setStatus("Camera access denied") }
            }
        default:
            setStatus("Allow camera access in Settings")
        }
    }

    func stop() {
        sessionQueue.async { if self.session.isRunning { self.session.stopRunning() } }
    }

    private func configureAndRun() {
        if !configured {
            guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
                  let input = try? AVCaptureDeviceInput(device: device) else {
                setStatus("No back camera"); return
            }
            session.beginConfiguration()
            session.sessionPreset = .photo
            if session.canAddInput(input) { session.addInput(input) }

            videoOutput.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
            videoOutput.alwaysDiscardsLateVideoFrames = true
            videoOutput.setSampleBufferDelegate(self, queue: videoQueue)
            if session.canAddOutput(videoOutput) { session.addOutput(videoOutput) }
            if let c = videoOutput.connection(with: .video), c.isVideoRotationAngleSupported(90) {
                c.videoRotationAngle = 90   // portrait buffers, so the shader needs no rotation
            }

            if session.canAddOutput(photoOutput) { session.addOutput(photoOutput) }
            photoOutput.maxPhotoQualityPrioritization = .quality
            session.commitConfiguration()
            configured = true
            let name = device.localizedName
            setStatus(name)
        }
        session.startRunning()
        DispatchQueue.main.async { self.ready = self.session.isRunning }
    }

    func capture() {
        sessionQueue.async {
            if let c = self.photoOutput.connection(with: .video), c.isVideoRotationAngleSupported(90) {
                c.videoRotationAngle = 90
            }
            let settings = AVCapturePhotoSettings(format: [AVVideoCodecKey: AVVideoCodecType.jpeg])
            settings.photoQualityPrioritization = .balanced
            self.photoOutput.capturePhoto(with: settings, delegate: self)
        }
    }

    private func setStatus(_ s: String) {
        DispatchQueue.main.async { self.status = s }
    }
}

extension CameraModel: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let pb = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        renderer.push(pb)
    }
}

extension CameraModel: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        if let error { setStatus("Capture failed: \(error.localizedDescription)"); return }
        guard let data = photo.fileDataRepresentation() else { setStatus("No photo data"); return }
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { auth in
            guard auth == .authorized || auth == .limited else { self.setStatus("Allow adding to Photos in Settings"); return }
            PHPhotoLibrary.shared().performChanges({
                PHAssetCreationRequest.forAsset().addResource(with: .photo, data: data, options: nil)
            }) { ok, err in
                self.setStatus(ok ? "Saved to Photos" : "Save failed: \(err?.localizedDescription ?? "?")")
            }
        }
    }
}
