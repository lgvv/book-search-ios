import Foundation

import DiagnosticsInterface

nonisolated struct ServerErrorMiddleware: MockMiddleware {
    private let log = Log.category("mockserver")

    func respond(to request: MockRequest, next: MockResponder) async throws -> MockHTTPResponse {
        do {
            return try await next(request)
        } catch let error as ServerError {
            return error.response
        } catch is CancellationError {
            throw CancellationError()
        } catch {
            self.log.error(
                """
                핸들러 오류: \(request.method.rawValue, privacy: .public) \
                \(request.url.path, privacy: .public) \
                \(String(describing: error), privacy: .private)
                """
            )
            return ServerError.internalFailure.response
        }
    }
}
