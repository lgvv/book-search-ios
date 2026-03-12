import Foundation

nonisolated struct BookSearchSchemeParser: DeepLinkParsing {
    func parse(_ url: URL) -> DeepLink? {
        guard url.scheme?.lowercased() == "booksearch" else { return nil }

        switch url.host?.lowercased() {
        case "book":
            guard let isbn = url.deepLinkPathISBN ?? url.deepLinkQueryISBN else { return nil }
            return .book(isbn: isbn)
        case "memo":
            return .memoList
        default:
            return nil
        }
    }
}
