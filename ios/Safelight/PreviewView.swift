import MetalKit
import SwiftUI
import CoreVideo

/// Live view: camera BGRA buffers → Metal texture → full-screen pass (aspect fill). The film pipeline goes here in phase 3.
final class PreviewRenderer: NSObject, MTKViewDelegate {
    let device: MTLDevice? = MTLCreateSystemDefaultDevice()
    private var queue: MTLCommandQueue?
    private var pipeline: MTLRenderPipelineState?
    private var cache: CVMetalTextureCache?
    private let lock = NSLock()
    private var latest: CVPixelBuffer?

    override init() {
        super.init()
        guard let device else { return }
        queue = device.makeCommandQueue()
        CVMetalTextureCacheCreate(nil, nil, device, nil, &cache)
        if let lib = device.makeDefaultLibrary() {
            let d = MTLRenderPipelineDescriptor()
            d.vertexFunction = lib.makeFunction(name: "previewVertex")
            d.fragmentFunction = lib.makeFunction(name: "previewFragment")
            d.colorAttachments[0].pixelFormat = .bgra8Unorm
            pipeline = try? device.makeRenderPipelineState(descriptor: d)
        }
    }

    /// Called on the video queue for every frame; the view picks up the newest one.
    func push(_ pb: CVPixelBuffer) {
        lock.lock(); latest = pb; lock.unlock()
    }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    func draw(in view: MTKView) {
        lock.lock(); let pb = latest; lock.unlock()
        guard let pb, let cache, let queue, let pipeline,
              let pass = view.currentRenderPassDescriptor, let drawable = view.currentDrawable else { return }
        let w = CVPixelBufferGetWidth(pb), h = CVPixelBufferGetHeight(pb)
        var cvTex: CVMetalTexture?
        CVMetalTextureCacheCreateTextureFromImage(nil, cache, pb, nil, .bgra8Unorm, w, h, 0, &cvTex)
        guard let cvTex, let tex = CVMetalTextureGetTexture(cvTex),
              let cmd = queue.makeCommandBuffer(),
              let enc = cmd.makeRenderCommandEncoder(descriptor: pass) else { return }

        // Aspect fill: scale UVs so the image covers the view without stretching.
        let viewAspect = Float(view.drawableSize.width / max(view.drawableSize.height, 1))
        let imgAspect = Float(w) / Float(max(h, 1))
        var scale = SIMD2<Float>(1, 1)
        if imgAspect > viewAspect { scale.x = viewAspect / imgAspect } else { scale.y = imgAspect / viewAspect }

        enc.setRenderPipelineState(pipeline)
        enc.setFragmentTexture(tex, index: 0)
        enc.setFragmentBytes(&scale, length: MemoryLayout<SIMD2<Float>>.size, index: 0)
        enc.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        enc.endEncoding()
        cmd.present(drawable)
        cmd.addCompletedHandler { _ in _ = cvTex }   // keep the CoreVideo texture alive until the GPU is done
        cmd.commit()
    }
}

struct PreviewView: UIViewRepresentable {
    let renderer: PreviewRenderer

    func makeUIView(context: Context) -> MTKView {
        let v = MTKView(frame: .zero, device: renderer.device)
        v.colorPixelFormat = .bgra8Unorm
        v.framebufferOnly = true
        v.preferredFramesPerSecond = 30
        v.delegate = renderer
        v.clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
        return v
    }

    func updateUIView(_ uiView: MTKView, context: Context) {}
}
