import Foundation

import DomainModels

struct ListFavoritesUseCase: Sendable {
    let service: DefaultFavoriteService

    func callAsFunction() async -> [Book] {
        await service.list()
    }
}
