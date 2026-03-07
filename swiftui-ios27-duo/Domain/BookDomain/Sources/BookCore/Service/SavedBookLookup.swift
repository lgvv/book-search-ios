import Foundation

import DomainModels

nonisolated public struct SavedBookLookup: Sendable {
    public var book: @Sendable (_ isbn: String) async -> Book?

    public init(book: @escaping @Sendable (_ isbn: String) async -> Book?) {
        self.book = book
    }
}

nonisolated extension SavedBookLookup {
    public static let none = SavedBookLookup { _ in nil }
}

nonisolated public enum BookLookupError: Error, Equatable {
    case offline
}
