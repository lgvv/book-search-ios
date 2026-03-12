import os

import BookCore

nonisolated enum PerformanceSignposts {
    static let category = "Performance"
    static let bookSearch: StaticString = "BookSearch"
    static let bookLookup: StaticString = "BookLookup"

    static func makeSignposter() -> OSSignposter {
        OSSignposter(subsystem: AppEnvironment.logSubsystem, category: Self.category)
    }
}

nonisolated extension BookSearchClient {
    func signposted(by signposter: OSSignposter) -> Self {
        Self(
            search: { query, page in
                let state = signposter.beginInterval(PerformanceSignposts.bookSearch, id: signposter.makeSignpostID())
                defer { signposter.endInterval(PerformanceSignposts.bookSearch, state) }
                return try await self.search(query, page)
            },
            book: { isbn in
                let state = signposter.beginInterval(PerformanceSignposts.bookLookup, id: signposter.makeSignpostID())
                defer { signposter.endInterval(PerformanceSignposts.bookLookup, state) }
                return try await self.book(isbn)
            }
        )
    }
}
