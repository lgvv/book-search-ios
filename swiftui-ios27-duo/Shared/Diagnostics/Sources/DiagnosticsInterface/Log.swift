import Foundation
import os

import SharedFoundation

nonisolated public enum Log {
    private static let sinks = OSAllocatedUnfairLock<[any LogSink]>(initialState: [])

    public static func bootstrap(sinks: [any LogSink]) {
        Self.sinks.withLockUnchecked { $0 = sinks }
    }

    public static func category(_ name: String) -> LogChannel {
        LogChannel(category: LogCategory(name), sinks: Self.sinks)
    }
}

nonisolated public struct LogChannel: Sendable {
    private let category: LogCategory
    private let sinks: OSAllocatedUnfairLock<[any LogSink]>

    init(category: LogCategory, sinks: OSAllocatedUnfairLock<[any LogSink]>) {
        self.category = category
        self.sinks = sinks
    }

    public func debug(_ message: @autoclosure () -> LogMessage, metadata: [String: String] = [:]) {
        self.write(.debug, message(), metadata)
    }

    public func info(_ message: @autoclosure () -> LogMessage, metadata: [String: String] = [:]) {
        self.write(.info, message(), metadata)
    }

    public func notice(_ message: @autoclosure () -> LogMessage, metadata: [String: String] = [:]) {
        self.write(.notice, message(), metadata)
    }

    public func warning(_ message: @autoclosure () -> LogMessage, metadata: [String: String] = [:]) {
        self.write(.warning, message(), metadata)
    }

    public func error(_ message: @autoclosure () -> LogMessage, metadata: [String: String] = [:]) {
        self.write(.error, message(), metadata)
    }

    public func fault(_ message: @autoclosure () -> LogMessage, metadata: [String: String] = [:]) {
        self.write(.fault, message(), metadata)
    }

    private func write(_ level: LogLevel, _ message: LogMessage, _ metadata: [String: String]) {
        let sinks = self.sinks.withLockUnchecked { $0 }
        guard !sinks.isEmpty else {
            assertionFailure("Log.bootstrap(sinks:)를 먼저 호출해야 한다")
            return
        }

        let record = LogRecord(
            level: level,
            category: self.category,
            message: message,
            metadata: metadata
        )
        for sink in sinks {
            sink.write(record)
        }
    }
}
