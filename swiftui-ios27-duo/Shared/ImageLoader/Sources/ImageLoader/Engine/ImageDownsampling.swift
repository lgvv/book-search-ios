import CoreGraphics
import Foundation
import ImageIO

nonisolated enum ImageDownsampling {
    static func decode(_ data: Data, pixelSize: CGSize?) -> DecodedImage? {
        let sourceOptions = [kCGImageSourceShouldCache: false] as CFDictionary
        guard let source = CGImageSourceCreateWithData(data as CFData, sourceOptions) else {
            return nil
        }

        let options = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: Self.maxPixelSize(for: source, filling: pixelSize)
        ] as CFDictionary

        guard let thumbnail = CGImageSourceCreateThumbnailAtIndex(source, 0, options) else {
            return nil
        }
        return DecodedImage(cgImage: thumbnail)
    }

    private static func maxPixelSize(for source: CGImageSource, filling pixelSize: CGSize?) -> Int {
        guard
            let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
            let width = (properties[kCGImagePropertyPixelWidth] as? NSNumber)?.doubleValue,
            let height = (properties[kCGImagePropertyPixelHeight] as? NSNumber)?.doubleValue,
            width > 0, height > 0
        else {
            return pixelSize.map { Int(max($0.width, $0.height).rounded()) } ?? Int.max
        }

        let original = Int(max(width, height).rounded())

        guard let pixelSize, pixelSize.width > 0, pixelSize.height > 0 else {
            return original
        }

        let fillScale = max(pixelSize.width / width, pixelSize.height / height)
        guard fillScale < 1 else { return original }

        return Int((max(width, height) * fillScale).rounded())
    }
}
