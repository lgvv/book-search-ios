import SwiftUI

import DomainModels

public enum RecentlyViewedDelegateAction: Sendable, Equatable {
    case didSelectBook(Book)
}

@MainActor
public protocol RecentlyViewedSceneBuildable {
    associatedtype Scene: View

    func makeScene(onDelegate: @escaping (RecentlyViewedDelegateAction) -> Void) -> Scene
}
