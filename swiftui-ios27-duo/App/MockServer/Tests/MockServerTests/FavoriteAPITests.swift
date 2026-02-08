import Foundation
import Testing

import DiagnosticsInterface
import Persistence
import PersistenceInterface

@testable import MockServer

struct FavoriteAPITests {

    private var store: FavoriteRecordStore!
    private var sut: MockRouter!

    init() {
        Log.bootstrapForTesting()
        self.store = FavoriteRecordStore(
            store: SwiftDataStoreFactory.inMemory.make(FavoriteFakeDB.storeName, FavoriteMigrationPlan.self)
        )
        self.sut = MockRouter(
            collections: [FavoriteHandler(store: self.store)],
            middlewares: []
        )
    }

    private func makeAddRequest(isbn: String, title: String = "파친코") -> URLRequest {
        let body = Data("""
        {"isbn":"\(isbn)","title":"\(title)","author":"이민진","publisher":"인플루엔셜","publishedAt":"2022.08.05","coverImageURL":null}
        """.utf8)
        return URLRequest.make(.post, "https://api.booksearch.dev/v1/favorites", body: body)
    }

    @Test
    func 아무것도추가하지않았으면_빈목록을준다() async throws {
        let response = try await self.sut.respond(
            to: URLRequest.get("https://api.booksearch.dev/v1/favorites")
        )

        #expect(response.statusCode == 200)
        #expect((response.json["items"] as? [Any])?.count == 0)
    }

    @Test
    func 추가한책이_목록에나온다() async throws {
        _ = try await self.sut.respond(to: self.makeAddRequest(isbn: "1"))

        let response = try await self.sut.respond(
            to: URLRequest.get("https://api.booksearch.dev/v1/favorites")
        )

        let items = try #require(response.json["items"] as? [[String: Any]])
        #expect(items.count == 1)
        #expect(items.first?["isbn"] as? String == "1")
    }

    @Test
    func 목록은_최근추가순으로내려온다() async throws {
        _ = try await self.sut.respond(to: self.makeAddRequest(isbn: "1"))
        _ = try await self.sut.respond(to: self.makeAddRequest(isbn: "2"))
        _ = try await self.sut.respond(to: self.makeAddRequest(isbn: "3"))

        let response = try await self.sut.respond(
            to: URLRequest.get("https://api.booksearch.dev/v1/favorites")
        )

        let items = try #require(response.json["items"] as? [[String: Any]])
        #expect(items.compactMap { $0["isbn"] as? String } == ["3", "2", "1"])
    }

    @Test
    func 추가에성공하면_201과생성된항목을준다() async throws {
        let response = try await self.sut.respond(to: self.makeAddRequest(isbn: "1"))

        #expect(response.statusCode == 201)
        #expect(response.json["isbn"] as? String == "1")
    }

    @Test
    func 생성시각은_서버가부여한다() async throws {
        let response = try await self.sut.respond(to: self.makeAddRequest(isbn: "1"))

        let createdAt = response.json["createdAt"] as? String

        #expect(createdAt != nil)
    }

    @Test
    func 이미있는isbn을추가하면_409를준다() async throws {
        _ = try await self.sut.respond(to: self.makeAddRequest(isbn: "1"))

        let response = try await self.sut.respond(to: self.makeAddRequest(isbn: "1"))

        #expect(response.statusCode == 409)
        #expect(response.errorCode == "DUPLICATE_ISBN")
    }

    @Test
    func 중복추가가거절돼도_기존항목은그대로다() async throws {
        _ = try await self.sut.respond(to: self.makeAddRequest(isbn: "1", title: "원래 제목"))

        _ = try await self.sut.respond(to: self.makeAddRequest(isbn: "1", title: "다른 제목"))

        let response = try await self.sut.respond(
            to: URLRequest.get("https://api.booksearch.dev/v1/favorites")
        )
        let items = try #require(response.json["items"] as? [[String: Any]])
        #expect(items.count == 1)
        #expect(items.first?["title"] as? String == "원래 제목")
    }

    @Test
    func 본문이없으면_400을준다() async throws {
        let response = try await self.sut.respond(
            to: URLRequest.make(.post, "https://api.booksearch.dev/v1/favorites")
        )

        #expect(response.statusCode == 400)
        #expect(response.errorCode == "BAD_REQUEST")
    }

    @Test
    func 본문이규격에맞지않으면_400을준다() async throws {
        let body = Data(#"{"제목":"파친코"}"#.utf8)

        let response = try await self.sut.respond(
            to: URLRequest.make(.post, "https://api.booksearch.dev/v1/favorites", body: body)
        )

        #expect(response.statusCode == 400)
    }

    @Test
    func 제거에성공하면_204를주고본문이없다() async throws {
        _ = try await self.sut.respond(to: self.makeAddRequest(isbn: "1"))

        let response = try await self.sut.respond(
            to: URLRequest.make(.delete, "https://api.booksearch.dev/v1/favorites/1")
        )

        #expect(response.statusCode == 204)
        #expect(response.body == Data())
    }

    @Test
    func 제거하면_목록에서빠진다() async throws {
        _ = try await self.sut.respond(to: self.makeAddRequest(isbn: "1"))
        _ = try await self.sut.respond(to: self.makeAddRequest(isbn: "2"))

        _ = try await self.sut.respond(
            to: URLRequest.make(.delete, "https://api.booksearch.dev/v1/favorites/1")
        )

        let response = try await self.sut.respond(
            to: URLRequest.get("https://api.booksearch.dev/v1/favorites")
        )
        let items = try #require(response.json["items"] as? [[String: Any]])
        #expect(items.compactMap { $0["isbn"] as? String } == ["2"])
    }

    @Test
    func 없는isbn을제거하면_404를준다() async throws {
        let response = try await self.sut.respond(
            to: URLRequest.make(.delete, "https://api.booksearch.dev/v1/favorites/없는isbn")
        )

        #expect(response.statusCode == 404)
        #expect(response.errorCode == "NOT_FOUND")
    }

    @Test
    func 같은책을제거두번하면_두번째는404다() async throws {
        _ = try await self.sut.respond(to: self.makeAddRequest(isbn: "1"))
        _ = try await self.sut.respond(
            to: URLRequest.make(.delete, "https://api.booksearch.dev/v1/favorites/1")
        )

        let response = try await self.sut.respond(
            to: URLRequest.make(.delete, "https://api.booksearch.dev/v1/favorites/1")
        )

        #expect(response.statusCode == 404)
    }
}

struct FavoriteRecordStoreTests {

    private var sut: FavoriteRecordStore!

    init() {
        self.sut = FavoriteRecordStore(
            store: SwiftDataStoreFactory.inMemory.make(FavoriteFakeDB.storeName, FavoriteMigrationPlan.self)
        )
    }

    private func makeRecord(_ isbn: String, createdAt: Date = Date()) -> FavoriteRecord {
        FavoriteRecord(
            isbn: isbn,
            title: "파친코",
            author: "이민진",
            publisher: "인플루엔셜",
            publishedAt: "2022.08.05",
            coverImageURL: nil,
            createdAt: createdAt
        )
    }

    @Test
    func 처음삽입하면_레코드를돌려준다() async throws {
        let inserted = try await self.sut.insertIfAbsent(self.makeRecord("1"))

        #expect(inserted?.isbn == "1")
    }

    @Test
    func 이미있는isbn을삽입하면_nil을돌려준다() async throws {
        _ = try await self.sut.insertIfAbsent(self.makeRecord("1"))

        let second = try await self.sut.insertIfAbsent(self.makeRecord("1"))

        #expect(second == nil)
    }

    @Test
    func 삭제에성공하면_true를돌려준다() async throws {
        _ = try await self.sut.insertIfAbsent(self.makeRecord("1"))

        let didDelete = try await self.sut.delete(isbn: "1")

        #expect(didDelete)
    }

    @Test
    func 없는것을삭제하면_false를돌려준다() async throws {
        let didDelete = try await self.sut.delete(isbn: "없는isbn")

        #expect(!(didDelete))
    }

    @Test
    func 전체조회는_생성시각내림차순이다() async throws {
        _ = try await self.sut.insertIfAbsent(self.makeRecord("옛것", createdAt: Date(timeIntervalSince1970: 100)))
        _ = try await self.sut.insertIfAbsent(self.makeRecord("새것", createdAt: Date(timeIntervalSince1970: 200)))

        let records = try await self.sut.all()

        #expect(records.map(\.isbn) == ["새것", "옛것"])
    }
}
