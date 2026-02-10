import Foundation

enum DeepLink: Equatable {
    case book(isbn: String)
    case memoList
}
