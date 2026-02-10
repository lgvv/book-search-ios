import SwiftUI

import DomainModels

public enum MemoEditDelegateAction: Sendable, Equatable {
    case didFinish
}

@MainActor
public protocol MemoEditSceneBuildable {
    associatedtype Scene: View

    func makeScene(
        book: Book,
        onDelegate: @escaping (MemoEditDelegateAction) -> Void
    ) -> Scene
}
