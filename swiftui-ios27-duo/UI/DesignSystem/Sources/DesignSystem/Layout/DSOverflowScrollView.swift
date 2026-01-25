import SwiftUI

public struct DSOverflowScrollView<Content: View>: View {
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        ViewThatFits(in: .vertical) {
            self.content
            ScrollView {
                self.content
            }
        }
    }
}
