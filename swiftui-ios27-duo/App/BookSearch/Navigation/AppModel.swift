import Foundation
import Observation

import DomainModels
import DiagnosticsInterface
import NetworksInterface

enum AppDestination: Hashable {
    case memoEdit(Book)
}

struct DetailSelection: Hashable, Identifiable {
    enum Source: Hashable {
        case book(Book)
        case isbn(String)
    }

    let id: UUID
    let source: Source

    var isbn: String {
        switch self.source {
        case let .book(book): book.isbn
        case let .isbn(isbn): isbn
        }
    }
}

struct TabNavigation: Equatable {
    enum CompactColumn: Equatable {
        case list
        case detail
    }

    var selection: DetailSelection?
    var detailPath: [AppDestination] = []
    var compactColumn: CompactColumn = .list
}

@MainActor
@Observable
final class AppModel {
    var selectedTab: AppTab = .search

    var search = TabNavigation()
    var favorite = TabNavigation()
    var memo = TabNavigation()
    var recentlyViewed = TabNavigation()

    var isWideLayout = false

    var connectivity: Connectivity = .unknown

    var deepLinkedBook: DeepLinkedBook?

    private(set) var toast: ToastMessage?

    @ObservationIgnored private let parser: DeepLinkParser
    @ObservationIgnored private var toastDismiss: Task<Void, Never>?
    @ObservationIgnored private let log = Log.category("navigation")

    init(universalLinkHosts: Set<String>) {
        self.parser = .standard(universalLinkHosts: universalLinkHosts)
    }

    struct DeepLinkedBook: Identifiable, Equatable {
        let isbn: String
        var id: String { self.isbn }
    }

    struct ToastMessage: Equatable {
        let id: UUID
        let text: String
    }

    static func navigationKeyPath(for tab: AppTab) -> ReferenceWritableKeyPath<AppModel, TabNavigation> {
        switch tab {
        case .search: \.search
        case .favorite: \.favorite
        case .memo: \.memo
        case .recentlyViewed: \.recentlyViewed
        }
    }

    func select(_ book: Book, in tab: AppTab) {
        self.open(.book(book), in: tab)
    }

    func push(_ destination: AppDestination, in tab: AppTab) {
        self[keyPath: Self.navigationKeyPath(for: tab)].detailPath.append(destination)
    }

    func pop(in tab: AppTab) {
        let keyPath = Self.navigationKeyPath(for: tab)
        guard !self[keyPath: keyPath].detailPath.isEmpty else { return }
        self[keyPath: keyPath].detailPath.removeLast()
    }

    private func open(_ source: DetailSelection.Source, in tab: AppTab) {
        let keyPath = Self.navigationKeyPath(for: tab)
        self[keyPath: keyPath].selection = DetailSelection(id: UUID(), source: source)
        self[keyPath: keyPath].detailPath = []
        self[keyPath: keyPath].compactColumn = .detail
    }

    func open(_ url: URL) {
        switch self.parser.parse(url) {
        case let .book(isbn):
            if self.isWideLayout {
                self.log.debug("딥링크: 검색 탭 상세 열")
                self.openInSearchDetailColumn(isbn: isbn)
            } else {
                self.log.debug("딥링크: 도서 상세 모달")
                self.deepLinkedBook = DeepLinkedBook(isbn: isbn)
            }

        case .memoList:
            self.log.debug("딥링크: 메모 탭")
            self.deepLinkedBook = nil
            self.selectedTab = .memo

        case nil:
            self.log.warning(
                "미지원 딥링크: \(url.scheme ?? "-", privacy: .public)://\(url.host ?? "-", privacy: .public)"
            )
        }
    }

    func moveDeepLinkedBookToDetailColumn() {
        guard self.isWideLayout, let link = self.deepLinkedBook else { return }
        self.log.debug("딥링크: 시트에서 검색 탭 상세 열로 이동")
        self.openInSearchDetailColumn(isbn: link.isbn)
    }

    private func openInSearchDetailColumn(isbn: String) {
        self.deepLinkedBook = nil
        self.selectedTab = .search
        self.open(.isbn(isbn), in: .search)
    }

    func showToast(_ text: String) {
        self.toastDismiss?.cancel()
        self.toast = ToastMessage(id: UUID(), text: text)
        self.toastDismiss = Task { [weak self] in
            try? await Task.sleep(for: .seconds(2.4))
            guard !Task.isCancelled else { return }
            self?.toast = nil
        }
    }
}
