import SwiftUI

import DomainModels
import MemoFeatureInterface

public struct MemoEditSceneBuilder: MemoEditSceneBuildable {
    public init() {}

    public func makeScene(
        book: Book,
        onDelegate: @escaping (MemoEditDelegateAction) -> Void
    ) -> some View {
        let store = MemoEditStore(book: book)
        store.onDelegate = onDelegate
        return MemoEditView(store: store)
    }
}
