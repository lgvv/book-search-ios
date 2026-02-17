import XCTest

@MainActor
final class LaunchPerformanceTests: XCTestCase {

    func test실행_첫화면이반응할때까지() {
        let sut = PerformanceApp.make()

        self.measure(metrics: [XCTApplicationLaunchMetric(waitUntilResponsive: true)]) {
            sut.app.launch()
        }
    }
}
