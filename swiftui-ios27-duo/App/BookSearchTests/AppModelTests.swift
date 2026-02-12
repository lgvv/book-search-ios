import Foundation
import Testing

import DomainModels

@testable import BookSearch

@MainActor
struct AppModelTests {

    private let pachinko = Book(isbn: "1", title: "파친코")
    private let freeLunch = Book(isbn: "2", title: "공짜 점심은 없다")

    private func makeModel() -> AppModel {
        AppModel(universalLinkHosts: ["booksearch.app"])
    }

    @Test
    func 좁은화면의도서딥링크는_상세모달을연다() {
        let sut = self.makeModel()

        sut.open(URL(string: "booksearch://book/9788937400018")!)

        #expect(sut.deepLinkedBook?.isbn == "9788937400018")
        #expect(sut.search.selection == nil)
    }

    @Test
    func 넓은화면의도서딥링크는_모달대신_검색탭상세열에연다() {
        let sut = self.makeModel()
        sut.isWideLayout = true
        sut.selectedTab = .memo

        sut.open(URL(string: "booksearch://book/9788937400018")!)

        #expect(sut.deepLinkedBook == nil)
        #expect(sut.selectedTab == .search)
        #expect(sut.search.selection?.source == .isbn("9788937400018"))
        #expect(sut.search.compactColumn == .detail)
    }

    @Test
    func 좁은화면에서연딥링크모달은_넓어지면_검색탭상세열로옮긴다() {
        let sut = self.makeModel()
        sut.selectedTab = .memo
        sut.open(URL(string: "booksearch://book/9788937400018")!)

        sut.isWideLayout = true
        sut.moveDeepLinkedBookToDetailColumn()

        #expect(sut.deepLinkedBook == nil)
        #expect(sut.selectedTab == .search)
        #expect(sut.search.selection?.source == .isbn("9788937400018"))
    }

    @Test
    func 좁은화면에서는_딥링크모달을옮기지않는다() {
        let sut = self.makeModel()
        sut.open(URL(string: "booksearch://book/9788937400018")!)

        sut.moveDeepLinkedBookToDetailColumn()

        #expect(sut.deepLinkedBook?.isbn == "9788937400018")
        #expect(sut.search.selection == nil)
    }

    @Test
    func 메모딥링크가_메모탭을선택하고_모달을닫는다() {
        let sut = self.makeModel()
        sut.deepLinkedBook = .init(isbn: "9788937400018")

        sut.open(URL(string: "booksearch://memo")!)

        #expect(sut.selectedTab == .memo)
        #expect(sut.deepLinkedBook == nil)
    }

    @Test
    func 해석되지않는딥링크는_아무것도바꾸지않는다() {
        let sut = self.makeModel()

        sut.open(URL(string: "unknownscheme://book/9788937400018")!)

        #expect(sut.selectedTab == .search)
        #expect(sut.deepLinkedBook == nil)
        #expect(sut.search == TabNavigation())
    }

    @Test
    func 책을고르면_그탭의상세열에만열린다() {
        let sut = self.makeModel()

        sut.select(self.pachinko, in: .favorite)

        #expect(sut.favorite.selection?.source == .book(self.pachinko))
        #expect(sut.favorite.compactColumn == .detail)
        #expect(sut.search == TabNavigation())
        #expect(sut.memo == TabNavigation())
    }

    @Test
    func 같은책을다시골라도_새로연것으로취급한다() {
        let sut = self.makeModel()
        sut.select(self.pachinko, in: .search)
        let first = sut.search.selection?.id

        sut.select(self.pachinko, in: .search)

        #expect(sut.search.selection?.id != first)
    }

    @Test
    func 다른책을고르면_상세열의메모편집이걷힌다() {
        let sut = self.makeModel()
        sut.select(self.pachinko, in: .search)
        sut.push(.memoEdit(self.pachinko), in: .search)

        sut.select(self.freeLunch, in: .search)

        #expect(sut.search.detailPath.isEmpty)
        #expect(sut.search.selection?.source == .book(self.freeLunch))
    }

    @Test
    func push는_지정한탭의상세열에만쌓인다() {
        let sut = self.makeModel()
        sut.select(self.pachinko, in: .memo)

        sut.push(.memoEdit(self.pachinko), in: .memo)

        #expect(sut.memo.detailPath == [.memoEdit(self.pachinko)])
        #expect(sut.search.detailPath.isEmpty)
    }

    @Test
    func pop은_해당탭상세열의마지막목적지를걷어낸다() {
        let sut = self.makeModel()
        sut.select(self.pachinko, in: .search)
        sut.push(.memoEdit(self.pachinko), in: .search)

        sut.pop(in: .search)

        #expect(sut.search.detailPath.isEmpty)
        #expect(sut.search.selection?.source == .book(self.pachinko))
    }

    @Test
    func 빈경로의pop은_무해하다() {
        let sut = self.makeModel()

        sut.pop(in: .memo)

        #expect(sut.memo == TabNavigation())
    }

    @Test
    func 연달아실패하면_마지막토스트만남는다() {
        let sut = self.makeModel()

        sut.showToast("첫 번째")
        sut.showToast("두 번째")

        #expect(sut.toast?.text == "두 번째")
    }
}
