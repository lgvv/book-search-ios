import SwiftUI

public enum DSFontStyle: Hashable {
    case largeTitle
    case title
    case heading
    case body
    case subheadline
    case footnote
    case caption
    case captionSmall

    var font: Font {
        switch self {
        case .largeTitle: .title.weight(.bold)
        case .title: .title2.weight(.bold)
        case .heading: .headline
        case .body: .body
        case .subheadline: .subheadline
        case .footnote: .footnote
        case .caption: .caption
        case .captionSmall: .caption2
        }
    }
}

extension View {
    public func dsFont(_ style: DSFontStyle) -> some View {
        self.font(style.font)
    }
}
