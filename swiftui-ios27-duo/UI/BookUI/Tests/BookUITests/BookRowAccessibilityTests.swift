import Foundation
import Testing

import DomainModels

@testable import BookUI

@MainActor
struct BookRowAccessibilityTests {

    private let pachinko = Book(isbn: "1", title: "파친코", author: "이민진", publisher: "인플루엔셜")

    @Test
    func 제목_저자_출판사_부가정보순으로읽는다() {
        let statement = BookRow.makeAccessibilityStatement(
            book: self.pachinko,
            isFavorite: false,
            hasMemo: false,
            caption: "3분 전"
        )

        #expect(statement == "파친코, 이민진, 인플루엔셜, 3분 전")
    }

    @Test
    func 아이콘으로만보이는상태도_문장에넣는다() {
        let statement = BookRow.makeAccessibilityStatement(
            book: self.pachinko,
            isFavorite: true,
            hasMemo: true,
            caption: nil
        )

        #expect(statement == "파친코, 이민진, 인플루엔셜, 즐겨찾기됨, 메모 있음")
    }

    @Test
    func 없는정보는_빈자리없이건너뛴다() {
        let untitled = Book(isbn: "2", title: "수능 특강")

        let statement = BookRow.makeAccessibilityStatement(
            book: untitled,
            isFavorite: false,
            hasMemo: false,
            caption: ""
        )

        #expect(statement == "수능 특강")
    }
}
