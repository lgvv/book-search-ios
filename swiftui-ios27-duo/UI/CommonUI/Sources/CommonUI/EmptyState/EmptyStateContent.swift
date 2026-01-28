import SwiftUI

import DesignSystem

public struct EmptyStateContent: View {
    private let message: String
    private let actionTitle: String?
    private let onAction: (() -> Void)?

    public init(
        message: String,
        actionTitle: String? = nil,
        onAction: (() -> Void)? = nil
    ) {
        self.message = message
        self.actionTitle = actionTitle
        self.onAction = onAction
    }

    public var body: some View {
        DSOverflowScrollView {
            VStack(spacing: DSSpacing.m) {
                Text(self.message)
                    .dsFont(.subheadline)
                    .foregroundStyle(DSColor.fgSubtle)
                    .multilineTextAlignment(.center)

                if let actionTitle = self.actionTitle {
                    Button(actionTitle) {
                        self.onAction?()
                    }
                    .dsFont(.subheadline)
                }
            }
            .padding(.horizontal, DSSpacing.xxl)
            .padding(.vertical, DSSpacing.l)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(DSColor.bg)
    }
}

public struct StaleBanner: View {
    private let message: String
    private let retryTitle: String
    private let onRetry: (() -> Void)?

    public init(
        message: String,
        retryTitle: String = "다시 시도",
        onRetry: (() -> Void)? = nil
    ) {
        self.message = message
        self.retryTitle = retryTitle
        self.onRetry = onRetry
    }

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    public var body: some View {
        let isStacked = self.dynamicTypeSize.isAccessibilitySize
        let layout = isStacked
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: DSSpacing.s))
            : AnyLayout(HStackLayout(spacing: DSSpacing.m))

        layout {
            Text(self.message)
                .dsFont(.footnote)
                .foregroundStyle(DSColor.fgSubtle)
                .frame(maxWidth: .infinity, alignment: .leading)

            Button(self.retryTitle) {
                self.onRetry?()
            }
            .dsFont(.footnote)
            .fixedSize(horizontal: !isStacked, vertical: false)
        }
        .padding(.vertical, DSSpacing.s)
        .padding(.horizontal, DSSpacing.l)
        .background(DSColor.bgLayer)
        .onAppear {
            AccessibilityNotification.Announcement(self.message).post()
        }
    }
}
