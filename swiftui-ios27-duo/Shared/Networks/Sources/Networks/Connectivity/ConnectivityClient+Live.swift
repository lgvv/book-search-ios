import Foundation
import Network
import Synchronization

import NetworksInterface

nonisolated extension ConnectivityClient {
    public static func live() -> Self {
        let broadcaster = ConnectivityBroadcaster()
        let monitor = NWPathMonitor()
        monitor.pathUpdateHandler = { path in
            broadcaster.send(Connectivity(path.status))
        }
        monitor.start(queue: DispatchQueue(label: "Networks.ConnectivityClient", qos: .utility))
        return Self(
            current: {
                withExtendedLifetime(monitor) { broadcaster.current }
            },
            updates: { broadcaster.updates() }
        )
    }
}

nonisolated extension Connectivity {
    init(_ status: NWPath.Status) {
        switch status {
        case .satisfied: self = .online
        case .unsatisfied: self = .offline
        case .requiresConnection: self = .unknown
        @unknown default: self = .unknown
        }
    }
}

nonisolated final class ConnectivityBroadcaster: Sendable {
    private struct State {
        var current: Connectivity = .unknown
        var continuations: [UUID: AsyncStream<Connectivity>.Continuation] = [:]
    }

    private let state = Mutex(State())

    var current: Connectivity {
        self.state.withLock { $0.current }
    }

    func send(_ value: Connectivity) {
        self.state.withLock { state in
            guard state.current != value else { return }
            state.current = value
            state.continuations.values.forEach { $0.yield(value) }
        }
    }

    func updates() -> AsyncStream<Connectivity> {
        let (stream, continuation) = AsyncStream<Connectivity>.makeStream()
        let id = UUID()
        self.state.withLock { state in
            state.continuations[id] = continuation
            continuation.yield(state.current)
        }
        continuation.onTermination = { [weak self] _ in
            self?.state.withLock { _ = $0.continuations.removeValue(forKey: id) }
        }
        return stream
    }
}
