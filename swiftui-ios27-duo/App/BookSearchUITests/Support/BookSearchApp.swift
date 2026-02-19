import XCTest

@MainActor
struct BookSearchApp {
    static let largestTextSize = "UICTContentSizeCategoryAccessibilityXXXL"

    let app: XCUIApplication

    static func launch(
        contentSize: String? = nil,
        failWrites: Bool = false,
        bookLookupOffline: Bool = false,
        orientation: UIDeviceOrientation = .portrait,
        appearance: XCUIDevice.Appearance = .light
    ) -> BookSearchApp {
        XCUIDevice.shared.orientation = orientation
        XCUIDevice.shared.appearance = appearance

        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        if failWrites {
            app.launchArguments.append("-uiTestingFailWrites")
        }
        if bookLookupOffline {
            app.launchArguments.append("-uiTestingBookLookupOffline")
        }
        if let contentSize {
            app.launchArguments += ["-UIPreferredContentSizeCategoryName", contentSize]
        }
        app.launch()
        return BookSearchApp(app: app)
    }

    func tab(_ title: String) -> XCUIElement {
        let inTabBar = self.app.tabBars.buttons[title]
        if inTabBar.exists { return inTabBar }
        return self.app.buttons
            .matching(NSPredicate(
                format: "label == %@ AND NOT (identifier IN %@)",
                title, ["Return", "detail.favorite"]
            ))
            .firstMatch
    }

    func openTab(_ title: String) {
        let tab = self.tab(title)
        XCTAssertTrue(tab.waitForExistence(timeout: 5), "\(title) 탭 없음")
        if !tab.isHittable, self.app.keyboards.count > 0 {
            XCTFail("키보드가 \(title) 탭을 덮고 있음. iPhone Duo 시뮬레이터의 키보드 잔류일 수 있음")
        }
        tab.tap()
    }

    func barButton(_ label: String) -> XCUIElement {
        self.app.buttons
            .matching(NSPredicate(format: "label == %@ AND identifier != %@", label, "Return"))
            .firstMatch
    }

    var searchField: XCUIElement {
        self.app.searchFields.firstMatch
    }

    func search(_ query: String) {
        if !self.searchField.waitForExistence(timeout: 2) {
            self.tab("검색").tap()
        }
        XCTAssertTrue(self.searchField.waitForExistence(timeout: 5), "검색 필드 없음")
        self.searchField.tap()
        self.searchField.typeText(query + "\n")
    }

    func clearSearch() {
        self.searchField.buttons.firstMatch.tap()
    }

    var list: XCUIElement {
        self.app.collectionViews.firstMatch
    }

    func row(titled title: String) -> XCUIElement {
        self.app.descendants(matching: .any)
            .matching(NSPredicate(format: "label BEGINSWITH %@", title + ","))
            .firstMatch
    }

    func tapHeart(inRowTitled title: String) {
        let row = self.row(titled: title)
        XCTAssertTrue(row.waitForExistence(timeout: 5), "\(title) 행 없음")
        let heart = row.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "heart")).firstMatch
        XCTAssertTrue(heart.exists, "\(title) 행에 하트 없음")
        heart.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
    }

    func text(containing fragment: String) -> XCUIElement {
        self.app.staticTexts
            .matching(NSPredicate(format: "label CONTAINS %@", fragment))
            .firstMatch
    }

    func waitUntil(timeout: TimeInterval = 5, _ condition: @escaping () -> Bool) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if condition() { return true }
            RunLoop.current.run(until: Date().addingTimeInterval(0.2))
        }
        return condition()
    }

    var detailNavigationBar: XCUIElement {
        self.app.navigationBars["도서 상세"]
    }

    var favoriteButton: XCUIElement {
        self.app.buttons["detail.favorite"]
    }

    func openDetail(of title: String) {
        let row = self.row(titled: title)
        XCTAssertTrue(row.waitForExistence(timeout: 5), "\(title) 행 없음")
        _ = row.wait(for: \.isHittable, toEqual: true, timeout: 5)
        row.tap()
        if !self.detailNavigationBar.waitForExistence(timeout: 3), row.exists {
            row.tap()
        }
        XCTAssertTrue(self.detailNavigationBar.waitForExistence(timeout: 5), "상세 화면이 열리지 않음")
    }

    func goBack() {
        let back = self.app.buttons.matching(identifier: "BackButton").allElementsBoundByIndex
            .last { $0.isHittable }
        if let back {
            back.tap()
            return
        }
        XCTAssertTrue(self.isShowingListBesideDetail, "뒤로 버튼 없음")
    }

    var isShowingListBesideDetail: Bool {
        self.detailNavigationBar.exists && self.list.exists && self.list.isHittable
    }

    private var sheetCloseButton: XCUIElement {
        self.app.buttons
            .matching(NSPredicate(format: "label IN %@", ["닫기", "Close"]))
            .firstMatch
    }

    var isShowingSheet: Bool {
        self.sheetCloseButton.waitForExistence(timeout: 2)
    }

    func closeSheet() {
        let close = self.sheetCloseButton
        XCTAssertTrue(close.waitForExistence(timeout: 5), "시트 닫기 버튼 없음")
        close.tap()
    }

    var memoEditor: XCUIElement {
        self.app.textViews["메모 내용"]
    }

    var saveButton: XCUIElement {
        self.barButton("저장")
    }

    func openMemoEditor(buttonTitle: String) {
        self.app.buttons[buttonTitle].tap()
        XCTAssertTrue(self.memoEditor.waitForExistence(timeout: 5), "메모 입력창이 레이블로 노출돼야 함")
        XCTAssertTrue(self.saveButton.wait(for: \.isEnabled, toEqual: true, timeout: 5), "불러온 뒤 저장이 열려야 함")
    }

    func replaceMemo(with text: String) {
        self.memoEditor.tap()
        let current = self.memoEditor.value as? String ?? ""
        if !current.isEmpty {
            self.memoEditor.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: current.count))
        }
        if !text.isEmpty {
            self.memoEditor.typeText(text)
        }
    }
}
