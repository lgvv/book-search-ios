import SwiftUI

import DomainModels
import DesignSystem
import ImageUI

struct BookDetailView: View {
    let store: BookDetailStore

    var body: some View {
        self.content
            .background(DSColor.bg)
            .navigationTitle("도서 상세")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    BookFavoriteButton(isFavorite: self.store.state.isFavorite, store: self.store)
                }
            }
            .onAppear {
                self.store.send(.start)
            }
    }

    @ViewBuilder
    private var content: some View {
        if #available(iOS 27.1, *) {
            BookDetailArrangement(store: self.store)
        } else {
            ScrollView {
                VStack(spacing: DSSpacing.l) {
                    BookCover(url: self.store.state.book.coverImageURL)
                    BookTitleSection(book: self.store.state.book)
                    BookMemoSection(memoText: self.store.state.memoText, store: self.store)
                }
                .detailPanePadding()
            }
        }
    }
}

@available(iOS 27.1, *)
private struct BookDetailArrangement: View {
    let store: BookDetailStore

    @State private var containerWidth: CGFloat = 0
    @State private var primaryWidth: CGFloat = 0

    private var isSplit: Bool {
        self.primaryWidth > 0 && self.primaryWidth < self.containerWidth - 1
    }

    var body: some View {
        ArrangementView {
            ScrollView {
                VStack(spacing: DSSpacing.l) {
                    BookCover(url: self.store.state.book.coverImageURL)
                    BookTitleSection(book: self.store.state.book)
                    if !self.isSplit {
                        BookMemoSection(memoText: self.store.state.memoText, store: self.store)
                    }
                }
                .detailPanePadding()
            }
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width in
                self.primaryWidth = width
            }
        } secondary: {
            ScrollView {
                BookMemoSection(memoText: self.store.state.memoText, store: self.store)
                    .detailPanePadding()
            }
        }
        .arrangementViewStyle(.split.axes(.horizontal))
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width in
            self.containerWidth = width
        }
    }
}

private extension View {
    func detailPanePadding() -> some View {
        self.padding(.vertical, DSSpacing.xl)
            .padding(.horizontal, DSSpacing.l)
            .dsReadableWidth()
    }
}

private struct BookCover: View {
    static let size = CGSize(width: 180, height: 260)

    let url: URL?

    var body: some View {
        DSAsyncImage(url: self.url, targetSize: Self.size, contentMode: .fit)
            .frame(width: Self.size.width, height: Self.size.height)
            .background(DSColor.bgLayer)
            .clipShape(RoundedRectangle(cornerRadius: DSRadius.m))
    }
}

private struct BookTitleSection: View {
    let book: Book

    var body: some View {
        VStack(spacing: DSSpacing.l) {
            Text(self.book.title)
                .dsFont(.largeTitle)
                .foregroundStyle(DSColor.fg)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)

            Text(self.bookInfo)
                .dsFont(.subheadline)
                .foregroundStyle(DSColor.fgSubtle)
                .multilineTextAlignment(.center)
                .textSelection(.enabled)
        }
    }

    private var bookInfo: String {
        [
            self.book.author.map { "저자  \($0)" },
            self.book.publisher.map { "출판사  \($0)" },
            self.book.publishedAt.map { "출간예정  \($0)" },
            "ISBN  \(self.book.isbn)"
        ]
        .compactMap { $0 }
        .joined(separator: "\n")
    }
}

private struct BookMemoSection: View {
    let memoText: String
    let store: BookDetailStore

    var body: some View {
        let hasMemo = !self.memoText.isEmpty

        VStack(alignment: .leading, spacing: DSSpacing.s) {
            Text("메모")
                .dsFont(.heading)
                .foregroundStyle(DSColor.fg)
                .accessibilityAddTraits(.isHeader)

            Text(hasMemo ? self.memoText : "작성된 메모가 없습니다")
                .dsFont(.body)
                .foregroundStyle(hasMemo ? DSColor.fg : DSColor.fgSubtle)
                .textSelection(.enabled)

            Button(hasMemo ? "메모 수정" : "메모 작성") {
                self.store.send(.editMemo)
            }
            .buttonStyle(.ds(.brandSolid))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct BookFavoriteButton: View {
    let isFavorite: Bool
    let store: BookDetailStore

    var body: some View {
        Button {
            self.store.send(.toggleFavorite)
        } label: {
            Image(systemName: self.isFavorite ? "heart.fill" : "heart")
        }
        .tint(DSColor.favorite)
        .accessibilityLabel("즐겨찾기")
        .accessibilityValue(self.isFavorite ? "설정됨" : "해제됨")
        .accessibilityIdentifier("detail.favorite")
    }
}
