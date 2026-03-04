import Foundation

nonisolated public enum FallbackFlow {
    public static func run<Value: Sendable>(
        connectivity: Connectivity,
        remote: () async throws -> Value,
        local: () async -> Value?
    ) async throws -> FallbackResult<Value> {
        var checkedLocal = false
        if connectivity == .offline {
            checkedLocal = true
            if let saved = await local() {
                return FallbackResult(value: saved, origin: .local(.offline))
            }
        }

        do {
            return FallbackResult(value: try await remote(), origin: .remote)
        } catch where self.isConnectivityFailure(error) {
            guard !checkedLocal, let saved = await local() else { throw error }
            return FallbackResult(value: saved, origin: .local(.unreachable))
        }
    }

    public static func isConnectivityFailure(_ error: any Error) -> Bool {
        if let failure = error as? HTTPFailure {
            guard failure.response == nil else { return false }
            return self.isConnectivityFailure(failure.error)
        }
        guard let urlError = error as? URLError else { return false }
        return Self.connectivityErrorCodes.contains(urlError.code)
    }

    private static let connectivityErrorCodes: Set<URLError.Code> = [
        .notConnectedToInternet,
        .networkConnectionLost,
        .timedOut,
        .cannotFindHost,
        .cannotConnectToHost,
        .dnsLookupFailed,
        .internationalRoamingOff,
        .dataNotAllowed,
        .callIsActive,
    ]
}

nonisolated public struct FallbackResult<Value: Sendable>: Sendable {
    public let value: Value
    public let origin: FallbackOrigin

    public init(value: Value, origin: FallbackOrigin) {
        self.value = value
        self.origin = origin
    }
}

nonisolated public enum FallbackOrigin: Sendable, Equatable {
    case remote
    case local(FallbackReason)
}

nonisolated public enum FallbackReason: Sendable, Equatable {
    case offline
    case unreachable
}
