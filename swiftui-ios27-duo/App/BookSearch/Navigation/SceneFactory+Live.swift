import SwiftUI

import DomainModels
import BookDetailFeature
import BookDetailFeatureInterface
import FavoriteFeature
import FavoriteFeatureInterface
import MemoFeature
import MemoFeatureInterface
import RecentlyViewedFeature
import RecentlyViewedFeatureInterface
import SearchFeature
import SearchFeatureInterface

extension SceneFactory {
    static func live(container: ApplicationContainer) -> Self {
        Self(
            makeSearchScene: { onSelectBook in
                AnyView(container.searchSceneBuilder.makeScene { action in
                    switch action {
                    case let .didSelectBook(book):
                        onSelectBook(book)
                    }
                })
            },
            makeFavoriteScene: { onSelectBook in
                AnyView(container.favoriteSceneBuilder.makeScene { action in
                    switch action {
                    case let .didSelectBook(book):
                        onSelectBook(book)
                    }
                })
            },
            makeMemoScene: { onSelectBook in
                AnyView(container.memoSceneBuilder.makeScene { action in
                    switch action {
                    case let .didSelectBook(book):
                        onSelectBook(book)
                    }
                })
            },
            makeRecentlyViewedScene: { onSelectBook in
                AnyView(container.recentlyViewedSceneBuilder.makeScene { action in
                    switch action {
                    case let .didSelectBook(book):
                        onSelectBook(book)
                    }
                })
            },
            makeBookDetailScene: { payload, onRequestMemoEdit in
                AnyView(container.bookDetailSceneBuilder.makeScene(payload) { action in
                    switch action {
                    case let .didRequestMemoEdit(book):
                        onRequestMemoEdit(book)
                    }
                })
            },
            makeMemoEditScene: { book, onFinish in
                AnyView(container.memoEditSceneBuilder.makeScene(book: book) { action in
                    switch action {
                    case .didFinish:
                        onFinish()
                    }
                })
            }
        )
    }
}
