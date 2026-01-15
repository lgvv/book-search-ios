import Foundation

import DomainModels
import SharedFoundation

struct ObserveFavoritesUseCase: Sendable {
    let service: DefaultFavoriteService

    func callAsFunction() -> AsyncStream<ResourceState<[Book]>> {
        service.observe()
    }
}
