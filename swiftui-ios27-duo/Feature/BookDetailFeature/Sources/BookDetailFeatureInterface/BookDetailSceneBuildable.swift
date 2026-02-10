import SwiftUI

import DomainModels

public enum BookDetailDelegateAction: Sendable, Equatable {
    case didRequestMemoEdit(Book)
}

@MainActor
public protocol BookDetailSceneBuildable {
    associatedtype Scene: View

    func makeScene(
        _ payload: BookDetailPayload,
        onDelegate: @escaping (BookDetailDelegateAction) -> Void
    ) -> Scene
}
