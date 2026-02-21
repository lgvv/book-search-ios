import XCTest

@MainActor
final class DeepLinkE2ETests: XCTestCase {

    func test메모링크를열면_메모탭이선택된다() {
        let sut = BookSearchApp.launch()

        self.open("booksearch://memo", in: sut)

        XCTAssertTrue(sut.app.navigationBars["메모"].waitForExistence(timeout: 5))
    }

    func test책링크를열면_상세시트가열리고_닫을수있다() throws {
        let sut = BookSearchApp.launch()

        self.open("booksearch://book/9788937400018", in: sut)

        XCTAssertTrue(sut.app.staticTexts["1984"].waitForExistence(timeout: 10))
        guard sut.isShowingSheet else {
            throw XCTSkip("넓은 화면은 시트 대신 검색 탭 상세 열에 엶. SplitViewE2ETests가 확인")
        }

        sut.closeSheet()

        XCTAssertTrue(sut.waitUntil { !sut.app.staticTexts["1984"].exists })
    }

    func test책링크로연책도_최근본에기록된다() {
        let sut = BookSearchApp.launch()
        self.open("booksearch://book/9788937400018", in: sut)
        XCTAssertTrue(sut.app.staticTexts["1984"].waitForExistence(timeout: 10))
        if sut.isShowingSheet {
            sut.closeSheet()
        }

        sut.openTab("최근 본")

        XCTAssertTrue(sut.row(titled: "1984").waitForExistence(timeout: 5))
    }

    func test없는책링크를열면_안내한다() {
        let sut = BookSearchApp.launch()

        self.open("booksearch://book/9788937473135", in: sut)

        XCTAssertTrue(sut.text(containing: "책 정보를 찾을 수 없습니다").waitForExistence(timeout: 10))
    }

    private func open(_ link: String, in sut: BookSearchApp) {
        sut.app.open(URL(string: link)!)
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        for title in ["열기", "Open"] {
            let button = springboard.buttons[title]
            if button.waitForExistence(timeout: 2) {
                button.tap()
                break
            }
        }
    }
}
