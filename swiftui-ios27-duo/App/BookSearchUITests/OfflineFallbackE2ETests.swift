import XCTest

@MainActor
final class OfflineFallbackE2ETests: XCTestCase {

    func test서버에닿지못해도_최근본에남은책은_저장본으로열고안내한다() {
        let sut = BookSearchApp.launch(bookLookupOffline: true)
        sut.search("1984")
        sut.openDetail(of: "1984")
        sut.goBack()
        sut.openTab("최근 본")
        XCTAssertTrue(sut.row(titled: "1984").waitForExistence(timeout: 5))

        self.open("booksearch://book/9788937400018", in: sut)

        XCTAssertTrue(sut.app.staticTexts["1984"].waitForExistence(timeout: 10))
        XCTAssertTrue(sut.text(containing: "기기에 저장된 정보").waitForExistence(timeout: 5), "저장본 안내가 보여야 함")
        XCTAssertTrue(sut.app.buttons["다시 불러오기"].exists)
    }

    func test서버에닿지못하고저장본도없으면_연결안내와다시시도를보여준다() {
        let sut = BookSearchApp.launch(bookLookupOffline: true)

        self.open("booksearch://book/9788937400018", in: sut)

        XCTAssertTrue(sut.text(containing: "인터넷에 연결되어 있지 않습니다").waitForExistence(timeout: 10))
        XCTAssertTrue(sut.app.buttons["다시 시도"].exists)
    }

    private func open(_ link: String, in sut: BookSearchApp) {
        XCUIDevice.shared.system.open(URL(string: link)!)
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
