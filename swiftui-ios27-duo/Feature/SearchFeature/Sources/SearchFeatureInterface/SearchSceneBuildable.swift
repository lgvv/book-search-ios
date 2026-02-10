import SwiftUI

import DomainModels

public enum SearchDelegateAction: Sendable, Equatable {
    case didSelectBook(Book)
}

@MainActor
public protocol SearchSceneBuildable {
    associatedtype Scene: View

    func makeScene(onDelegate: @escaping (SearchDelegateAction) -> Void) -> Scene
}
