import SwiftUI

import DomainModels

nonisolated public enum FavoriteDelegateAction: Sendable, Equatable {
    case didSelectBook(Book)
}

public protocol FavoriteSceneBuildable {
    associatedtype Scene: View

    func makeScene(onDelegate: @escaping (FavoriteDelegateAction) -> Void) -> Scene
}
