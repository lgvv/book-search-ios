import SwiftUI

import DomainModels

public enum FavoriteDelegateAction: Sendable, Equatable {
    case didSelectBook(Book)
}

@MainActor
public protocol FavoriteSceneBuildable {
    associatedtype Scene: View

    func makeScene(onDelegate: @escaping (FavoriteDelegateAction) -> Void) -> Scene
}
