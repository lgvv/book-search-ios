import Foundation
import XCTest

import BookCore
import BookData
import DomainModels
import NetworksInterface

final class BookSearchDecodingPerformanceTests: XCTestCase {

    private static let pageSize = 100
    private static let pagesPerIteration = 50

    func test검색응답100건_디코딩과도메인변환() {
        let repository = Self.makeRepository(itemCount: Self.pageSize)

        self.measure(metrics: [XCTClockMetric(), XCTCPUMetric()]) {
            self.runSearches(repository)
        }
    }

    func test표지없는응답100건_디코딩과도메인변환() {
        let repository = Self.makeRepository(itemCount: Self.pageSize, includesCover: false)

        self.measure(metrics: [XCTClockMetric()]) {
            self.runSearches(repository)
        }
    }

    private func runSearches(_ repository: any BookRepository) {
        let finished = self.expectation(description: "검색 완료")
        Task {
            for page in 1...Self.pagesPerIteration {
                let result = try await repository.search(query: "성능", page: page)
                XCTAssertEqual(result.books.count, Self.pageSize)
            }
            finished.fulfill()
        }
        self.wait(for: [finished], timeout: 30)
    }

    private static func makeRepository(itemCount: Int, includesCover: Bool = true) -> any BookRepository {
        let body = Self.makeBody(itemCount: itemCount, includesCover: includesCover)
        let transport = FixedResponseTransport(body: body)
        return makeBookRepository(
            httpClient: HTTPClient(transport: transport, middlewares: []),
            baseURL: URL(string: "https://api.booksearch.dev")!,
            pageSize: itemCount,
            connectivity: .constant(.online),
            savedBooks: .none
        )
    }

    private static func makeBody(itemCount: Int, includesCover: Bool) -> Data {
        let items = (0..<itemCount).map { index in
            let cover = includesCover ? #""https://picsum.photos/seed/\#(index)/200/300""# : "null"
            return """
            {"isbn":"978893740\(String(format: "%04d", index))","title":"성능 측정용 도서 제목 \(index)","author":"지은이 \(index)","publisher":"민음사","publishedAt":"2024-01-01","coverImageURL":\(cover)}
            """
        }
        let json = #"{"items":[\#(items.joined(separator: ","))],"page":1,"pageSize":\#(itemCount),"totalCount":100000}"#
        return Data(json.utf8)
    }
}

private struct FixedResponseTransport: HTTPTransport {
    let body: Data

    func send(request: HTTPRequest) async throws -> HTTPResponse {
        HTTPResponse(requestURL: request.url, statusCode: 200, headers: [:], body: self.body)
    }
}
