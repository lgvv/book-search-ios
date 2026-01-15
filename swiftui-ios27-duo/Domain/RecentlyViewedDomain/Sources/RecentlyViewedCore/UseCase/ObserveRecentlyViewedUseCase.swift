import Foundation

import DomainModels
import SharedFoundation

struct ObserveRecentlyViewedUseCase: Sendable {
    let service: DefaultRecentlyViewedService

    func callAsFunction() -> AsyncStream<ResourceState<[ViewedBook]>> {
        service.observe()
    }
}
