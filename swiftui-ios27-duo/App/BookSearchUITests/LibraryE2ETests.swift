import XCTest

@MainActor
final class LibraryE2ETests: XCTestCase {

    func test상세에서즐겨찾기하면_즐겨찾기탭에나타나고_스와이프로제거된다() {
        let sut = BookSearchApp.launch()
        sut.search("Clean Code")
        sut.openDetail(of: "Clean Code")

        XCTAssertEqual(sut.favoriteButton.value as? String, "해제됨")
        sut.favoriteButton.tap()

        XCTAssertEqual(sut.favoriteButton.value as? String, "설정됨")
        sut.goBack()
        sut.openTab("즐겨찾기")
        let row = sut.row(titled: "Clean Code")
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        XCTAssertTrue(row.label.contains("즐겨찾기됨"), "행 문장에 즐겨찾기 상태가 들어가야 함")

        row.swipeLeft()
        sut.app.buttons["제거"].tap()

        XCTAssertTrue(sut.text(containing: "즐겨찾기를 추가해").waitForExistence(timeout: 5))
    }

    func test상세에서바꾼즐겨찾기는_검색결과행에도반영된다() {
        let sut = BookSearchApp.launch()
        sut.search("1984")
        sut.openDetail(of: "1984")

        sut.favoriteButton.tap()
        sut.goBack()

        XCTAssertTrue(sut.waitUntil { sut.row(titled: "1984").label.contains("즐겨찾기됨") })

        sut.openDetail(of: "1984")
        sut.favoriteButton.tap()
        sut.goBack()

        XCTAssertTrue(sut.waitUntil { !sut.row(titled: "1984").label.contains("즐겨찾기됨") })
    }

    func test메모를작성하면_상세와메모탭에반영된다() {
        let sut = BookSearchApp.launch()
        sut.search("1984")
        sut.openDetail(of: "1984")

        sut.openMemoEditor(buttonTitle: "메모 작성")
        sut.replaceMemo(with: "E2E memo")
        sut.saveButton.tap()

        XCTAssertTrue(sut.detailNavigationBar.waitForExistence(timeout: 5), "저장 후 상세로 돌아와야 함")
        XCTAssertTrue(sut.app.staticTexts["E2E memo"].waitForExistence(timeout: 5))
        XCTAssertTrue(sut.app.buttons["메모 수정"].exists)

        sut.goBack()
        sut.openTab("메모")
        let row = sut.row(titled: "1984")
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        XCTAssertTrue(row.label.contains("메모 있음"))
    }

    func test메모를수정하면_기존글을불러와고친내용으로바뀐다() {
        let sut = BookSearchApp.launch()
        sut.search("1984")
        sut.openDetail(of: "1984")
        sut.openMemoEditor(buttonTitle: "메모 작성")
        sut.replaceMemo(with: "first")
        sut.saveButton.tap()
        XCTAssertTrue(sut.app.staticTexts["first"].waitForExistence(timeout: 5))

        sut.openMemoEditor(buttonTitle: "메모 수정")

        XCTAssertEqual(sut.memoEditor.value as? String, "first", "저장된 메모를 불러와야 함")

        sut.replaceMemo(with: "second")
        sut.saveButton.tap()

        XCTAssertTrue(sut.app.staticTexts["second"].waitForExistence(timeout: 5))
        XCTAssertFalse(sut.app.staticTexts["first"].exists)
    }

    func test메모를모두지우고저장하면_메모가삭제된다() {
        let sut = BookSearchApp.launch()
        sut.search("1984")
        sut.openDetail(of: "1984")
        sut.openMemoEditor(buttonTitle: "메모 작성")
        sut.replaceMemo(with: "to delete")
        sut.saveButton.tap()
        XCTAssertTrue(sut.app.staticTexts["to delete"].waitForExistence(timeout: 5))

        sut.openMemoEditor(buttonTitle: "메모 수정")
        sut.replaceMemo(with: "")
        sut.saveButton.tap()

        XCTAssertTrue(sut.text(containing: "작성된 메모가 없습니다").waitForExistence(timeout: 5))
        XCTAssertTrue(sut.app.buttons["메모 작성"].exists)
        sut.goBack()
        sut.openTab("메모")
        XCTAssertTrue(sut.text(containing: "첫 메모를 남겨").waitForExistence(timeout: 5))
    }

    func test메모탭에서책을누르면_상세가열린다() {
        let sut = BookSearchApp.launch()
        sut.search("Refactoring")
        sut.openDetail(of: "Refactoring")
        sut.openMemoEditor(buttonTitle: "메모 작성")
        sut.replaceMemo(with: "from memo tab")
        sut.saveButton.tap()
        XCTAssertTrue(sut.detailNavigationBar.waitForExistence(timeout: 5))
        sut.goBack()

        sut.openTab("메모")
        sut.openDetail(of: "Refactoring")

        XCTAssertTrue(sut.app.staticTexts["from memo tab"].exists)
    }

    func test상세를열면_최근본에기록되고_전체지우기는확인후비운다() {
        let sut = BookSearchApp.launch()
        sut.search("Refactoring")
        sut.openDetail(of: "Refactoring")
        sut.goBack()

        sut.openTab("최근 본")

        XCTAssertTrue(sut.row(titled: "Refactoring").waitForExistence(timeout: 5))

        sut.barButton("전체 지우기").tap()
        let alert = sut.app.alerts["최근 본 기록을 지울까요?"]
        XCTAssertTrue(alert.waitForExistence(timeout: 5), "되돌릴 수 없는 조작이라 확인을 받아야 함")
        alert.buttons["전체 지우기"].tap()

        XCTAssertTrue(sut.text(containing: "최근 본 목록에 쌓입니다").waitForExistence(timeout: 5))
    }

    func test최근본은_최근순으로쌓이고_항목하나만지울수있다() {
        let sut = BookSearchApp.launch()
        sut.search("1984")
        sut.openDetail(of: "1984")
        sut.goBack()
        sut.clearSearch()
        sut.search("Clean Code")
        sut.openDetail(of: "Clean Code")
        sut.goBack()

        sut.openTab("최근 본")
        let latest = sut.row(titled: "Clean Code")
        let earlier = sut.row(titled: "1984")
        XCTAssertTrue(latest.waitForExistence(timeout: 5))
        XCTAssertTrue(earlier.waitForExistence(timeout: 5))

        XCTAssertLessThan(latest.frame.minY, earlier.frame.minY, "나중에 본 책이 위에 있어야 함")

        latest.swipeLeft()
        sut.app.buttons["삭제"].tap()

        XCTAssertTrue(sut.waitUntil { !latest.exists })
        XCTAssertTrue(earlier.exists, "다른 항목은 남아야 함")
    }

    func test실행마다_빈서재에서시작한다() {
        let sut = BookSearchApp.launch()

        sut.openTab("메모")
        XCTAssertTrue(sut.text(containing: "첫 메모를 남겨").waitForExistence(timeout: 5))
        sut.openTab("즐겨찾기")
        XCTAssertTrue(sut.text(containing: "즐겨찾기를 추가해").waitForExistence(timeout: 5))
        sut.openTab("최근 본")
        XCTAssertTrue(sut.text(containing: "최근 본 목록에 쌓입니다").waitForExistence(timeout: 5))
    }
}
