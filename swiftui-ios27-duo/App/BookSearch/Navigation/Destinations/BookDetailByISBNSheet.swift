import SwiftUI

import BookCore
import BookDetailFeatureInterface
import DomainModels
import DependencyResolver
import DesignSystem
import FavoriteCore
import MemoCore
import NetworksInterface
import RecentlyViewedCore

struct BookDetailByISBNSheet: View {
    let isbn: String
    let model: AppModel
    let scenes: SceneFactory

    @State private var path: [AppDestination] = []
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack(path: self.$path) {
            BookDetailByISBNContent(isbn: self.isbn, scenes: self.scenes, connectivity: self.model.connectivity) { book in
                self.path.append(.memoEdit(book))
            }
            .navigationDestination(for: AppDestination.self) { destination in
                switch destination {
                case let .memoEdit(book):
                    MemoEditDestinationView(book: book, scenes: self.scenes) {
                        if !self.path.isEmpty { self.path.removeLast() }
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(role: .close) { self.dismiss() }
                }
            }
        }
        .toastOverlay(self.model)
        .onChange(of: self.model.isWideLayout && self.path.isEmpty) { _, canMove in
            if canMove { self.model.moveDeepLinkedBookToDetailColumn() }
        }
    }
}

struct BookDetailByISBNContent: View {
    let isbn: String
    let scenes: SceneFactory
    let connectivity: Connectivity
    let onRequestMemoEdit: (Book) -> Void

    @State private var phase: Phase = .loading
    @State private var box = SceneBox()
    @State private var isRefreshing = false

    @Resolved(BookSearchClientKey.self) private var bookSearchClient
    @Resolved(FavoriteClientKey.self) private var favoriteClient
    @Resolved(MemoClientKey.self) private var memoClient
    @Resolved(RecentlyViewedClientKey.self) private var recentlyViewedClient

    enum Phase {
        case loading
        case loaded(BookDetailPayload, BookLookup.Origin)
        case notFound
        case offline
        case failed
    }

    var body: some View {
        Group {
            switch self.phase {
            case .loading:
                GracefulProgressView()

            case let .loaded(payload, origin):
                self.scene(for: payload)
                    .safeAreaInset(edge: .top, spacing: 0) {
                        if origin == .savedCopy {
                            SavedCopyNotice(isRefreshing: self.isRefreshing) {
                                Task { await self.refreshFromServer() }
                            }
                        }
                    }

            case .notFound:
                self.failureContent(message: "책 정보를 찾을 수 없습니다.", canRetry: false)

            case .offline:
                self.failureContent(
                    message: "인터넷에 연결되어 있지 않습니다.\n연결을 확인한 뒤 다시 시도해 주세요.",
                    canRetry: true
                )

            case .failed:
                self.failureContent(
                    message: "책 정보를 불러오지 못했습니다.\n잠시 후 다시 시도해 주세요.",
                    canRetry: true
                )
            }
        }
        .task {
            guard case .loading = self.phase else { return }
            await self.load()
        }
        .onChange(of: self.connectivity) { old, new in
            guard old == .offline, new == .online else { return }
            Task { await self.refreshFromServer() }
        }
    }

    private func load() async {
        do {
            let lookup = try await self.bookSearchClient.book(self.isbn)
            guard case let .found(book, origin) = lookup else {
                self.phase = .notFound
                return
            }
            self.phase = .loaded(await self.makePayload(book), origin)
        } catch BookLookupError.offline {
            self.phase = .offline
        } catch {
            self.phase = .failed
        }
    }

    private func refreshFromServer() async {
        switch self.phase {
        case .offline, .failed:
            self.phase = .loading
            await self.load()

        case .loaded(_, .savedCopy):
            guard !self.isRefreshing else { return }
            self.isRefreshing = true
            defer { self.isRefreshing = false }
            guard
                let lookup = try? await self.bookSearchClient.book(self.isbn),
                case let .found(book, .server) = lookup
            else { return }
            let payload = await self.makePayload(book)
            self.box.view = nil
            self.phase = .loaded(payload, .server)

        case .loading, .loaded(_, .server), .notFound:
            return
        }
    }

    private func makePayload(_ book: Book) async -> BookDetailPayload {
        await BookDetailPayload.make(
            book: book,
            favoriteClient: self.favoriteClient,
            memoClient: self.memoClient,
            recentlyViewedClient: self.recentlyViewedClient
        )
    }

    private func scene(for payload: BookDetailPayload) -> AnyView {
        if let view = self.box.view { return view }
        let view = self.scenes.makeBookDetailScene(payload, self.onRequestMemoEdit)
        self.box.view = view
        return view
    }

    private func failureContent(message: String, canRetry: Bool) -> some View {
        DSOverflowScrollView {
            VStack(spacing: DSSpacing.l) {
                Text(message)
                    .dsFont(.body)
                    .foregroundStyle(DSColor.fgSubtle)
                    .multilineTextAlignment(.center)

                if canRetry {
                    Button("다시 시도") {
                        self.phase = .loading
                        Task { await self.load() }
                    }
                    .buttonStyle(.ds(.brandSolid))
                }
            }
            .padding(DSSpacing.xl)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(DSColor.bg)
    }
}

private struct SavedCopyNotice: View {
    let isRefreshing: Bool
    let onRefresh: () -> Void

    private static let message = "인터넷에 연결되어 있지 않아 기기에 저장된 정보를 보여 줍니다"

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: DSSpacing.m) {
                self.label
                Spacer(minLength: 0)
                self.refreshButton
            }
            VStack(alignment: .leading, spacing: DSSpacing.s) {
                self.label
                self.refreshButton
            }
        }
        .padding(.vertical, DSSpacing.m)
        .padding(.horizontal, DSSpacing.l)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(DSColor.bgLayer)
        .onAppear {
            AccessibilityNotification.Announcement(Self.message).post()
        }
    }

    private var label: some View {
        Label {
            Text(Self.message)
                .dsFont(.subheadline)
                .foregroundStyle(DSColor.fg)
                .fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: "wifi.slash")
                .foregroundStyle(DSColor.fgSubtle)
                .accessibilityHidden(true)
        }
    }

    private var refreshButton: some View {
        Button(self.isRefreshing ? "불러오는 중" : "다시 불러오기", action: self.onRefresh)
            .buttonStyle(.ds(.neutralWeak, size: .medium))
            .disabled(self.isRefreshing)
            .fixedSize()
    }
}
