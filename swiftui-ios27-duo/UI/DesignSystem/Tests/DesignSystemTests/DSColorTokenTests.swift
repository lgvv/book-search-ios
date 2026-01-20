import SwiftUI
import Testing

@testable import DesignSystem

struct DSColorTokenTests {

    @Test(arguments: [
        (ColorScheme.light, ColorSchemeContrast.standard),
        (.dark, .standard),
        (.light, .increased),
        (.dark, .increased),
    ])
    func 대비변형이없는토큰은_대비증가에서도_기본값이다(scheme: ColorScheme, contrast: ColorSchemeContrast) {
        let token = DSPalette.gray900
        let expected = scheme == .dark ? token.dark : token.light

        #expect(token.color(scheme: scheme, contrast: contrast) == expected)
    }

    @Test
    func 보조글자는_대비증가에서_한단계진한팔레트를쓴다() {
        let subtle = DSColor.fgSubtle

        #expect(subtle.color(scheme: .light, contrast: .standard) == DSPalette.gray600.light)
        #expect(subtle.color(scheme: .dark, contrast: .standard) == DSPalette.gray600.dark)
        #expect(subtle.color(scheme: .light, contrast: .increased) == DSPalette.gray700.light)
        #expect(subtle.color(scheme: .dark, contrast: .increased) == DSPalette.gray700.dark)
    }

    @Test
    func 구분선과액센트도_대비증가변형을가진다() {
        #expect(DSColor.stroke.color(scheme: .light, contrast: .increased) == DSPalette.gray500.light)
        #expect(DSColor.favorite.color(scheme: .light, contrast: .increased) == DSPalette.red600.light)
        #expect(DSColor.favorite.color(scheme: .dark, contrast: .increased) == DSPalette.red600.dark)
    }

    @Test
    func 모드별참조토큰은_대비변형까지모드별로물려받는다() {
        let onBrand = DSColor.fgOnBrand

        #expect(onBrand.color(scheme: .light, contrast: .increased) == DSPalette.staticWhite.light)
        #expect(onBrand.color(scheme: .dark, contrast: .increased) == DSPalette.staticBlack.dark)
    }
}
