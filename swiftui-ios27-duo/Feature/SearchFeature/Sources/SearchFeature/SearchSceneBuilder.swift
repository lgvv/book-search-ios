import SwiftUI

import DomainModels
import SearchFeatureInterface

public struct SearchSceneBuilder: SearchSceneBuildable {
    public init() {}

    public func makeScene(onDelegate: @escaping (SearchDelegateAction) -> Void) -> some View {
        let store = SearchStore()
        store.onDelegate = onDelegate
        return SearchView(store: store)
    }
}
