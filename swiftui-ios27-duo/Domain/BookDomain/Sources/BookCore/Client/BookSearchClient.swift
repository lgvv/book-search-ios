import Foundation

import DomainModels
import DependencyResolver

nonisolated public struct BookSearchClient: Sendable {
    public var search: @Sendable (_ query: String, _ page: Int) async throws -> SearchPage
    public var book: @Sendable (_ isbn: String) async throws -> BookLookup

    public init(
        search: @escaping @Sendable (_ query: String, _ page: Int) async throws -> SearchPage,
        book: @escaping @Sendable (_ isbn: String) async throws -> BookLookup
    ) {
        self.search = search
        self.book = book
    }
}

nonisolated extension BookSearchClient {
    public static var testValue: Self {
        Self(
            search: { _, _ in fatalError("unimplemented: BookSearchClient.search") },
            book: { _ in fatalError("unimplemented: BookSearchClient.book") }
        )
    }
}

nonisolated public enum BookSearchClientKey: ResolverKey {
    public static var testValue: BookSearchClient { .testValue }
}
