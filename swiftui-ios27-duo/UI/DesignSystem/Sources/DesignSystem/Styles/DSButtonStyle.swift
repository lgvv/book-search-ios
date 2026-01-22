import SwiftUI

public struct DSButtonStyle: ButtonStyle {
    public enum Variant: Sendable {
        case brandSolid
        case neutralWeak
    }

    public enum Size: Sendable {
        case large
        case medium

        var minHeight: CGFloat {
            switch self {
            case .large: 50
            case .medium: 44
            }
        }

        var fontStyle: DSFontStyle {
            switch self {
            case .large: .heading
            case .medium: .subheadline
            }
        }
    }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let variant: Variant
    private let size: Size

    public init(variant: Variant = .brandSolid, size: Size = .large) {
        self.variant = variant
        self.size = size
    }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .dsFont(self.size.fontStyle)
            .foregroundStyle(self.foreground)
            .multilineTextAlignment(.center)
            .padding(.horizontal, DSSpacing.l)
            .padding(.vertical, DSSpacing.s)
            .frame(maxWidth: .infinity, minHeight: self.size.minHeight)
            .background(self.background)
            .clipShape(RoundedRectangle(cornerRadius: DSRadius.m))
            .scaleEffect(configuration.isPressed && !self.reduceMotion ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(DSMotion.pressed, value: configuration.isPressed)
    }

    private var foreground: DSColorToken {
        switch self.variant {
        case .brandSolid: DSColor.fgOnBrand
        case .neutralWeak: DSColor.fg
        }
    }

    private var background: DSColorToken {
        switch self.variant {
        case .brandSolid: DSColor.brand
        case .neutralWeak: DSColor.bgLayer
        }
    }
}

extension ButtonStyle where Self == DSButtonStyle {
    public static func ds(
        _ variant: DSButtonStyle.Variant = .brandSolid,
        size: DSButtonStyle.Size = .large
    ) -> DSButtonStyle {
        DSButtonStyle(variant: variant, size: size)
    }
}
