import Foundation

nonisolated public enum AppEnvironment {
    public static let bundleIdentifier = "com.lgvv.booksearch"

    public static let logSubsystem = bundleIdentifier

    public static var storageSuiteName: String {
#if DEBUG
        return "booksearch.storage.debug"
#else
        return "booksearch.storage"
#endif
    }

    public static let imageCacheDirectoryName = "ImageLoader"

    public static var isUITesting: Bool {
#if DEBUG || PERFORMANCE_TESTING
        return ProcessInfo.processInfo.arguments.contains("-uiTesting")
#else
        return false
#endif
    }

    public static var uiTestingFailsWrites: Bool {
        self.isUITesting && ProcessInfo.processInfo.arguments.contains("-uiTestingFailWrites")
    }

    public static var uiTestingBookLookupOffline: Bool {
        self.isUITesting && ProcessInfo.processInfo.arguments.contains("-uiTestingBookLookupOffline")
    }

    public static let universalLinkHosts: Set<String> = [
        "booksearch.app",
        "www.booksearch.app"
    ]
}
