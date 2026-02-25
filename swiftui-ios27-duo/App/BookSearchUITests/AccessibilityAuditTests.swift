import XCTest

@MainActor
final class AccessibilityAuditTests: XCTestCase {

    func test기본글자크기_전체화면감사() throws {
        try self.auditAllScreens(BookSearchApp.launch())
    }

    func test가장큰글자크기_전체화면감사() throws {
        try self.auditAllScreens(BookSearchApp.launch(contentSize: BookSearchApp.largestTextSize))
    }

    func test다크모드_전체화면감사() throws {
        try self.auditAllScreens(BookSearchApp.launch(appearance: .dark))
    }

    func test가로화면과가장큰글자_주요화면감사() throws {
        self.addTeardownBlock { @MainActor in XCUIDevice.shared.orientation = .portrait }

        let sut = BookSearchApp.launch(contentSize: BookSearchApp.largestTextSize)
        sut.search("1984")
        XCTAssertTrue(sut.row(titled: "1984").waitForExistence(timeout: 5))
        XCUIDevice.shared.orientation = .landscapeLeft
        try self.audit(sut, screen: "가로 검색 결과")

        sut.openDetail(of: "1984")
        try self.audit(sut, screen: "가로 상세")
        sut.favoriteButton.tap()

        sut.openMemoEditor(buttonTitle: "메모 작성")
        try self.audit(sut, screen: "가로 메모 편집")
        sut.replaceMemo(with: "landscape")
        sut.saveButton.tap()
        XCTAssertTrue(sut.app.staticTexts["landscape"].waitForExistence(timeout: 5))
        sut.goBack()

        for tab in ["즐겨찾기", "메모", "최근 본"] {
            sut.openTab(tab)
            XCTAssertTrue(sut.row(titled: "1984").waitForExistence(timeout: 5))
            try self.audit(sut, screen: "가로 \(tab) 목록")
        }
    }

    private func auditAllScreens(_ sut: BookSearchApp) throws {

        sut.search("1984")
        XCTAssertTrue(sut.row(titled: "1984").waitForExistence(timeout: 5))
        try self.audit(sut, screen: "검색 결과")

        sut.openDetail(of: "1984")
        try self.audit(sut, screen: "상세")
        sut.favoriteButton.tap()

        sut.openMemoEditor(buttonTitle: "메모 작성")
        try self.audit(sut, screen: "메모 편집")
        sut.replaceMemo(with: "audit")
        sut.saveButton.tap()
        XCTAssertTrue(sut.app.staticTexts["audit"].waitForExistence(timeout: 5))
        try self.audit(sut, screen: "메모가 있는 상세")
        sut.goBack()

        sut.openTab("즐겨찾기")
        XCTAssertTrue(sut.row(titled: "1984").waitForExistence(timeout: 5))
        try self.audit(sut, screen: "즐겨찾기 목록")
        sut.openTab("메모")
        XCTAssertTrue(sut.row(titled: "1984").waitForExistence(timeout: 5))
        try self.audit(sut, screen: "메모 목록")
        sut.openTab("최근 본")
        XCTAssertTrue(sut.row(titled: "1984").waitForExistence(timeout: 5))
        try self.audit(sut, screen: "최근 본 목록")

        sut.barButton("전체 지우기").tap()
        let alert = sut.app.alerts["최근 본 기록을 지울까요?"]
        XCTAssertTrue(alert.waitForExistence(timeout: 5))
        try self.audit(sut, screen: "전체 지우기 확인")
        alert.buttons["전체 지우기"].tap()
        XCTAssertTrue(sut.text(containing: "최근 본 목록에 쌓입니다").waitForExistence(timeout: 5))
        try self.audit(sut, screen: "빈 최근 본")

        sut.openTab("검색")
        sut.clearSearch()
        XCTAssertTrue(sut.app.buttons["1984"].waitForExistence(timeout: 5))
        try self.audit(sut, screen: "최근 검색어")
        sut.search("zzqx")
        XCTAssertTrue(sut.text(containing: "검색 결과가 없습니다").waitForExistence(timeout: 5))
        try self.audit(sut, screen: "검색 결과 없음")

        sut.app.open(URL(string: "booksearch://book/9788937400018")!)
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        for title in ["열기", "Open"] where springboard.buttons[title].waitForExistence(timeout: 2) {
            springboard.buttons[title].tap()
            break
        }
        XCTAssertTrue(sut.app.staticTexts["1984"].waitForExistence(timeout: 10))
        try self.audit(sut, screen: "딥링크 상세 시트")
    }

    private func audit(_ sut: BookSearchApp, screen: String) throws {
        try XCTContext.runActivity(named: "\(screen) 감사") { activity in
            var reported: [String] = []
            defer {
                if !reported.isEmpty {
                    let attachment = XCTAttachment(string: reported.joined(separator: "\n"))
                    attachment.name = "\(screen) 감사 이슈"
                    attachment.lifetime = .keepAlways
                    activity.add(attachment)
                }
            }
            let handler: (XCUIAccessibilityAuditIssue) -> Bool = { issue in
                if issue.detailedDescription.contains("TUIPredictionViewCell") {
                    return true
                }
                if issue.auditType == .hitRegion,
                   issue.detailedDescription.contains("_UITextFieldClearButton") {
                    return true
                }
                if issue.auditType == .textClipped,
                   issue.detailedDescription.contains("UISearchBarTextField") {
                    return true
                }
                if issue.auditType == .dynamicType, issue.element == nil,
                   issue.detailedDescription.contains("UILabel") {
                    return true
                }
                if issue.auditType == .dynamicType || issue.auditType == .contrast,
                   let element = issue.element,
                   self.isInNavigationBar(element, of: sut.app) {
                    return true
                }
                if issue.auditType == .contrast,
                   let element = issue.element,
                   !self.isFullyVisible(element, in: sut.app) {
                    return true
                }
                let alert = sut.app.alerts.firstMatch
                if issue.auditType == .dynamicType, alert.exists {
                    guard let element = issue.element else { return true }
                    if alert.frame.contains(element.frame) { return true }
                }
                reported.append(Self.describe(issue))
                return false
            }
            do {
                try sut.app.performAccessibilityAudit(handler)
            } catch let error as NSError where error.domain == "com.apple.xcode.xctest.accessibilityAudit" && error.code == -56 {
                reported.removeAll()
                try sut.app.performAccessibilityAudit(handler)
            }
        }
    }

    private static func describe(_ issue: XCUIAccessibilityAuditIssue) -> String {
        let element = issue.element.map { "\($0.elementType) \"\($0.label)\" \($0.frame)" } ?? "요소 없음"
        return "\(issue.compactDescription) | \(element) | \(issue.detailedDescription)"
    }

    private func isFullyVisible(_ element: XCUIElement, in app: XCUIApplication) -> Bool {
        var visible = app.windows.firstMatch.frame
        let bar = app.navigationBars.firstMatch
        if bar.exists {
            let top = bar.frame.maxY
            visible = CGRect(x: visible.minX, y: top, width: visible.width, height: visible.maxY - top)
        }
        let keyboard = app.keyboards.firstMatch
        if keyboard.exists {
            visible.size.height = max(0, keyboard.frame.minY - visible.minY)
        }
        return visible.contains(element.frame)
    }

    private func isInNavigationBar(_ element: XCUIElement, of app: XCUIApplication) -> Bool {
        let bar = app.navigationBars.firstMatch
        if bar.exists, bar.frame.contains(element.frame) { return true }
        guard !element.label.isEmpty else { return false }
        let containers = [bar, app.toolbars.firstMatch].filter(\.exists)
        return containers.contains { container in
            container.descendants(matching: .any)
                .matching(NSPredicate(format: "label == %@", element.label))
                .allElementsBoundByIndex
                .contains { $0.frame.intersects(element.frame) }
        }
    }
}
