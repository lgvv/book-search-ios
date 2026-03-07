import Foundation

nonisolated public enum BookLookup: Sendable, Hashable {
    case found(Book, Origin)
    case notFound

    public enum Origin: Sendable, Hashable {
        case server
        case savedCopy
    }

    public var book: Book? {
        guard case let .found(book, _) = self else { return nil }
        return book
    }
}
