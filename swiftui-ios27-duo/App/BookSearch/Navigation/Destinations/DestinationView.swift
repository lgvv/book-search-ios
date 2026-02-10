import SwiftUI

import BookDetailFeatureInterface
import CommonUI
import DomainModels
import DependencyResolver
import FavoriteCore
import MemoCore
import RecentlyViewedCore

struct DestinationView: View {
    let destination: AppDestination
    let tab: AppTab
    let model: AppModel
    let scenes: SceneFactory

    var body: some View {
        switch self.destination {
        case let .memoEdit(book):
            MemoEditDestinationView(book: book, scenes: self.scenes) {
                self.model.pop(in: self.tab)
            }
            .detailTabBarVisibility(self.model, tab: self.tab)
        }
    }
}

struct BookDetailColumn: View {
    let tab: AppTab
    let model: AppModel
    let scenes: SceneFactory

    var body: some View {
        Group {
            if let selection = self.model[keyPath: AppModel.navigationKeyPath(for: self.tab)].selection {
                self.detail(for: selection)
                    .id(selection.id)
            } else {
                EmptyStateContent(message: "목록에서 책을 고르면\n여기에 상세 정보가 열립니다")
            }
        }
        .detailTabBarVisibility(self.model, tab: self.tab)
    }

    @ViewBuilder
    private func detail(for selection: DetailSelection) -> some View {
        switch selection.source {
        case let .book(book):
            BookDetailDestinationView(book: book, scenes: self.scenes) { book in
                self.model.push(.memoEdit(book), in: self.tab)
            }
        case let .isbn(isbn):
            BookDetailByISBNContent(isbn: isbn, scenes: self.scenes, connectivity: self.model.connectivity) { book in
                self.model.push(.memoEdit(book), in: self.tab)
            }
        }
    }
}

private extension View {
    func detailTabBarVisibility(_ model: AppModel, tab: AppTab) -> some View {
        let navigation = model[keyPath: AppModel.navigationKeyPath(for: tab)]
        let isShowingDetail = !model.isWideLayout && navigation.compactColumn == .detail && navigation.selection != nil
        return self.toolbarVisibility(isShowingDetail ? .hidden : .automatic, for: .tabBar)
    }
}

@MainActor
final class SceneBox {
    var view: AnyView?
}

struct BookDetailDestinationView: View {
    let book: Book
    let scenes: SceneFactory
    let onRequestMemoEdit: (Book) -> Void

    @State private var payload: BookDetailPayload?
    @State private var box = SceneBox()

    @Resolved(FavoriteClientKey.self) private var favoriteClient
    @Resolved(MemoClientKey.self) private var memoClient
    @Resolved(RecentlyViewedClientKey.self) private var recentlyViewedClient

    var body: some View {
        Group {
            if let payload = self.payload {
                self.scene(for: payload)
            } else {
                GracefulProgressView()
            }
        }
        .task {
            guard self.payload == nil else { return }
            self.payload = await BookDetailPayload.make(
                book: self.book,
                favoriteClient: self.favoriteClient,
                memoClient: self.memoClient,
                recentlyViewedClient: self.recentlyViewedClient
            )
        }
    }

    private func scene(for payload: BookDetailPayload) -> AnyView {
        if let view = self.box.view { return view }
        let view = self.scenes.makeBookDetailScene(payload, self.onRequestMemoEdit)
        self.box.view = view
        return view
    }
}

struct MemoEditDestinationView: View {
    let book: Book
    let scenes: SceneFactory
    let onFinish: () -> Void

    @State private var box = SceneBox()

    var body: some View {
        self.scene
    }

    private var scene: AnyView {
        if let view = self.box.view { return view }
        let view = self.scenes.makeMemoEditScene(self.book, self.onFinish)
        self.box.view = view
        return view
    }
}

struct GracefulProgressView: View {
    @State private var isVisible = false

    var body: some View {
        ProgressView()
            .controlSize(.large)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .opacity(self.isVisible ? 1 : 0)
            .accessibilityLabel("불러오는 중")
            .task {
                try? await Task.sleep(for: .seconds(0.25))
                self.isVisible = true
            }
    }
}
