import Foundation
import Testing

import DomainModels

@testable import BookUI

struct BookRowEqualityTests {

    private let pachinko = Book(isbn: "1", title: "파친코", author: "이민진")

    @MainActor
    @Test
    func 렌더링입력이같으면_클로저가달라도같다() {
        let first = BookRow(book: self.pachinko, isFavorite: true, hasMemo: false) {}
        let second = BookRow(book: self.pachinko, isFavorite: true, hasMemo: false) { print("다른 클로저") }

        #expect(first == second)
    }

    @MainActor
    @Test
    func 즐겨찾기상태가다르면_다르다() {
        let first = BookRow(book: self.pachinko, isFavorite: true, hasMemo: false)
        let second = BookRow(book: self.pachinko, isFavorite: false, hasMemo: false)

        #expect(first != second)
    }

    @MainActor
    @Test
    func 메모유무가다르면_다르다() {
        let first = BookRow(book: self.pachinko, isFavorite: false, hasMemo: true)
        let second = BookRow(book: self.pachinko, isFavorite: false, hasMemo: false)

        #expect(first != second)
    }

    @MainActor
    @Test
    func 캡션이다르면_다르다() {
        let first = BookRow(book: self.pachinko, isFavorite: false, hasMemo: false, caption: "2분 전")
        let second = BookRow(book: self.pachinko, isFavorite: false, hasMemo: false, caption: "3분 전")

        #expect(first != second)
    }

    @MainActor
    @Test
    func 책이다르면_다르다() {
        let almond = Book(isbn: "2", title: "아몬드")
        let first = BookRow(book: self.pachinko, isFavorite: false, hasMemo: false)
        let second = BookRow(book: almond, isFavorite: false, hasMemo: false)

        #expect(first != second)
    }
}
