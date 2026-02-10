import SwiftUI

import DomainModels
import BookUI
import CommonUI
import DesignSystem
import FavoriteCore
import NetworksInterface

@MainActor
struct TabRootScenes {
    let search: AnyView
    let favorite: AnyView
    let memo: AnyView
    let recentlyViewed: AnyView

    static func make(scenes: SceneFactory, model: AppModel) -> Self {
        Self(
            search: scenes.makeSearchScene { model.select($0, in: .search) },
            favorite: scenes.makeFavoriteScene { model.select($0, in: .favorite) },
            memo: scenes.makeMemoScene { model.select($0, in: .memo) },
            recentlyViewed: scenes.makeRecentlyViewedScene { model.select($0, in: .recentlyViewed) }
        )
    }
}

struct RootView: View {
    @Bindable var model: AppModel
    let roots: TabRootScenes
    let scenes: SceneFactory
    let favoriteClient: FavoriteClient
    let connectivity: ConnectivityClient

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    var body: some View {
        TabView(selection: self.$model.selectedTab) {
            Tab(AppTab.search.title, systemImage: AppTab.search.systemImage, value: .search, role: .search) {
                TabSplitView(tab: .search, root: self.roots.search, model: self.model, scenes: self.scenes)
            }
            Tab(AppTab.favorite.title, systemImage: AppTab.favorite.systemImage, value: .favorite) {
                TabSplitView(tab: .favorite, root: self.roots.favorite, model: self.model, scenes: self.scenes)
            }
            Tab(AppTab.memo.title, systemImage: AppTab.memo.systemImage, value: .memo) {
                TabSplitView(tab: .memo, root: self.roots.memo, model: self.model, scenes: self.scenes)
            }
            Tab(AppTab.recentlyViewed.title, systemImage: AppTab.recentlyViewed.systemImage, value: .recentlyViewed) {
                TabSplitView(tab: .recentlyViewed, root: self.roots.recentlyViewed, model: self.model, scenes: self.scenes)
            }
        }
        .tabBarMinimizeBehavior(.onScrollDown)
        .sheet(item: self.$model.deepLinkedBook) { link in
            BookDetailByISBNSheet(isbn: link.isbn, model: self.model, scenes: self.scenes)
        }
        .onOpenURL { self.model.open($0) }
        .favoriteFailureToasts(self.favoriteClient, model: self.model)
        .connectivityUpdates(self.connectivity, model: self.model)
        .onChange(of: self.horizontalSizeClass, initial: true) {
            self.model.isWideLayout = self.horizontalSizeClass == .regular
        }
    }
}

struct TabSplitView: View {
    let tab: AppTab
    let root: AnyView
    @Bindable var model: AppModel
    let scenes: SceneFactory

    @State private var columnVisibility: NavigationSplitViewVisibility = .all
    @State private var foldBoundary: CGFloat?

    private var listColumnWidth: (min: CGFloat, ideal: CGFloat, max: CGFloat) {
        if let foldBoundary { return (foldBoundary, foldBoundary, foldBoundary) }
        return (320, 380, 440)
    }

    private var navigation: ReferenceWritableKeyPath<AppModel, TabNavigation> {
        AppModel.navigationKeyPath(for: self.tab)
    }

    private var compactColumn: Binding<NavigationSplitViewColumn> {
        Binding(
            get: { self.model[keyPath: self.navigation].compactColumn == .detail ? .detail : .sidebar },
            set: { self.model[keyPath: self.navigation].compactColumn = $0 == .detail ? .detail : .list }
        )
    }

    var body: some View {
        NavigationSplitView(columnVisibility: self.$columnVisibility, preferredCompactColumn: self.compactColumn) {
            self.root
                .environment(
                    \.selectedBookID,
                    self.model.isWideLayout ? self.model[keyPath: self.navigation].selection?.isbn : nil
                )
                .navigationSplitViewColumnWidth(
                    min: self.listColumnWidth.min,
                    ideal: self.listColumnWidth.ideal,
                    max: self.listColumnWidth.max
                )
        } detail: {
            NavigationStack(path: self.$model[dynamicMember: self.navigation.appending(path: \.detailPath)]) {
                BookDetailColumn(tab: self.tab, model: self.model, scenes: self.scenes)
                    .navigationDestination(for: AppDestination.self) { destination in
                        DestinationView(destination: destination, tab: self.tab, model: self.model, scenes: self.scenes)
                    }
            }
        }
        .navigationSplitViewStyle(.balanced)
        .dsOnFoldColumnBoundaryChange { self.foldBoundary = $0 }
        .toastOverlay(self.model)
    }
}

extension View {
    func connectivityUpdates(_ client: ConnectivityClient, model: AppModel) -> some View {
        self.task {
            for await connectivity in client.updates() {
                model.connectivity = connectivity
            }
        }
    }

    func favoriteFailureToasts(_ client: FavoriteClient, model: AppModel) -> some View {
        self.task {
            for await failure in client.observeFailures() {
                model.showToast(
                    failure.desiredIsFavorite
                        ? "즐겨찾기에 추가하지 못했습니다"
                        : "즐겨찾기에서 제거하지 못했습니다"
                )
            }
        }
    }

    func toastOverlay(_ model: AppModel) -> some View {
        self.modifier(ToastOverlay(model: model))
    }
}

private struct ToastOverlay: ViewModifier {
    let model: AppModel

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        let toast = self.model.toast
        content
            .overlay(alignment: .bottom) {
                if let toast {
                    DSToast(message: toast.text)
                        .padding(.bottom, DSSpacing.s)
                        .frame(maxWidth: .infinity)
                        .dsAvoidingFold()
                        .transition(self.reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
                        .id(toast.id)
                }
            }
            .animation(DSMotion.stateChange, value: toast?.id)
    }
}
