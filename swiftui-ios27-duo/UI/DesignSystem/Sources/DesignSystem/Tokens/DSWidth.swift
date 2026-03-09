import SwiftUI

nonisolated public enum DSWidth {
    public static let readable: CGFloat = 672
    public static let floating: CGFloat = 400
}

extension View {
    public func dsReadableWidth() -> some View {
        self.frame(maxWidth: DSWidth.readable)
            .frame(maxWidth: .infinity)
            .dsAvoidingFold()
    }
}
