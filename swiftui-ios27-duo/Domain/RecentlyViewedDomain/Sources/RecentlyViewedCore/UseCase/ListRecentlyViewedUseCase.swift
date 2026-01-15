import Foundation

import DomainModels

struct ListRecentlyViewedUseCase: Sendable {
    let service: DefaultRecentlyViewedService

    func callAsFunction() async -> [ViewedBook] {
        await service.list()
    }
}
