import Foundation

import RemoteConfigInterface

nonisolated extension RemoteConfigClient {
    public static func resolving(sources: [any ConfigSource]) -> RemoteConfigClient {
        RemoteConfigClient(
            rawValues: { key in
                sources.compactMap { $0.rawValue(forKey: key) }
            }
        )
    }
}
