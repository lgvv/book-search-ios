import Foundation

import DomainModels
import SharedFoundation

nonisolated struct ObserveFavoritesUseCase: Sendable {
    let service: DefaultFavoriteService

    func callAsFunction() -> AsyncStream<ResourceState<[Book]>> {
        service.observe()
    }
}
