import Foundation

nonisolated public protocol ConfigValue: Sendable {
    init?(configRawValue: String)
    var configRawValue: String { get }
}

nonisolated extension String: ConfigValue {
    public init?(configRawValue: String) { self = configRawValue }
    public var configRawValue: String { self }
}

nonisolated extension Bool: ConfigValue {
    public init?(configRawValue: String) { self.init(configRawValue) }
    public var configRawValue: String { String(self) }
}

nonisolated extension Int: ConfigValue {
    public init?(configRawValue: String) { self.init(configRawValue) }
    public var configRawValue: String { String(self) }
}

nonisolated extension Double: ConfigValue {
    public init?(configRawValue: String) { self.init(configRawValue) }
    public var configRawValue: String { String(self) }
}
