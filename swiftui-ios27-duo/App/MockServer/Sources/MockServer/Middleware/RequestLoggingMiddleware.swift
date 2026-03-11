import Dispatch
import Foundation

import DiagnosticsInterface

nonisolated struct RequestLoggingMiddleware: MockMiddleware {
    private let log = Log.category("mockserver")

    func respond(to request: MockRequest, next: MockResponder) async throws -> MockHTTPResponse {
        let startedAt = DispatchTime.now().uptimeNanoseconds
        let identity = request.requestID.map { " [\($0)]" } ?? ""
        let label = "\(request.method.rawValue) \(request.url.path)\(identity)"

        do {
            let response = try await next(request)
            let message: LogMessage = """
                \(label, privacy: .public) → \(response.statusCode, privacy: .public) \
                (\(Self.elapsedMilliseconds(since: startedAt), privacy: .public)ms)
                """

            switch response.statusCode {
            case 500...:
                self.log.error(message)
            case 400..<500:
                self.log.notice(message)
            default:
                self.log.debug(message)
            }
            return response
        } catch is CancellationError {
            self.log.debug("\(label, privacy: .public) → 취소")
            throw CancellationError()
        }
    }

    private static func elapsedMilliseconds(since startedAt: UInt64) -> String {
        let elapsed = DispatchTime.now().uptimeNanoseconds - startedAt
        return String(format: "%.0f", Double(elapsed) / 1_000_000)
    }
}
