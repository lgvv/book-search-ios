import Foundation
import Testing

import NetworksInterface
import TestSupport

struct FallbackFlowTests {

    private let request = HTTPRequest(method: .get, url: URL(string: "https://api.booksearch.dev/v1/books/1")!)

    private var connectionFailure: HTTPFailure {
        HTTPFailure(request: self.request, response: nil, error: URLError(.notConnectedToInternet))
    }

    private func serverFailure(statusCode: Int) -> HTTPFailure {
        HTTPFailure(
            request: self.request,
            response: HTTPResponse(requestURL: self.request.url, statusCode: statusCode, headers: [:], body: nil),
            error: HTTPClientError.unacceptableStatusCode(statusCode)
        )
    }

    @Test
    func 온라인이면_서버결과를쓰고_저장본은보지않는다() async throws {
        let localCalls = Locked(0)

        let result = try await FallbackFlow.run(
            connectivity: .online,
            remote: { "서버" },
            local: { localCalls.withValue { $0 += 1 }; return "저장본" }
        )

        #expect(result.value == "서버")
        #expect(result.origin == .remote)
        #expect(localCalls.value == 0)
    }

    @Test
    func 서버가연결오류로실패하면_저장본으로대신한다() async throws {
        let result = try await FallbackFlow.run(
            connectivity: .online,
            remote: { () async throws -> String in throw self.connectionFailure },
            local: { "저장본" }
        )

        #expect(result.value == "저장본")
        #expect(result.origin == .local(.unreachable))
    }

    @Test
    func 서버가응답한오류는_저장본이있어도그대로던진다() async {
        let failure = self.serverFailure(statusCode: 500)

        await #expect(throws: HTTPFailure.self) {
            _ = try await FallbackFlow.run(
                connectivity: .online,
                remote: { () async throws -> String in throw failure },
                local: { "저장본" }
            )
        }
    }

    @Test
    func 취소는_대신하지않고그대로던진다() async {
        await #expect(throws: CancellationError.self) {
            _ = try await FallbackFlow.run(
                connectivity: .online,
                remote: { () async throws -> String in throw CancellationError() },
                local: { "저장본" }
            )
        }
    }

    @Test
    func 연결오류인데저장본도없으면_서버쪽원래오류를던진다() async {
        await #expect(throws: HTTPFailure.self) {
            _ = try await FallbackFlow.run(
                connectivity: .online,
                remote: { () async throws -> String in throw self.connectionFailure },
                local: { nil }
            )
        }
    }

    @Test
    func 오프라인이면_서버를건너뛰고저장본을쓴다() async throws {
        let remoteCalls = Locked(0)

        let result = try await FallbackFlow.run(
            connectivity: .offline,
            remote: { remoteCalls.withValue { $0 += 1 }; return "서버" },
            local: { "저장본" }
        )

        #expect(result.value == "저장본")
        #expect(result.origin == .local(.offline))
        #expect(remoteCalls.value == 0)
    }

    @Test
    func 오프라인판정인데저장본이없으면_서버에한번묻는다() async throws {
        let localCalls = Locked(0)

        let result = try await FallbackFlow.run(
            connectivity: .offline,
            remote: { "서버" },
            local: { () async -> String? in localCalls.withValue { $0 += 1 }; return nil }
        )

        #expect(result.value == "서버")
        #expect(result.origin == .remote)
        #expect(localCalls.value == 1)
    }

    @Test
    func 오프라인에서저장본없이서버도실패하면_저장본을다시찾지않고던진다() async {
        let localCalls = Locked(0)

        await #expect(throws: HTTPFailure.self) {
            _ = try await FallbackFlow.run(
                connectivity: .offline,
                remote: { () async throws -> String in throw self.connectionFailure },
                local: { () async -> String? in localCalls.withValue { $0 += 1 }; return nil }
            )
        }
        #expect(localCalls.value == 1)
    }

    @Test
    func 첫보고전에는_서버를먼저시도한다() async throws {
        let result = try await FallbackFlow.run(
            connectivity: .unknown,
            remote: { "서버" },
            local: { "저장본" }
        )

        #expect(result.origin == .remote)
    }

    @Test(arguments: [
        URLError.Code.notConnectedToInternet,
        .networkConnectionLost,
        .timedOut,
        .cannotFindHost,
        .cannotConnectToHost,
        .dnsLookupFailed,
    ])
    func 서버에닿지못한URLError는_연결오류다(code: URLError.Code) {
        let failure = HTTPFailure(request: self.request, response: nil, error: URLError(code))
        #expect(FallbackFlow.isConnectivityFailure(failure))
    }

    @Test
    func 취소와응답을받은실패와디코딩실패는_연결오류가아니다() {
        #expect(!FallbackFlow.isConnectivityFailure(URLError(.cancelled)))
        #expect(!FallbackFlow.isConnectivityFailure(self.serverFailure(statusCode: 503)))
        #expect(!FallbackFlow.isConnectivityFailure(HTTPClientError.missingResponseData))
    }
}
