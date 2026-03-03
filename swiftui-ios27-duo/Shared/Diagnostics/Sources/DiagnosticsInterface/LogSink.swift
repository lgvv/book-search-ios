import Foundation

nonisolated public enum LogLevel: Sendable, Comparable, CaseIterable {
    case debug
    case info
    case notice
    case warning
    case error
    case fault
}

nonisolated public struct LogCategory: Sendable, Hashable {
    public let name: String

    public init(_ name: String) {
        self.name = name
    }
}

nonisolated public struct LogRecord: Sendable {
    public let level: LogLevel
    public let category: LogCategory
    public let message: LogMessage

    public let metadata: [String: String]

    public init(
        level: LogLevel,
        category: LogCategory,
        message: LogMessage,
        metadata: [String: String] = [:]
    ) {
        self.level = level
        self.category = category
        self.message = message
        self.metadata = metadata
    }
}

nonisolated public protocol LogSink: Sendable {
    func write(_ record: LogRecord)
}
