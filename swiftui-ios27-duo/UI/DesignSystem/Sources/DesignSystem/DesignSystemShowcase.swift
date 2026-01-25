#if DEBUG
import SwiftUI

private struct ColorTokenRow: View {
    let name: String
    let token: DSColorToken

    var body: some View {
        HStack(spacing: DSSpacing.m) {
            RoundedRectangle(cornerRadius: DSRadius.s)
                .fill(token)
                .stroke(DSColor.stroke, lineWidth: 1)
                .frame(width: 44, height: 32)
            Text(self.name)
                .dsFont(.footnote)
                .foregroundStyle(DSColor.fg)
            Spacer()
        }
    }
}

#Preview("색 — 시맨틱") {
    ScrollView {
        VStack(alignment: .leading, spacing: DSSpacing.s) {
            ColorTokenRow(name: "bg", token: DSColor.bg)
            ColorTokenRow(name: "bgLayer", token: DSColor.bgLayer)
            ColorTokenRow(name: "bgInverted", token: DSColor.bgInverted)
            ColorTokenRow(name: "fg", token: DSColor.fg)
            ColorTokenRow(name: "fgSubtle", token: DSColor.fgSubtle)
            ColorTokenRow(name: "fgInverted", token: DSColor.fgInverted)
            ColorTokenRow(name: "fgOnBrand", token: DSColor.fgOnBrand)
            ColorTokenRow(name: "stroke", token: DSColor.stroke)
            ColorTokenRow(name: "brand", token: DSColor.brand)
            ColorTokenRow(name: "favorite", token: DSColor.favorite)
        }
        .padding(DSSpacing.l)
    }
    .background(DSColor.bg)
}

#Preview("색 — 팔레트") {
    ScrollView {
        VStack(alignment: .leading, spacing: DSSpacing.s) {
            ColorTokenRow(name: "gray00", token: DSPalette.gray00)
            ColorTokenRow(name: "gray100", token: DSPalette.gray100)
            ColorTokenRow(name: "gray200", token: DSPalette.gray200)
            ColorTokenRow(name: "gray300", token: DSPalette.gray300)
            ColorTokenRow(name: "gray400", token: DSPalette.gray400)
            ColorTokenRow(name: "gray500", token: DSPalette.gray500)
            ColorTokenRow(name: "gray600", token: DSPalette.gray600)
            ColorTokenRow(name: "gray700", token: DSPalette.gray700)
            ColorTokenRow(name: "gray800", token: DSPalette.gray800)
            ColorTokenRow(name: "gray900", token: DSPalette.gray900)
            ColorTokenRow(name: "red500", token: DSPalette.red500)
            ColorTokenRow(name: "red600", token: DSPalette.red600)
            ColorTokenRow(name: "staticWhite", token: DSPalette.staticWhite)
            ColorTokenRow(name: "staticBlack", token: DSPalette.staticBlack)
        }
        .padding(DSSpacing.l)
    }
    .background(DSColor.bg)
}

#Preview("타이포그래피") {
    VStack(alignment: .leading, spacing: DSSpacing.m) {
        Text("largeTitle").dsFont(.largeTitle)
        Text("title").dsFont(.title)
        Text("heading").dsFont(.heading)
        Text("body").dsFont(.body)
        Text("subheadline").dsFont(.subheadline)
        Text("footnote").dsFont(.footnote)
        Text("caption").dsFont(.caption)
        Text("captionSmall").dsFont(.captionSmall)
    }
    .foregroundStyle(DSColor.fg)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    .padding(DSSpacing.l)
    .background(DSColor.bg)
}

#Preview("버튼") {
    VStack(spacing: DSSpacing.l) {
        Button("brandSolid · large") {}
            .buttonStyle(.ds(.brandSolid))
        Button("neutralWeak · large") {}
            .buttonStyle(.ds(.neutralWeak))
        Button("brandSolid · medium") {}
            .buttonStyle(.ds(.brandSolid, size: .medium))
        Button("neutralWeak · medium") {}
            .buttonStyle(.ds(.neutralWeak, size: .medium))
    }
    .padding(DSSpacing.l)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(DSColor.bg)
}
#endif
