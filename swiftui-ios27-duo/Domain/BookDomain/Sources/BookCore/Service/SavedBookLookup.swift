import Foundation

import DomainModels

public struct SavedBookLookup: Sendable {
    public var book: @Sendable (_ isbn: String) async -> Book?

    public init(book: @escaping @Sendable (_ isbn: String) async -> Book?) {
        self.book = book
    }
}

extension SavedBookLookup {
    public static let none = SavedBookLookup { _ in nil }
}

public enum BookLookupError: Error, Equatable {
    case offline
}
