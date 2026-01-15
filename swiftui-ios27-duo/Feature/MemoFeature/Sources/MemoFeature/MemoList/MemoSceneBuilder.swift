import SwiftUI
import UIKit

import DomainModels
import MemoFeatureInterface

public struct MemoSceneBuilder: MemoSceneBuildable {
    public init() {}

    public func makeScene(onDelegate: @escaping (MemoDelegateAction) -> Void) -> UIViewController {
        let store = MemoStore()
        store.onDelegate = onDelegate
        return UIHostingController(rootView: MemoListView(store: store))
    }
}
