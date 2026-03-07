import Foundation

import DomainModels

nonisolated struct ListRecentlyViewedUseCase: Sendable {
    let service: DefaultRecentlyViewedService

    func callAsFunction() async -> [ViewedBook] {
        await service.list()
    }
}
