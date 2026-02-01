import Foundation
import Testing

import DomainModels
import DependencyResolver
import FeatureSupport
import MemoCore
import MemoFeatureInterface
import SharedFoundation
import TestSupport

@testable import MemoFeature

@MainActor
struct MemoEditStoreTests {

    private struct Boom: Error {}

    private let book = Book(isbn: "1", title: "책 1")

    private func makeMemo(_ text: String) -> BookMemo {
        BookMemo(book: self.book, text: text, updatedAt: Date(timeIntervalSince1970: 0))
    }

    private func makeStore(
        recorder: CallRecorder = CallRecorder(),
        memo: (@Sendable (String) async throws -> MemoLookup)? = nil,
        save: (@Sendable (Book, String) async throws -> Void)? = nil
    ) -> (store: MemoEditStore, calls: CallRecorder) {
        let book = self.book
        let store = withResolver(from: .test) { values in
            values[MemoClientKey.self] = MemoClient(
                save: { book, text in
                    recorder.record("save(\(book.isbn),\(text))")
                    try await save?(book, text)
                },
                list: { [] },
                memo: { isbn in
                    recorder.record("memo(\(isbn))")
                    if let memo { return try await memo(isbn) }
                    return .notFound
                },
                observe: { AsyncStream { $0.finish() } },
                reload: {},
                start: {}
            )
        } operation: {
            MemoEditStore(book: book)
        }
        return (store, recorder)
    }

    private func makeLoadedStore(
        recorder: CallRecorder = CallRecorder(),
        save: (@Sendable (Book, String) async throws -> Void)? = nil
    ) async -> (store: MemoEditStore, calls: CallRecorder) {
        let (store, recorder) = self.makeStore(recorder: recorder, save: save)
        store.send(.start)
        _ = await waitUntil { @MainActor in store.state.isLoaded }
        return (store, recorder)
    }

    @Test
    func 화면이뜨면_이책의메모를읽어담는다() async {
        let saved = self.makeMemo("기존 메모")
        let (store, recorder) = self.makeStore(memo: { _ in .found(saved) })

        store.send(.start)

        let didLoad = await waitUntil { @MainActor in store.state.isLoaded }
        #expect(didLoad)
        #expect(recorder.contains("memo(1)"))
        #expect(store.state.savedText == "기존 메모")
    }

    @Test
    func 메모가없으면_빈새메모로열린다() async {
        let (store, _) = self.makeStore(memo: { _ in .notFound })

        store.send(.start)

        let didLoad = await waitUntil { @MainActor in store.state.isLoaded }
        #expect(didLoad)
        #expect(store.state.isNew)
        #expect(!store.state.hasLoadFailure)
    }

    @Test
    func 메모읽기가실패하면_로드실패상태가된다() async {
        let (store, _) = self.makeStore(memo: { _ in throw Boom() })

        store.send(.start)

        let didFail = await waitUntil { @MainActor in store.state.hasLoadFailure }
        #expect(didFail)
        #expect(!store.state.isLoaded)
    }

    @Test
    func 실패뒤다시시도하면_메모를다시읽는다() async {
        let attempts = Locked(0)
        let saved = self.makeMemo("기존 메모")
        let (store, recorder) = self.makeStore(memo: { _ in
            let attempt = attempts.withValue { count -> Int in
                count += 1
                return count
            }
            if attempt == 1 { throw Boom() }
            return .found(saved)
        })
        store.send(.start)
        _ = await waitUntil { @MainActor in store.state.hasLoadFailure }

        store.send(.retryLoad)

        let didLoad = await waitUntil { @MainActor in store.state.isLoaded }
        #expect(didLoad)
        #expect(recorder.all.filter { $0 == "memo(1)" }.count == 2)
        #expect(store.state.savedText == "기존 메모")
        #expect(!store.state.hasLoadFailure)
    }

    @Test
    func 저장하면_입력한글로저장을요청한다() async {
        let (store, recorder) = await self.makeLoadedStore()

        store.send(.save("새 메모"))

        let didSave = await waitUntil { recorder.contains("save(1,새 메모)") }
        #expect(didSave)
    }

    @Test
    func 저장이성공하면_위임으로완료를알린다() async {
        let (store, _) = await self.makeLoadedStore()
        let finished = Locked(false)
        store.onDelegate = { action in
            if action == .didFinish {
                finished.withValue { $0 = true }
            }
        }

        store.send(.save("새 메모"))

        let didFinish = await waitUntil { finished.value }
        #expect(didFinish)
        #expect(!store.state.hasSaveFailure)
    }

    @Test
    func 저장이실패하면_저장실패상태가되고_닫히지않는다() async {
        let (store, recorder) = await self.makeLoadedStore(save: { _, _ in throw Boom() })
        let finished = Locked(false)
        store.onDelegate = { _ in finished.withValue { $0 = true } }

        store.send(.save("새 메모"))

        let didFail = await waitUntil { @MainActor in store.state.hasSaveFailure }
        #expect(didFail)
        #expect(recorder.contains("save(1,새 메모)"))
        #expect(!store.state.isSaving)
        #expect(!finished.value)
    }

    @Test
    func 화면이닫혀도_진행중인저장은끝까지간다() async {
        let gate = Gate()
        let recorder = CallRecorder()
        var store: MemoEditStore? = await self.makeLoadedStore(
            recorder: recorder,
            save: { book, text in
                await gate.wait()
                recorder.record("saveFinished(\(book.isbn),\(text),cancelled:\(Task.isCancelled))")
            }
        ).store
        weak let released = store
        store?.send(.save("새 메모"))
        await gate.waitUntilArrived()

        store = nil
        gate.open()

        #expect(released == nil)
        let didFinish = await waitUntil { recorder.contains("saveFinished(1,새 메모,cancelled:false)") }
        #expect(didFinish)
    }

    @Test
    func 상태가그대로인액션은_다시렌더하지않는다() async {
        let (store, _) = self.makeStore()
        var rendered: [Bool] = []
        let observer = StateObserver { rendered.append(store.state.hasLoadFailure) }

        store.send(.didDismissLoadFailure)
        await Task.yield()

        #expect(rendered == [false])
        withExtendedLifetime(observer) {}
    }
}

private final class CallRecorder: Sendable {
    private let calls = Locked<[String]>([])

    func record(_ call: String) {
        self.calls.withValue { $0.append(call) }
    }

    func contains(_ call: String) -> Bool {
        self.calls.value.contains(call)
    }

    var all: [String] {
        self.calls.value
    }
}
