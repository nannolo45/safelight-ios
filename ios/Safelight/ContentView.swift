import SwiftUI

/// Phase 1 shoot screen: 3:4 live view and a shutter button. Proves camera, Metal preview, capture and install.
struct ContentView: View {
    @StateObject private var camera = CameraModel()

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 0) {
                Spacer(minLength: 0)
                PreviewView(renderer: camera.renderer)
                    .aspectRatio(3.0 / 4.0, contentMode: .fit)
                Spacer(minLength: 0)
                HStack {
                    Text(camera.status)
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.7))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Button(action: camera.capture) {
                        ZStack {
                            Circle().stroke(.white, lineWidth: 2).frame(width: 74, height: 74)
                            Circle().fill(.white).frame(width: 62, height: 62)
                        }
                    }
                    .disabled(!camera.ready)
                    .accessibilityLabel("Shutter")
                    Spacer().frame(maxWidth: .infinity)
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 28)
            }
        }
        .onAppear { camera.start() }
        .onDisappear { camera.stop() }
    }
}
