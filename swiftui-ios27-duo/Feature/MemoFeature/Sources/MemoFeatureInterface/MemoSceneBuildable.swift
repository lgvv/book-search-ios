import SwiftUI

import DomainModels

nonisolated public enum MemoDelegateAction: Sendable, Equatable {
    case didSelectBook(Book)
}

public protocol MemoSceneBuildable {
    associatedtype Scene: View

    func makeScene(onDelegate: @escaping (MemoDelegateAction) -> Void) -> Scene
}
