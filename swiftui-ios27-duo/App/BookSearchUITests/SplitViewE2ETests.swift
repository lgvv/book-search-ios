import XCTest

@MainActor
final class SplitViewE2ETests: XCTestCase {

    private func launchWide(failWrites: Bool = false) throws -> BookSearchApp {
        let sut = BookSearchApp.launch(failWrites: failWrites)
        sut.search("민음사")
        let first = sut.row(titled: "그리스인 조르바")
        XCTAssertTrue(first.waitForExistence(timeout: 5))
        first.tap()
        XCTAssertTrue(sut.detailNavigationBar.waitForExistence(timeout: 5), "상세가 열려야 함")
        guard sut.isShowingListBesideDetail else {
            throw XCTSkip("좁은 화면이라 두 열이 한 열로 접혀 있음")
        }
        return sut
    }

    func test책을고르면_목록옆에상세가열리고_고른행이선택됨으로표시된다() throws {
        let sut = try self.launchWide()

        XCTAssertTrue(sut.app.staticTexts["그리스인 조르바"].exists, "상세 열에 고른 책")
        XCTAssertTrue(sut.row(titled: "그리스인 조르바").isSelected, "VoiceOver에 선택됨으로 알려야 함")
        XCTAssertFalse(sut.row(titled: "82년생 김지영").isSelected)
    }

    func test다른책을고르면_목록을떠나지않고상세가바뀐다() throws {
        let sut = try self.launchWide()

        sut.row(titled: "82년생 김지영").tap()

        XCTAssertTrue(sut.waitUntil { sut.row(titled: "82년생 김지영").isSelected })
        XCTAssertFalse(sut.row(titled: "그리스인 조르바").isSelected)
        XCTAssertTrue(sut.isShowingListBesideDetail, "목록이 계속 보여야 함")
        XCTAssertTrue(sut.text(containing: "조남주").waitForExistence(timeout: 5), "상세 열이 새 책으로 바뀌어야 함")
    }

    func test고른책이없는탭의상세열은_안내를보여준다() throws {
        let sut = try self.launchWide()

        sut.openTab("즐겨찾기")

        XCTAssertTrue(sut.text(containing: "목록에서 책을 고르면").waitForExistence(timeout: 5))
    }

    func test메모를저장하면_상세열로돌아오고_목록은그대로다() throws {
        let sut = try self.launchWide()

        sut.openMemoEditor(buttonTitle: "메모 작성")
        sut.replaceMemo(with: "두 열")
        sut.saveButton.tap()

        XCTAssertTrue(sut.app.staticTexts["두 열"].waitForExistence(timeout: 5), "상세 열에 저장한 메모")
        XCTAssertTrue(sut.isShowingListBesideDetail)
    }

    func test넓은화면의책링크는_시트대신검색탭상세열에열린다() throws {
        let sut = try self.launchWide()
        sut.openTab("메모")

        sut.app.open(URL(string: "booksearch://book/9788937400018")!)
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        for title in ["열기", "Open"] where springboard.buttons[title].waitForExistence(timeout: 2) {
            springboard.buttons[title].tap()
            break
        }

        XCTAssertTrue(sut.app.staticTexts["1984"].waitForExistence(timeout: 10), "검색 탭 상세 열에 링크의 책")
        XCTAssertTrue(sut.isShowingListBesideDetail, "시트로 덮지 않고 목록 옆에 열려야 함")
        let close = sut.app.buttons.matching(NSPredicate(format: "label IN %@", ["닫기", "Close"])).firstMatch
        XCTAssertFalse(close.exists, "시트의 닫기 버튼이 없어야 함")
    }
}
