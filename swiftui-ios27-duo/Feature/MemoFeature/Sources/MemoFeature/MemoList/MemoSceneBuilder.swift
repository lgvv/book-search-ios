import SwiftUI

import DomainModels
import MemoFeatureInterface

public struct MemoSceneBuilder: MemoSceneBuildable {
    public init() {}

    public func makeScene(onDelegate: @escaping (MemoDelegateAction) -> Void) -> some View {
        let store = MemoStore()
        store.onDelegate = onDelegate
        return MemoListView(store: store)
    }
}
