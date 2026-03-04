import Foundation

import DiagnosticsInterface
import NetworksInterface

nonisolated public struct NetworkLoggingMiddleware: HTTPClientMiddleware {
    private let log = Log.category("network")

    public init() {}

    public func intercept(
        request: HTTPRequest,
        next: @escaping @Sendable (HTTPRequest) async throws -> HTTPResponse
    ) async throws -> HTTPResponse {
        let startedAt = DispatchTime.now().uptimeNanoseconds
        let identity = request.headerValue(forName: RequestIDMiddleware.headerName) ?? "none"

        do {
            let response = try await next(request)
            self.log.debug(
                "\(request.method.rawValue, privacy: .public) \(request.url.path, privacy: .public)",
                metadata: [
                    "requestID": identity,
                    "status": "\(response.statusCode)",
                    "ms": Self.elapsedMilliseconds(since: startedAt)
                ]
            )
            return response
        } catch is CancellationError {
            self.log.debug(
                "\(request.method.rawValue, privacy: .public) \(request.url.path, privacy: .public) 취소",
                metadata: ["requestID": identity]
            )
            throw CancellationError()
        } catch {
            let statusCode = (error as? HTTPFailure)?.response?.statusCode
            let message: LogMessage = "\(request.method.rawValue, privacy: .public) \(request.url.path, privacy: .public) 실패: \(Self.publicFailureName(of: error), privacy: .public) \(error)"
            let metadata = [
                "requestID": identity,
                "status": statusCode.map { "\($0)" } ?? "none",
                "ms": Self.elapsedMilliseconds(since: startedAt)
            ]

            if let statusCode, (300 ..< 500).contains(statusCode) {
                self.log.notice(message, metadata: metadata)
            } else {
                self.log.error(message, metadata: metadata)
            }
            throw error
        }
    }

    private static func publicFailureName(of error: any Error) -> String {
        let underlying = (error as? HTTPFailure)?.error ?? error
        switch underlying {
        case HTTPClientError.unacceptableStatusCode(let statusCode):
            return "unacceptableStatusCode(\(statusCode))"
        case let urlError as URLError:
            return "URLError(\(urlError.code.rawValue))"
        default:
            return String(describing: type(of: underlying))
        }
    }

    private static func elapsedMilliseconds(since startedAt: UInt64) -> String {
        let elapsed = DispatchTime.now().uptimeNanoseconds - startedAt
        return String(format: "%.0f", Double(elapsed) / 1_000_000)
    }
}
