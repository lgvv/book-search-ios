import Foundation

import DomainModels
import BookCore
import NetworksInterface

nonisolated struct DefaultBookRepository: BookRepository {
    let httpClient: HTTPClient
    let apiService: BookAPIService
    let connectivity: ConnectivityClient
    let savedBooks: SavedBookLookup

    func book(isbn: String) async throws -> BookLookup {
        do {
            let result = try await FallbackFlow.run(
                connectivity: self.connectivity.current(),
                remote: { try await self.remoteBook(isbn: isbn) },
                local: { await self.savedBooks.book(isbn).map { BookLookup.found($0, .savedCopy) } }
            )
            return result.value
        } catch where FallbackFlow.isConnectivityFailure(error) {
            throw BookLookupError.offline
        }
    }

    private func remoteBook(isbn: String) async throws -> BookLookup {
        let request = self.apiService.bookRequest(isbn: isbn)
        do {
            let dto: BookItemDTO = try await self.httpClient.send(request: request)
            return .found(dto.asDomain, .server)
        } catch let failure as HTTPFailure where failure.response?.statusCode == 404 {
            return .notFound
        }
    }

    func search(query: String, page: Int) async throws -> SearchPage {
        let request = try self.apiService.searchRequest(query: query, page: page)
        let dto: BookSearchResponseDTO = try await self.httpClient.send(request: request)

        return SearchPage(
            books: dto.items.map(\.asDomain),
            pageNo: dto.page,
            totalCount: dto.totalCount,
            hasNext: dto.page * dto.pageSize < dto.totalCount
        )
    }
}

nonisolated public func makeBookRepository(
    httpClient: HTTPClient,
    baseURL: URL,
    pageSize: Int = 20,
    connectivity: ConnectivityClient,
    savedBooks: SavedBookLookup
) -> any BookRepository {
    DefaultBookRepository(
        httpClient: httpClient,
        apiService: BookAPIService(baseURL: baseURL, pageSize: pageSize),
        connectivity: connectivity,
        savedBooks: savedBooks
    )
}
