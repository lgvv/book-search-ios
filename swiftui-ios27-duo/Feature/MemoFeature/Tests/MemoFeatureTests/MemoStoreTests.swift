import Foundation
import Testing

import DomainModels
import DependencyResolver
import FavoriteCore
import FeatureSupport
import MemoCore
import MemoFeatureInterface
import SharedFoundation
import TestSupport

@testable import MemoFeature

@MainActor
struct MemoStoreTests {

    private func makeBook(_ isbn: String) -> Book {
        Book(isbn: isbn, title: "책 \(isbn)")
    }

    private func makeMemo(_ isbn: String) -> BookMemo {
        BookMemo(book: self.makeBook(isbn), text: "메모 \(isbn)", updatedAt: Date(timeIntervalSince1970: 0))
    }

    private func makeStore(
        recorder: CallRecorder = CallRecorder(),
        memos: @escaping @Sendable () -> AsyncStream<ResourceState<[BookMemo]>> = { finishedStream() },
        favorites: @escaping @Sendable () -> AsyncStream<ResourceState<[Book]>> = { finishedStream() },
        submitAdd: (@Sendable (Book) async -> Void)? = nil
    ) -> (store: MemoStore, calls: CallRecorder) {
        let store = withResolver(from: .test) { values in
            values[MemoClientKey.self] = MemoClient(
                save: { _, _ in },
                list: { [] },
                memo: { _ in .notFound },
                observe: {
                    recorder.record("observeMemos")
                    return memos()
                },
                reload: { recorder.record("reloadMemos") },
                start: {}
            )
            values[FavoriteClientKey.self] = FavoriteClient(
                submitAdd: { book in
                    recorder.record("submitAdd(\(book.isbn))")
                    await submitAdd?(book)
                },
                submitRemove: { recorder.record("submitRemove(\($0))") },
                list: { [] },
                isFavorite: { _ in false },
                observe: {
                    recorder.record("observeFavorites")
                    return favorites()
                },
                observeFailures: { finishedStream() },
                reload: {},
                start: {}
            )
        } operation: {
            MemoStore()
        }
        return (store, recorder)
    }

    @Test
    func 화면이뜨면_메모와즐겨찾기를관찰한다() async {
        let (store, recorder) = self.makeStore()

        store.send(.start)

        let didObserve = await waitUntil {
            recorder.contains("observeMemos") && recorder.contains("observeFavorites")
        }
        #expect(didObserve)
    }

    @Test
    func 메모스트림이오면_목록이상태에담긴다() async {
        let memos = AsyncValueChannel<ResourceState<[BookMemo]>>(.loaded([self.makeMemo("1")]))
        let (store, _) = self.makeStore(memos: { memos.stream() })

        store.send(.start)

        let didLoad = await waitUntil { @MainActor in store.state.memos.value?.count == 1 }
        #expect(didLoad)
        #expect(store.state.memos == .loaded([self.makeMemo("1")]))
    }

    @Test
    func 메모로드가실패하면_실패상태로남는다() async {
        let memos = AsyncValueChannel<ResourceState<[BookMemo]>>(.failed)
        let (store, _) = self.makeStore(memos: { memos.stream() })

        store.send(.start)

        let didFail = await waitUntil { @MainActor in store.state.memos == .failed }
        #expect(didFail)
    }

    @Test
    func 즐겨찾기스트림이오면_하트가켜질책이상태에담긴다() async {
        let favorites = AsyncValueChannel<ResourceState<[Book]>>(.loaded([self.makeBook("1")]))
        let (store, _) = self.makeStore(favorites: { favorites.stream() })

        store.send(.start)

        let didLoad = await waitUntil { @MainActor in store.state.favoriteISBNs == ["1"] }
        #expect(didLoad)
    }

    @Test
    func 즐겨찾기스트림이로딩이나실패면_하트를건드리지않는다() async {
        let recorder = CallRecorder()
        let values: [ResourceState<[Book]>] = [.loaded([self.makeBook("1")]), .loading, .failed]
        let (store, _) = self.makeStore(
            recorder: recorder,
            favorites: { pullRecordingStream(values, label: "favorites", recorder: recorder) }
        )

        store.send(.start)

        let didDrain = await waitUntil { recorder.contains("favorites.pull(4)") }
        #expect(didDrain)
        #expect(store.state.favoriteISBNs == ["1"])
    }

    @Test
    func 다시시도를누르면_메모를다시읽는다() async {
        let (store, recorder) = self.makeStore()

        store.send(.retryLoad)

        let didReload = await waitUntil { recorder.contains("reloadMemos") }
        #expect(didReload)
    }

    @Test
    func 하트를누르면_즐겨찾기추가를제출한다() async {
        let (store, recorder) = self.makeStore()

        store.send(.toggleFavorite(self.makeBook("1")))

        let didSubmit = await waitUntil { recorder.contains("submitAdd(1)") }
        #expect(didSubmit)
    }

    @Test
    func 이미즐겨찾기인책의하트를누르면_제거를제출한다() async {
        let favorites = AsyncValueChannel<ResourceState<[Book]>>(.loaded([self.makeBook("1")]))
        let (store, recorder) = self.makeStore(favorites: { favorites.stream() })
        store.send(.start)
        _ = await waitUntil { @MainActor in store.state.favoriteISBNs == ["1"] }

        store.send(.toggleFavorite(self.makeBook("1")))

        let didRemove = await waitUntil { recorder.contains("submitRemove(1)") }
        #expect(didRemove)
        #expect(!(recorder.contains("submitAdd(1)")))
    }

    @Test
    func 화면이사라져도_진행중인즐겨찾기쓰기는끝까지간다() async {
        let gate = Gate()
        let recorder = CallRecorder()
        var store: MemoStore? = self.makeStore(
            recorder: recorder,
            submitAdd: { book in
                await gate.wait()
                recorder.record("submitAddFinished(\(book.isbn),cancelled:\(Task.isCancelled))")
            }
        ).store
        weak let released = store
        store?.send(.toggleFavorite(self.makeBook("1")))
        await gate.waitUntilArrived()

        store = nil
        gate.open()

        #expect(released == nil)
        let didFinish = await waitUntil { recorder.contains("submitAddFinished(1,cancelled:false)") }
        #expect(didFinish)
    }

    @Test
    func 책을고르면_위임으로알린다() {
        let (store, _) = self.makeStore()
        let selected = Locked<Book?>(nil)
        store.onDelegate = { action in
            if case let .didSelectBook(book) = action {
                selected.withValue { $0 = book }
            }
        }

        store.send(.selectBook(self.makeBook("1")))

        #expect(selected.value?.isbn == "1")
    }

    @Test
    func 상태가그대로인피드백은_다시렌더하지않는다() async {
        let recorder = CallRecorder()
        let (store, _) = self.makeStore(
            recorder: recorder,
            memos: { pullRecordingStream([.loading], label: "memos", recorder: recorder) }
        )
        var rendered: [ResourceState<[BookMemo]>] = []
        let observer = StateObserver { rendered.append(store.state.memos) }

        store.send(.start)
        _ = await waitUntil { recorder.contains("memos.pull(2)") }
        await Task.yield()

        #expect(rendered == [.loading])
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

private func finishedStream<Value>() -> AsyncStream<Value> {
    AsyncStream { $0.finish() }
}

private func pullRecordingStream<Value: Sendable>(
    _ values: [Value],
    label: String,
    recorder: CallRecorder
) -> AsyncStream<Value> {
    let index = Locked(0)
    return AsyncStream {
        let current = index.withValue { index -> Int in
            defer { index += 1 }
            return index
        }
        recorder.record("\(label).pull(\(current + 1))")
        return current < values.count ? values[current] : nil
    }
}
