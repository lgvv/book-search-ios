import CoreGraphics

nonisolated package struct DecodedImage: @unchecked Sendable {
    package let cgImage: CGImage

    package init(cgImage: CGImage) {
        self.cgImage = cgImage
    }

    package var byteCost: Int {
        self.cgImage.bytesPerRow * self.cgImage.height
    }

    package var pixelWidth: Int { self.cgImage.width }
    package var pixelHeight: Int { self.cgImage.height }
}
