import SwiftUI

import DomainModels
import BookUI
import CommonUI
import DesignSystem
import ImageUI

struct SearchView: View {
    let store: SearchStore

    @State private var queryText = ""
    @FocusState private var isSearchFocused: Bool

    var body: some View {
        self.content
            .dsReadableWidth()
            .background(DSColor.bg)
            .navigationTitle("검색")
            .searchable(text: self.$queryText, prompt: "책 제목 검색")
            .searchFocused(self.$isSearchFocused)
            .autocorrectionDisabled()
            .onChange(of: self.queryText) {
                self.store.send(.queryChanged(self.queryText))
            }
            .onSubmit(of: .search) {
                self.submit(self.queryText)
            }
            .onAppear {
                self.store.send(.start)
            }
            .onChange(of: self.store.state.resultsQuery) {
                guard !self.store.state.resultsQuery.isEmpty else { return }
                let count = self.store.state.totalCount
                AccessibilityNotification.Announcement(
                    count == 0 ? "검색 결과가 없습니다" : "검색 결과 \(count)건"
                ).post()
            }
    }

    private func submit(_ term: String) {
        self.isSearchFocused = false
        self.store.send(.submitQuery(term))
    }

    @ViewBuilder
    private var content: some View {
        if self.store.state.isShowingRecents {
            RecentTermsList(store: self.store) { term in
                self.queryText = term
                self.submit(term)
            }
        } else {
            SearchResultsList(store: self.store)
        }
    }
}

private struct RecentTermsList: View {
    let store: SearchStore
    let onSelect: (String) -> Void

    var body: some View {
        List {
            ForEach(self.store.state.recentTerms, id: \.self) { term in
                Button {
                    self.onSelect(term)
                } label: {
                    HStack(spacing: DSSpacing.m) {
                        Image(systemName: "clock")
                            .accessibilityHidden(true)
                        Text(term)
                    }
                    .dsFont(.body)
                    .foregroundStyle(DSColor.fg)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .swipeActions(edge: .trailing) {
                    Button("삭제", role: .destructive) {
                        self.store.send(.removeRecentTerm(term))
                    }
                }
                .accessibilityActions {
                    Button("삭제") {
                        self.store.send(.removeRecentTerm(term))
                    }
                }
                .listRowBackground(DSColor.bg)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .scrollDismissesKeyboard(.immediately)
    }
}

private struct SearchResultsList: View {
    let store: SearchStore

    private static let prefetchThreshold = 5

    var body: some View {
        switch self.store.state.emptyState {
        case .noResults:
            EmptyStateContent(message: "검색 결과가 없습니다")

        case .failed:
            EmptyStateContent(
                message: "검색 결과를 가져오지 못했습니다",
                actionTitle: "다시 시도"
            ) {
                self.store.send(.retryPagination)
            }

        case nil:
            self.list
        }
    }

    private var list: some View {
        let triggers = Set(
            self.store.state.books.suffix(Self.prefetchThreshold).map(\.isbn)
        )

        return ScrollViewReader { proxy in
            List {
                ForEach(self.store.state.books, id: \.isbn) { book in
                    BookRow(
                        book: book,
                        isFavorite: self.store.state.favoriteISBNs.contains(book.isbn),
                        hasMemo: self.store.state.memoISBNs.contains(book.isbn),
                        onToggleFavorite: {
                            self.store.send(.toggleFavorite(book))
                        }
                    )
                    .equatable()
                    .bookRowSelection(id: book.isbn) {
                        self.store.send(.selectBook(book))
                    }
                    .listRowBackground(DSColor.bg)
                    .onAppear {
                        guard triggers.contains(book.isbn) else { return }
                        self.store.send(.reachedNearBottom)
                    }
                }

                self.footer
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.immediately)
            .prefetchingCovers(self.store.state.books, targetSize: BookRow.coverSize) { $0.coverImageURL }
            .onChange(of: self.store.state.resultsQuery) {
                guard let first = self.store.state.books.first else { return }
                proxy.scrollTo(first.isbn, anchor: .top)
            }
        }
    }

    @ViewBuilder
    private var footer: some View {
        switch self.store.state.pagingFooter {
        case .loading:
            HStack {
                Spacer()
                ProgressView()
                Spacer()
            }
            .padding(.vertical, DSSpacing.l)
            .listRowBackground(DSColor.bg)
            .accessibilityLabel("다음 페이지를 불러오는 중")

        case .failed:
            HStack {
                Spacer()
                Button("다시 시도") {
                    self.store.send(.retryPagination)
                }
                .dsFont(.body)
                Spacer()
            }
            .padding(.vertical, DSSpacing.l)
            .listRowBackground(DSColor.bg)

        case nil:
            EmptyView()
        }
    }
}
