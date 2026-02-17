import XCTest

@MainActor
struct PerformanceApp {
    static let largestTextSize = "UICTContentSizeCategoryAccessibilityXXXL"

    let app: XCUIApplication

    static func make(contentSize: String? = nil) -> PerformanceApp {
        XCUIDevice.shared.orientation = .portrait
        XCUIDevice.shared.appearance = .light

        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        if let contentSize {
            app.launchArguments += ["-UIPreferredContentSizeCategoryName", contentSize]
        }
        return PerformanceApp(app: app)
    }

    static func launch(contentSize: String? = nil) -> PerformanceApp {
        let sut = Self.make(contentSize: contentSize)
        sut.app.launch()
        return sut
    }

    var searchField: XCUIElement {
        self.app.searchFields.firstMatch
    }

    func search(_ query: String) {
        XCTAssertTrue(self.searchField.waitForExistence(timeout: 5), "검색 필드 없음")
        self.searchField.tap()
        self.searchField.typeText(query + "\n")
    }

    func clearSearch() {
        self.searchField.buttons.firstMatch.tap()
    }

    var resultsList: XCUIElement {
        self.app.collectionViews.firstMatch
    }

    func row(titled title: String) -> XCUIElement {
        self.app.descendants(matching: .any)
            .matching(NSPredicate(format: "label BEGINSWITH %@", title + ","))
            .firstMatch
    }

    var detailNavigationBar: XCUIElement {
        self.app.navigationBars["도서 상세"]
    }

    func goBack() {
        let back = self.app.buttons.matching(identifier: "BackButton").allElementsBoundByIndex
            .last { $0.isHittable }
        XCTAssertNotNil(back, "뒤로 버튼 없음")
        back?.tap()
    }
}

enum PerformanceSignpost {
    static let subsystem = "com.lgvv.booksearch"
    static let category = "Performance"
    static let bookSearch = "BookSearch"
}

extension XCTMeasureOptions {
    static func manuallyStopped(iterations: Int = 5) -> XCTMeasureOptions {
        let options = XCTMeasureOptions()
        options.invocationOptions = [.manuallyStop]
        options.iterationCount = iterations
        return options
    }
}
