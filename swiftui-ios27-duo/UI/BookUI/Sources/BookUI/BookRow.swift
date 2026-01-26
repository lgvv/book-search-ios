import SwiftUI

import DomainModels
import DesignSystem
import ImageUI

public struct BookRow: View, Equatable {
    nonisolated public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.book == rhs.book
            && lhs.isFavorite == rhs.isFavorite
            && lhs.hasMemo == rhs.hasMemo
            && lhs.caption == rhs.caption
    }

    public static let coverSize = CGSize(width: 45, height: 80)

    private let book: Book
    private let isFavorite: Bool
    private let hasMemo: Bool
    private let caption: String?
    private let onToggleFavorite: (() -> Void)?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var subtitle: String {
        [self.book.author, self.book.publisher]
            .compactMap { $0 }
            .joined(separator: " · ")
    }

    private var accessibilityStatement: String {
        Self.makeAccessibilityStatement(
            book: self.book,
            isFavorite: self.isFavorite,
            hasMemo: self.hasMemo,
            caption: self.caption
        )
    }

    public init(
        book: Book,
        isFavorite: Bool,
        hasMemo: Bool,
        caption: String? = nil,
        onToggleFavorite: (() -> Void)? = nil
    ) {
        self.book = book
        self.isFavorite = isFavorite
        self.hasMemo = hasMemo
        self.caption = caption
        self.onToggleFavorite = onToggleFavorite
    }

    public var body: some View {
        Group {
            if self.dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: DSSpacing.s) {
                    HStack(spacing: DSSpacing.m) {
                        self.cover
                        Spacer(minLength: 0)
                        self.trailingIcons
                    }
                    self.texts
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            } else {
                HStack(spacing: DSSpacing.m) {
                    self.cover
                    self.texts
                        .frame(maxWidth: .infinity, alignment: .leading)
                    self.trailingIcons
                }
            }
        }
        .padding(.vertical, DSSpacing.xxs)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(self.accessibilityStatement)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint("책 상세를 엽니다")
        .accessibilityInputLabels([Text(self.book.title)])
        .accessibilityActions {
            if let onToggleFavorite = self.onToggleFavorite {
                Button(self.isFavorite ? "즐겨찾기 해제" : "즐겨찾기 추가") {
                    onToggleFavorite()
                }
            }
        }
    }

    private var cover: some View {
        DSAsyncImage(url: self.book.coverImageURL, targetSize: BookRow.coverSize)
            .frame(width: BookRow.coverSize.width, height: BookRow.coverSize.height)
            .background(DSColor.bgLayer)
            .clipShape(RoundedRectangle(cornerRadius: DSRadius.s))
    }

    private var texts: some View {
        VStack(alignment: .leading, spacing: DSSpacing.xs) {
            Text(self.book.title)
                .dsFont(.heading)
                .foregroundStyle(DSColor.fg)
                .lineLimit(self.isDefaultTextSize ? 2 : nil)

            Text(self.subtitle)
                .dsFont(.caption)
                .foregroundStyle(DSColor.fgSubtle)
                .lineLimit(self.isDefaultTextSize ? 1 : nil)

            if let caption = self.caption {
                Text(caption)
                    .dsFont(.captionSmall)
                    .foregroundStyle(DSColor.fgSubtle)
                    .lineLimit(self.isDefaultTextSize ? 1 : nil)
            }
        }
    }

    @ViewBuilder
    private var trailingIcons: some View {
        if self.hasMemo {
            Image(systemName: "note.text")
                .foregroundStyle(DSColor.fgSubtle)
        }

        if let onToggleFavorite = self.onToggleFavorite {
            Button {
                onToggleFavorite()
            } label: {
                Image(systemName: self.isFavorite ? "heart.fill" : "heart")
                    .frame(minWidth: 44, minHeight: 44)
            }
            .buttonStyle(.borderless)
            .tint(DSColor.favorite)
        } else {
            Image(systemName: self.isFavorite ? "heart.fill" : "heart")
                .foregroundStyle(DSColor.favorite)
        }
    }

    private var isDefaultTextSize: Bool {
        self.dynamicTypeSize <= .large
    }

    static func makeAccessibilityStatement(
        book: Book,
        isFavorite: Bool,
        hasMemo: Bool,
        caption: String?
    ) -> String {
        let details = [book.author, book.publisher, caption]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
        let states = [
            isFavorite ? "즐겨찾기됨" : nil,
            hasMemo ? "메모 있음" : nil
        ].compactMap { $0 }

        return ([book.title] + details + states).joined(separator: ", ")
    }
}
