import SwiftUI

import DomainModels

nonisolated public enum MemoEditDelegateAction: Sendable, Equatable {
    case didFinish
}

public protocol MemoEditSceneBuildable {
    associatedtype Scene: View

    func makeScene(
        book: Book,
        onDelegate: @escaping (MemoEditDelegateAction) -> Void
    ) -> Scene
}
