import Foundation

nonisolated enum DeepLink: Equatable {
    case book(isbn: String)
    case memoList
}
