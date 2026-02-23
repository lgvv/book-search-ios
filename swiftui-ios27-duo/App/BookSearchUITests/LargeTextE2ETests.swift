import XCTest

@MainActor
final class LargeTextE2ETests: XCTestCase {

    func test가장큰글자에서도_검색부터메모저장까지된다() {
        let sut = BookSearchApp.launch(contentSize: BookSearchApp.largestTextSize)

        sut.search("1984")
        sut.openDetail(of: "1984")

        let write = sut.app.buttons["메모 작성"]
        let pane = sut.app.scrollViews
            .containing(NSPredicate(format: "label == %@", "메모 작성"))
            .firstMatch
        for _ in 0..<5 where !write.isHittable {
            pane.swipeUp()
        }
        XCTAssertTrue(write.isHittable, "메모 작성 버튼에 닿을 수 있어야 함")

        sut.openMemoEditor(buttonTitle: "메모 작성")
        sut.replaceMemo(with: "large text")
        sut.saveButton.tap()

        XCTAssertTrue(sut.app.staticTexts["large text"].waitForExistence(timeout: 5))
    }

    func test가장큰글자에서도_즐겨찾기와최근본탭을오갈수있다() {
        let sut = BookSearchApp.launch(contentSize: BookSearchApp.largestTextSize)

        sut.search("Clean Code")
        sut.openDetail(of: "Clean Code")
        sut.favoriteButton.tap()
        sut.goBack()

        sut.openTab("즐겨찾기")
        XCTAssertTrue(sut.row(titled: "Clean Code").waitForExistence(timeout: 5))
        sut.openTab("최근 본")
        XCTAssertTrue(sut.row(titled: "Clean Code").waitForExistence(timeout: 5))
    }
}
