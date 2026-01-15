import UIKit

import DomainModels

public enum RecentlyViewedDelegateAction: Sendable, Equatable {
    case didSelectBook(Book)
}

@MainActor
public protocol RecentlyViewedSceneBuildable {
    func makeScene(onDelegate: @escaping (RecentlyViewedDelegateAction) -> Void) -> UIViewController
}
