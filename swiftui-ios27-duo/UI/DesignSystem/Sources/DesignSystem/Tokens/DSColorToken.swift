import SwiftUI

nonisolated public struct DSColorToken: ShapeStyle, Sendable {
    let light: Color
    let dark: Color
    let increasedContrastLight: Color
    let increasedContrastDark: Color

    init(light: UInt32, dark: UInt32) {
        self.light = Color(hex: light)
        self.dark = Color(hex: dark)
        self.increasedContrastLight = self.light
        self.increasedContrastDark = self.dark
    }

    init(light: DSColorToken, dark: DSColorToken) {
        self.light = light.light
        self.dark = dark.dark
        self.increasedContrastLight = light.increasedContrastLight
        self.increasedContrastDark = dark.increasedContrastDark
    }

    init(_ base: DSColorToken, increasedContrast: DSColorToken) {
        self.light = base.light
        self.dark = base.dark
        self.increasedContrastLight = increasedContrast.light
        self.increasedContrastDark = increasedContrast.dark
    }

    public func resolve(in environment: EnvironmentValues) -> Color {
        self.color(scheme: environment.colorScheme, contrast: environment.colorSchemeContrast)
    }

    func color(scheme: ColorScheme, contrast: ColorSchemeContrast) -> Color {
        switch (scheme, contrast) {
        case (.dark, .increased): self.increasedContrastDark
        case (.dark, _): self.dark
        case (_, .increased): self.increasedContrastLight
        default: self.light
        }
    }
}

extension DSColorToken: View {
    public var body: some View {
        Rectangle().fill(self)
    }
}

nonisolated extension Color {
    fileprivate init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}
