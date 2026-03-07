import Foundation

import DomainModels

nonisolated struct FetchBookUseCase: Sendable {
    let service: DefaultBookSearchService

    func callAsFunction(isbn: String) async throws -> BookLookup {
        try await service.book(isbn: isbn)
    }
}
