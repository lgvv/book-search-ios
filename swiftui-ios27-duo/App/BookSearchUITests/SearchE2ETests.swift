import XCTest

@MainActor
final class SearchE2ETests: XCTestCase {

    func test검색하면_결과가나오고_행을누르면_상세가열린다() {
        let sut = BookSearchApp.launch()

        sut.search("1984")

        XCTAssertTrue(sut.row(titled: "1984").waitForExistence(timeout: 5))
        sut.openDetail(of: "1984")
        XCTAssertTrue(sut.app.staticTexts["1984"].exists, "상세에 제목이 보여야 함")
    }

    func test한글검색어로도_검색된다() {
        let sut = BookSearchApp.launch()

        sut.search("파친코")

        XCTAssertTrue(sut.row(titled: "파친코").waitForExistence(timeout: 5))
    }

    func test최근검색어는_스와이프로지울수있다() {
        let sut = BookSearchApp.launch()
        sut.search("Refactoring")
        XCTAssertTrue(sut.row(titled: "Refactoring").waitForExistence(timeout: 5))
        sut.clearSearch()
        let recent = sut.app.buttons["Refactoring"]
        XCTAssertTrue(recent.waitForExistence(timeout: 5))

        recent.swipeLeft()
        sut.app.buttons["삭제"].tap()

        XCTAssertTrue(sut.waitUntil { !recent.exists }, "삭제한 검색어가 사라져야 함")
    }

    func test목록의하트로_즐겨찾기하면_행상태와즐겨찾기탭에반영된다() {
        let sut = BookSearchApp.launch()
        sut.search("1984")
        let row = sut.row(titled: "1984")
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        XCTAssertFalse(row.label.contains("즐겨찾기됨"))

        sut.tapHeart(inRowTitled: "1984")

        XCTAssertTrue(sut.waitUntil { sut.row(titled: "1984").label.contains("즐겨찾기됨") })
        sut.openTab("즐겨찾기")
        XCTAssertTrue(sut.row(titled: "1984").waitForExistence(timeout: 5))
    }

    func test결과가없으면_빈상태를알린다() {
        let sut = BookSearchApp.launch()

        sut.search("zzqx")

        XCTAssertTrue(sut.text(containing: "검색 결과가 없습니다").waitForExistence(timeout: 5))
    }

    func test검색한단어는_최근검색어로남고_누르면다시검색한다() {
        let sut = BookSearchApp.launch()
        sut.search("Refactoring")
        XCTAssertTrue(sut.row(titled: "Refactoring").waitForExistence(timeout: 5))

        sut.searchField.buttons.firstMatch.tap()
        let recent = sut.app.buttons["Refactoring"]
        XCTAssertTrue(recent.waitForExistence(timeout: 5), "최근 검색어가 버튼으로 노출돼야 함")
        recent.tap()

        XCTAssertTrue(sut.row(titled: "Refactoring").waitForExistence(timeout: 5))
    }

    func test결과가여러페이지면_끝까지내리면_다음페이지를불러온다() {
        let sut = BookSearchApp.launch()
        sut.search("민음사")
        XCTAssertEqual(sut.searchField.value as? String, "민음사", "한글 검색어가 입력돼야 함")
        XCTAssertTrue(sut.row(titled: "그리스인 조르바").waitForExistence(timeout: 5), "첫 페이지 결과가 보여야 함")

        let lastPageBook = sut.row(titled: "파우스트")
        for _ in 0..<10 where !lastPageBook.exists {
            sut.list.swipeUp()
        }

        XCTAssertTrue(lastPageBook.waitForExistence(timeout: 5), "다음 페이지 항목이 보여야 함")
    }
}
