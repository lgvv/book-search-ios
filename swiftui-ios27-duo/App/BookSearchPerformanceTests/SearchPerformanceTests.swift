import XCTest

@MainActor
final class SearchPerformanceTests: XCTestCase {

    func test검색요청구간() {
        let sut = PerformanceApp.launch()
        let metric = XCTOSSignpostMetric(
            subsystem: PerformanceSignpost.subsystem,
            category: PerformanceSignpost.category,
            name: PerformanceSignpost.bookSearch
        )

        self.measure(metrics: [metric], options: .manuallyStopped()) {
            sut.search("민음사")
            XCTAssertTrue(sut.row(titled: "그리스인 조르바").waitForExistence(timeout: 5))
            self.stopMeasuring()
            sut.clearSearch()
        }
    }

    func test검색과페이지네이션과상세_메모리() {
        let sut = PerformanceApp.launch()

        self.measure(metrics: [XCTMemoryMetric(application: sut.app)]) {
            sut.search("민음사")
            XCTAssertTrue(sut.row(titled: "그리스인 조르바").waitForExistence(timeout: 5))

            let last = sut.row(titled: "파우스트")
            for _ in 0..<6 where !last.isHittable {
                sut.resultsList.swipeUp(velocity: .fast)
            }
            XCTAssertTrue(last.waitForExistence(timeout: 5), "다음 페이지가 오지 않음")

            last.tap()
            XCTAssertTrue(sut.detailNavigationBar.waitForExistence(timeout: 5))
            sut.goBack()
            sut.clearSearch()
        }
    }
}
