import SwiftUI

import DomainModels
import BookDetailFeatureInterface

public struct BookDetailSceneBuilder: BookDetailSceneBuildable {
    public init() {}

    public func makeScene(
        _ payload: BookDetailPayload,
        onDelegate: @escaping (BookDetailDelegateAction) -> Void
    ) -> some View {
        let store = BookDetailStore(payload: payload)
        store.onDelegate = onDelegate
        return BookDetailView(store: store)
    }
}
