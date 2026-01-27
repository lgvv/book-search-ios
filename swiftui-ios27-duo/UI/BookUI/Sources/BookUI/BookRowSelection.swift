import SwiftUI

import DesignSystem

extension EnvironmentValues {
    @Entry public var selectedBookID: String?
}

extension View {
    public func bookRowSelection(id: String, perform action: @escaping () -> Void) -> some View {
        self.modifier(BookRowSelectionModifier(id: id, action: action))
    }
}

private struct BookRowSelectionModifier: ViewModifier {
    let id: String
    let action: () -> Void

    @Environment(\.selectedBookID) private var selectedBookID

    private var isSelected: Bool {
        self.selectedBookID == self.id
    }

    func body(content: Content) -> some View {
        content
            .contentShape(Rectangle())
            .onTapGesture(perform: self.action)
            .accessibilityAction(.default) { self.action() }
            .accessibilityAddTraits(self.isSelected ? .isSelected : [])
            .listRowBackground(self.isSelected ? DSColor.bgLayer : nil)
    }
}
