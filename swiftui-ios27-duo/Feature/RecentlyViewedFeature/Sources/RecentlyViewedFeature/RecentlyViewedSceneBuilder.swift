import SwiftUI

import DomainModels
import RecentlyViewedFeatureInterface

public struct RecentlyViewedSceneBuilder: RecentlyViewedSceneBuildable {
    public init() {}

    public func makeScene(
        onDelegate: @escaping (RecentlyViewedDelegateAction) -> Void
    ) -> some View {
        let store = RecentlyViewedStore()
        store.onDelegate = onDelegate
        return RecentlyViewedView(store: store)
    }
}
