import Foundation
import os
import OSLog

import DiagnosticsInterface
import SharedFoundation

nonisolated public struct OSLogSink: LogSink {
    private let subsystem: String
    private let loggers = LoggerCache()

    public init(subsystem: String) {
        self.subsystem = subsystem
    }

    public func write(_ record: LogRecord) {
        let logger = self.loggers.logger(subsystem: self.subsystem, category: record.category.name)
        let text = Self.text(of: record)

        switch record.level {
        case .debug: logger.debug("\(text, privacy: .public)")
        case .info: logger.info("\(text, privacy: .public)")
        case .notice: logger.notice("\(text, privacy: .public)")
        case .warning: logger.warning("\(text, privacy: .public)")
        case .error: logger.error("\(text, privacy: .public)")
        case .fault: logger.fault("\(text, privacy: .public)")
        }
    }

    private static func text(of record: LogRecord) -> String {
#if DEBUG
        let message = record.message.rendered(revealingPrivate: true)
#else
        let message = record.message.rendered(revealingPrivate: false)
#endif
        guard !record.metadata.isEmpty else { return message }

        let fields = record.metadata
            .sorted { $0.key < $1.key }
            .map { "\($0.key)=\($0.value)" }
            .joined(separator: " ")
        return "\(message) [\(fields)]"
    }
}

nonisolated private struct LoggerCache: Sendable {
    private let loggers = OSAllocatedUnfairLock(initialState: [String: Logger]())

    func logger(subsystem: String, category: String) -> Logger {
        self.loggers.withLockUnchecked { loggers in
            if let cached = loggers[category] {
                return cached
            }
            let logger = Logger(subsystem: subsystem, category: category)
            loggers[category] = logger
            return logger
        }
    }
}
