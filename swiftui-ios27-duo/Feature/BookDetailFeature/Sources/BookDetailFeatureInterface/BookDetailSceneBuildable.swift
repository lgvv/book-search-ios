import SwiftUI

import DomainModels

nonisolated public enum BookDetailDelegateAction: Sendable, Equatable {
    case didRequestMemoEdit(Book)
}

public protocol BookDetailSceneBuildable {
    associatedtype Scene: View

    func makeScene(
        _ payload: BookDetailPayload,
        onDelegate: @escaping (BookDetailDelegateAction) -> Void
    ) -> Scene
}
