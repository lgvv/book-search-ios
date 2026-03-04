import Foundation

nonisolated public enum Connectivity: Sendable, Equatable {
    case unknown
    case online
    case offline
}

nonisolated public struct ConnectivityClient: Sendable {
    public var current: @Sendable () -> Connectivity
    public var updates: @Sendable () -> AsyncStream<Connectivity>

    public init(
        current: @escaping @Sendable () -> Connectivity,
        updates: @escaping @Sendable () -> AsyncStream<Connectivity>
    ) {
        self.current = current
        self.updates = updates
    }
}

nonisolated extension ConnectivityClient {
    public static func constant(_ value: Connectivity) -> Self {
        Self(
            current: { value },
            updates: {
                AsyncStream { continuation in
                    continuation.yield(value)
                    continuation.finish()
                }
            }
        )
    }
}
