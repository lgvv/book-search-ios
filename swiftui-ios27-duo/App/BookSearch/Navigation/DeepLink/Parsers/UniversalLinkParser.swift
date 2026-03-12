import Foundation

nonisolated struct UniversalLinkParser: DeepLinkParsing {
    private let allowedHosts: Set<String>

    init(allowedHosts: Set<String>) {
        self.allowedHosts = allowedHosts
    }

    func parse(_ url: URL) -> DeepLink? {
        guard let scheme = url.scheme?.lowercased(), scheme == "http" || scheme == "https" else {
            return nil
        }
        guard let host = url.host?.lowercased(), self.allowedHosts.contains(host) else {
            return nil
        }
        guard let isbn = url.deepLinkPathISBN else { return nil }
        return .book(isbn: isbn)
    }
}
