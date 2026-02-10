import SwiftUI

import DomainModels

public enum MemoDelegateAction: Sendable, Equatable {
    case didSelectBook(Book)
}

@MainActor
public protocol MemoSceneBuildable {
    associatedtype Scene: View

    func makeScene(onDelegate: @escaping (MemoDelegateAction) -> Void) -> Scene
}
