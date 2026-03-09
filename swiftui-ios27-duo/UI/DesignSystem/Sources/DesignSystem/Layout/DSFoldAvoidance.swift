import SwiftUI

extension View {
    public func dsAvoidingFold() -> some View {
        self.modifier(FoldAvoidingModifier())
    }
}

extension View {
    public func dsOnFoldColumnBoundaryChange(_ action: @escaping (CGFloat?) -> Void) -> some View {
        self.modifier(FoldColumnBoundaryModifier(action: action))
    }
}

private struct FoldColumnBoundaryModifier: ViewModifier {
    let action: (CGFloat?) -> Void

    func body(content: Content) -> some View {
        if #available(iOS 27.1, *) {
            content
                .onGeometryChange(for: CGFloat?.self) { proxy in
                    let bounds = CGRect(origin: .zero, size: proxy.size)
                    let fold = proxy.reservedRegions(kind: .division)
                        .first { $0.isActive && $0.frame.intersects(bounds) }
                    guard let fold else { return nil }
                    return DSFoldGeometry.columnBoundary(atFold: fold.frame, in: proxy.size)
                } action: { boundary in
                    self.action(boundary)
                }
        } else {
            content
        }
    }
}

private struct FoldAvoidingModifier: ViewModifier {
    @State private var insets = EdgeInsets()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        if #available(iOS 27.1, *) {
            content
                .padding(self.insets)
                .animation(self.reduceMotion ? nil : DSMotion.stateChange, value: self.insets)
                .onGeometryChange(for: EdgeInsets.self) { proxy in
                    let bounds = CGRect(origin: .zero, size: proxy.size)
                    let fold = proxy.reservedRegions(kind: .division)
                        .first { $0.isActive && $0.frame.intersects(bounds) }
                    guard let fold else { return EdgeInsets() }
                    return DSFoldGeometry.insets(avoiding: fold.frame, margins: fold.margins, in: proxy.size)
                } action: { insets in
                    self.insets = insets
                }
        } else {
            content
        }
    }
}

nonisolated enum DSFoldGeometry {
    static func columnBoundary(atFold fold: CGRect, in size: CGSize) -> CGFloat? {
        guard fold.height >= fold.width,
              fold.intersects(CGRect(origin: .zero, size: size)),
              fold.midX > 0, fold.midX < size.width
        else { return nil }
        return fold.midX
    }

    static func insets(avoiding fold: CGRect, margins: EdgeInsets, in size: CGSize) -> EdgeInsets {
        guard fold.intersects(CGRect(origin: .zero, size: size)) else { return EdgeInsets() }
        if fold.height >= fold.width {
            let before = fold.minX - margins.leading
            let after = fold.maxX + margins.trailing
            if before > 0 {
                return EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: size.width - before)
            }
            if after < size.width {
                return EdgeInsets(top: 0, leading: after, bottom: 0, trailing: 0)
            }
        } else {
            let before = fold.minY - margins.top
            let after = fold.maxY + margins.bottom
            if before > 0 {
                return EdgeInsets(top: 0, leading: 0, bottom: size.height - before, trailing: 0)
            }
            if after < size.height {
                return EdgeInsets(top: after, leading: 0, bottom: 0, trailing: 0)
            }
        }
        return EdgeInsets()
    }
}
