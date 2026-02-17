import XCTest

@MainActor
final class ScrollPerformanceTests: XCTestCase {

    func test검색결과스크롤_기본글자() {
        self.measureScroll(contentSize: nil)
    }

    func test검색결과스크롤_가장큰글자() {
        self.measureScroll(contentSize: PerformanceApp.largestTextSize)
    }

    private func measureScroll(contentSize: String?) {
        let sut = PerformanceApp.launch(contentSize: contentSize)
        sut.search("민음사")
        XCTAssertTrue(sut.row(titled: "그리스인 조르바").waitForExistence(timeout: 5))
        let list = sut.resultsList
        XCTAssertTrue(list.exists, "검색 결과 목록 없음")

        let metrics: [any XCTMetric] = [
            XCTOSSignpostMetric.scrollingAndDecelerationMetric,
            XCTHitchMetric(application: sut.app),
        ]
        self.measure(metrics: metrics, options: .manuallyStopped()) {
            list.swipeUp(velocity: .fast)
            self.stopMeasuring()
            list.swipeDown(velocity: .fast)
            list.swipeDown(velocity: .fast)
        }
    }
}
