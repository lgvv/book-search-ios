import CoreGraphics
import Foundation

nonisolated package enum MemoryPressure {
    package static let warningNotification = Notification.Name("ImageLoader.memoryPressureWarning")
}

nonisolated final class MemoryCache: Sendable {
    nonisolated(unsafe) private let cache = NSCache<NSString, CGImage>()
    nonisolated(unsafe) private let memoryWarningObserver: NSObjectProtocol
    nonisolated(unsafe) private let pressureSource: any DispatchSourceMemoryPressure

    init(countLimit: Int = 300, totalCostLimit: Int = MemoryCache.defaultCostLimit) {
        self.cache.countLimit = countLimit
        self.cache.totalCostLimit = totalCostLimit

        nonisolated(unsafe) let cache = self.cache
        self.memoryWarningObserver = NotificationCenter.default.addObserver(
            forName: MemoryPressure.warningNotification,
            object: nil,
            queue: nil
        ) { _ in
            cache.removeAllObjects()
        }

        let source = DispatchSource.makeMemoryPressureSource(eventMask: [.warning, .critical])
        source.setEventHandler {
            NotificationCenter.default.post(name: MemoryPressure.warningNotification, object: nil)
        }
        source.activate()
        self.pressureSource = source
    }

    static var defaultCostLimit: Int {
        min(128 * 1024 * 1024, Int(ProcessInfo.processInfo.physicalMemory / 8))
    }

    func image(for url: URL, pixelSize: CGSize?) -> DecodedImage? {
        self.cache.object(forKey: Self.key(url, pixelSize)).map(DecodedImage.init(cgImage:))
    }

    func store(_ image: DecodedImage, for url: URL, pixelSize: CGSize?) {
        self.cache.setObject(
            image.cgImage,
            forKey: Self.key(url, pixelSize),
            cost: image.byteCost
        )
    }

    private static func key(_ url: URL, _ pixelSize: CGSize?) -> NSString {
        guard let pixelSize else {
            return "\(url.absoluteString)|full" as NSString
        }
        let width = Int(pixelSize.width.rounded())
        let height = Int(pixelSize.height.rounded())
        return "\(url.absoluteString)|\(width)x\(height)" as NSString
    }
}
