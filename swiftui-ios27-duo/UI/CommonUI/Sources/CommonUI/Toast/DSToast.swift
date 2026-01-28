import SwiftUI

import DesignSystem

public struct DSToast: View {
    private let message: String

    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    public init(message: String) {
        self.message = message
    }

    public var body: some View {
        Text(self.message)
            .dsFont(.subheadline)
            .foregroundStyle(DSColor.fgInverted)
            .multilineTextAlignment(.center)
            .padding(.vertical, DSSpacing.m)
            .padding(.horizontal, DSSpacing.l)
            .background(
                DSColor.bgInverted.opacity(self.reduceTransparency ? 1 : 0.92),
                in: RoundedRectangle(cornerRadius: DSRadius.m)
            )
            .frame(maxWidth: DSWidth.floating)
            .padding(.horizontal, DSSpacing.xl)
            .onAppear {
                AccessibilityNotification.Announcement(self.message).post()
            }
    }
}
