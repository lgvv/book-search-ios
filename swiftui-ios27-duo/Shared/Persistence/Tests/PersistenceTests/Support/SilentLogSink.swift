import Foundation

import DiagnosticsInterface

struct SilentLogSink: LogSink {
    func write(_ record: LogRecord) {}
}

extension Log {
    static func bootstrapForTesting() {
        Self.bootstrap(sinks: [SilentLogSink()])
    }
}
