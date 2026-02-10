import SwiftUI

import BookDetailFeatureInterface
import DomainModels

@MainActor
struct SceneFactory {
    var makeSearchScene: (_ onSelectBook: @escaping (Book) -> Void) -> AnyView
    var makeFavoriteScene: (_ onSelectBook: @escaping (Book) -> Void) -> AnyView
    var makeMemoScene: (_ onSelectBook: @escaping (Book) -> Void) -> AnyView
    var makeRecentlyViewedScene: (_ onSelectBook: @escaping (Book) -> Void) -> AnyView
    var makeBookDetailScene: (
        _ payload: BookDetailPayload,
        _ onRequestMemoEdit: @escaping (Book) -> Void
    ) -> AnyView
    var makeMemoEditScene: (
        _ book: Book,
        _ onFinish: @escaping () -> Void
    ) -> AnyView

    init(
        makeSearchScene: @escaping (_ onSelectBook: @escaping (Book) -> Void) -> AnyView,
        makeFavoriteScene: @escaping (_ onSelectBook: @escaping (Book) -> Void) -> AnyView,
        makeMemoScene: @escaping (_ onSelectBook: @escaping (Book) -> Void) -> AnyView,
        makeRecentlyViewedScene: @escaping (_ onSelectBook: @escaping (Book) -> Void) -> AnyView,
        makeBookDetailScene: @escaping (
            _ payload: BookDetailPayload,
            _ onRequestMemoEdit: @escaping (Book) -> Void
        ) -> AnyView,
        makeMemoEditScene: @escaping (
            _ book: Book,
            _ onFinish: @escaping () -> Void
        ) -> AnyView
    ) {
        self.makeSearchScene = makeSearchScene
        self.makeFavoriteScene = makeFavoriteScene
        self.makeMemoScene = makeMemoScene
        self.makeRecentlyViewedScene = makeRecentlyViewedScene
        self.makeBookDetailScene = makeBookDetailScene
        self.makeMemoEditScene = makeMemoEditScene
    }
}

extension SceneFactory {
    static var testValue: Self {
        Self(
            makeSearchScene: { _ in fatalError("unimplemented: SceneFactory.makeSearchScene") },
            makeFavoriteScene: { _ in fatalError("unimplemented: SceneFactory.makeFavoriteScene") },
            makeMemoScene: { _ in fatalError("unimplemented: SceneFactory.makeMemoScene") },
            makeRecentlyViewedScene: { _ in fatalError("unimplemented: SceneFactory.makeRecentlyViewedScene") },
            makeBookDetailScene: { _, _ in fatalError("unimplemented: SceneFactory.makeBookDetailScene") },
            makeMemoEditScene: { _, _ in fatalError("unimplemented: SceneFactory.makeMemoEditScene") }
        )
    }
}
