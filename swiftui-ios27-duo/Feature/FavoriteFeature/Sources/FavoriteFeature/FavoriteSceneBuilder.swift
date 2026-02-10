import SwiftUI

import DomainModels
import FavoriteFeatureInterface

public struct FavoriteSceneBuilder: FavoriteSceneBuildable {
    public init() {}

    public func makeScene(onDelegate: @escaping (FavoriteDelegateAction) -> Void) -> some View {
        let store = FavoriteStore()
        store.onDelegate = onDelegate
        return FavoriteView(store: store)
    }
}
