import Foundation

import DomainModels

nonisolated struct ListFavoritesUseCase: Sendable {
    let service: DefaultFavoriteService

    func callAsFunction() async -> [Book] {
        await service.list()
    }
}
