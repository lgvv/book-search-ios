import SwiftUI

import DomainModels

nonisolated public enum SearchDelegateAction: Sendable, Equatable {
    case didSelectBook(Book)
}

public protocol SearchSceneBuildable {
    associatedtype Scene: View

    func makeScene(onDelegate: @escaping (SearchDelegateAction) -> Void) -> Scene
}
