import XCTest

@MainActor
final class FailureE2ETests: XCTestCase {

    func test즐겨찾기추가가실패하면_토스트로알리고_하트가되돌아간다() {
        let sut = BookSearchApp.launch(failWrites: true)
        sut.search("Clean Code")
        sut.openDetail(of: "Clean Code")

        sut.favoriteButton.tap()

        XCTAssertTrue(sut.text(containing: "즐겨찾기에 추가하지 못했습니다").waitForExistence(timeout: 5))
        XCTAssertTrue(sut.waitUntil { sut.favoriteButton.value as? String == "해제됨" }, "실패하면 원래 상태로 돌아가야 함")
    }

    func test목록에서즐겨찾기가실패해도_행상태가되돌아간다() {
        let sut = BookSearchApp.launch(failWrites: true)
        sut.search("1984")
        XCTAssertTrue(sut.row(titled: "1984").waitForExistence(timeout: 5))

        sut.tapHeart(inRowTitled: "1984")

        XCTAssertTrue(sut.text(containing: "즐겨찾기에 추가하지 못했습니다").waitForExistence(timeout: 5))
        XCTAssertTrue(sut.waitUntil { !sut.row(titled: "1984").label.contains("즐겨찾기됨") })
    }
}
