import Foundation
import Testing

import BookCore
import DomainModels
import FavoriteCore
import MemoCore
import RecentlyViewedCore

@testable import BookSearch

struct SavedBookLookupTests {

    private let viewed = Book(isbn: "1", title: "최근 본의 파친코")
    private let favorite = Book(isbn: "1", title: "즐겨찾기의 파친코")
    private let memoBook = Book(isbn: "1", title: "메모의 파친코")

    private func makeSUT(
        viewed: [Book] = [],
        favorites: [Book] = [],
        memo: Result<MemoLookup, any Error> = .success(.notFound)
    ) -> SavedBookLookup {
        var recentlyViewedClient = RecentlyViewedClient.testValue
        recentlyViewedClient.list = { viewed.map { ViewedBook(book: $0, viewedAt: Date()) } }
        var favoriteClient = FavoriteClient.testValue
        favoriteClient.list = { favorites }
        var memoClient = MemoClient.testValue
        memoClient.memo = { _ in try memo.get() }
        return .saved(recentlyViewed: recentlyViewedClient, favorite: favoriteClient, memo: memoClient)
    }

    @Test
    func 최근본이있으면_최근본의책정보를쓴다() async {
        let sut = self.makeSUT(
            viewed: [self.viewed],
            favorites: [self.favorite],
            memo: .success(.found(BookMemo(book: self.memoBook, text: "메모", updatedAt: Date())))
        )

        #expect(await sut.book("1") == self.viewed)
    }

    @Test
    func 최근본에없으면_즐겨찾기다음메모순으로찾는다() async {
        let favoriteFirst = self.makeSUT(
            favorites: [self.favorite],
            memo: .success(.found(BookMemo(book: self.memoBook, text: "메모", updatedAt: Date())))
        )
        let memoOnly = self.makeSUT(
            memo: .success(.found(BookMemo(book: self.memoBook, text: "메모", updatedAt: Date())))
        )

        #expect(await favoriteFirst.book("1") == self.favorite)
        #expect(await memoOnly.book("1") == self.memoBook)
    }

    @Test
    func 어디에도없거나메모조회가실패하면_저장본이없다() async {
        struct ReadFailure: Error {}
        let nothing = self.makeSUT()
        let memoFails = self.makeSUT(memo: .failure(ReadFailure()))

        #expect(await nothing.book("1") == nil)
        #expect(await memoFails.book("1") == nil)
    }
}
