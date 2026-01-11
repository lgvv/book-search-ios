import Foundation
import Network
import Testing

import NetworksInterface
import TestSupport

@testable import Networks

struct ConnectivityBroadcasterTests {

    @Test
    func 첫보고전에는_모름이다() {
        #expect(ConnectivityBroadcaster().current == .unknown)
    }

    @Test
    func 구독하면_현재값부터받고_바뀔때마다받는다() async throws {
        let sut = ConnectivityBroadcaster()
        sut.send(.online)
        let recorder = AsyncValueRecorder(sut.updates())

        sut.send(.offline)
        sut.send(.online)

        let values = try await recorder.wait(untilCount: 3)
        #expect(values == [.online, .offline, .online])
    }

    @Test
    func 같은상태가거듭와도_한번만흘린다() async throws {
        let sut = ConnectivityBroadcaster()
        let recorder = AsyncValueRecorder(sut.updates())

        sut.send(.offline)
        sut.send(.offline)
        sut.send(.online)

        let values = try await recorder.wait(untilCount: 3)
        #expect(values == [.unknown, .offline, .online])
        #expect(sut.current == .online)
    }

    @Test
    func 경로상태를_연결상태로옮긴다() {
        #expect(Connectivity(NWPath.Status.satisfied) == .online)
        #expect(Connectivity(NWPath.Status.unsatisfied) == .offline)
        #expect(Connectivity(NWPath.Status.requiresConnection) == .unknown)
    }
}
