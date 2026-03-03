import Foundation

nonisolated public enum LogPrivacy: Sendable {
    case `public`

    case `private`
}

nonisolated public struct LogMessage: Sendable, ExpressibleByStringInterpolation {
    public struct Segment: Sendable {
        public let text: String
        public let privacy: LogPrivacy
    }

    public let segments: [Segment]

    public init(stringLiteral value: String) {
        self.segments = [Segment(text: value, privacy: .public)]
    }

    public init(stringInterpolation: StringInterpolation) {
        self.segments = stringInterpolation.segments
    }

    public func rendered(revealingPrivate: Bool) -> String {
        self.segments
            .map { segment in
                switch segment.privacy {
                case .public: return segment.text
                case .private: return revealingPrivate ? segment.text : "<private>"
                }
            }
            .joined()
    }

    public struct StringInterpolation: StringInterpolationProtocol, Sendable {
        var segments: [Segment] = []

        public init(literalCapacity: Int, interpolationCount: Int) {
            self.segments.reserveCapacity(interpolationCount * 2 + 1)
        }

        public mutating func appendLiteral(_ literal: String) {
            self.segments.append(Segment(text: literal, privacy: .public))
        }

        public mutating func appendInterpolation(
            _ value: Any,
            privacy: LogPrivacy = .private
        ) {
            self.segments.append(Segment(text: String(describing: value), privacy: privacy))
        }
    }
}
