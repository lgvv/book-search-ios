import Foundation

nonisolated struct RemoveFavoriteUseCase: Sendable {
    let service: DefaultFavoriteService

    func callAsFunction(isbn: String) async {
        await service.remove(isbn: isbn)
    }
}
