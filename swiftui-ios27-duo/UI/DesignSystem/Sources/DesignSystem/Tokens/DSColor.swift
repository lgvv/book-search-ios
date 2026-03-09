nonisolated public enum DSColor {
    public static let bg = DSPalette.gray00
    public static let bgLayer = DSPalette.gray100
    public static let bgInverted = DSPalette.gray900

    public static let fg = DSPalette.gray900
    public static let fgSubtle = DSColorToken(DSPalette.gray600, increasedContrast: DSPalette.gray700)
    public static let fgInverted = DSPalette.gray00
    public static let fgOnBrand = DSColorToken(light: DSPalette.staticWhite, dark: DSPalette.staticBlack)

    public static let stroke = DSColorToken(DSPalette.gray200, increasedContrast: DSPalette.gray500)

    public static let brand = DSPalette.gray900
    public static let favorite = DSColorToken(DSPalette.red500, increasedContrast: DSPalette.red600)
}
