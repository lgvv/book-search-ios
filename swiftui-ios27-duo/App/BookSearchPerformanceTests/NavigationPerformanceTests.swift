import XCTest

@MainActor
final class NavigationPerformanceTests: XCTestCase {

    func test검색결과에서상세로전환() {
        let sut = PerformanceApp.launch()
        sut.search("1984")
        let row = sut.row(titled: "1984")
        XCTAssertTrue(row.waitForExistence(timeout: 5))

        let metrics: [any XCTMetric] = [
            XCTOSSignpostMetric.navigationTransitionMetric,
            XCTHitchMetric(application: sut.app),
        ]
        self.measure(metrics: metrics, options: .manuallyStopped()) {
            row.tap()
            XCTAssertTrue(sut.detailNavigationBar.waitForExistence(timeout: 5), "상세 화면이 열리지 않음")
            self.stopMeasuring()
            sut.goBack()
            XCTAssertTrue(row.waitForExistence(timeout: 5))
        }
    }
}
