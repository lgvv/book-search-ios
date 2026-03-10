import SwiftUI

import DomainModels

nonisolated public enum RecentlyViewedDelegateAction: Sendable, Equatable {
    case didSelectBook(Book)
}

public protocol RecentlyViewedSceneBuildable {
    associatedtype Scene: View

    func makeScene(onDelegate: @escaping (RecentlyViewedDelegateAction) -> Void) -> Scene
}
