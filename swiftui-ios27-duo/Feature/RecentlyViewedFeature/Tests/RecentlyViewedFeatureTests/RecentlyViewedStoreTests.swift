import Foundation
import Testing

import DomainModels
import DependencyResolver
import FavoriteCore
import FeatureSupport
import MemoCore
import RecentlyViewedCore
import RecentlyViewedFeatureInterface
import SharedFoundation
import TestSupport

@testable import RecentlyViewedFeature

@MainActor
struct RecentlyViewedStoreTests {

    private func makeBook(_ isbn: String) -> Book {
        Book(isbn: isbn, title: "책 \(isbn)")
    }

    private func makeViewed(_ isbn: String) -> ViewedBook {
        ViewedBook(book: self.makeBook(isbn), viewedAt: Date(timeIntervalSince1970: 0))
    }

    private func makeMemo(_ isbn: String) -> BookMemo {
        BookMemo(book: self.makeBook(isbn), text: "메모 \(isbn)", updatedAt: Date(timeIntervalSince1970: 0))
    }

    private func makeStore(
        recorder: CallRecorder = CallRecorder(),
        items: @escaping @Sendable () -> AsyncStream<ResourceState<[ViewedBook]>> = { finishedStream() },
        favorites: @escaping @Sendable () -> AsyncStream<ResourceState<[Book]>> = { finishedStream() },
        memos: @escaping @Sendable () -> AsyncStream<ResourceState<[BookMemo]>> = { finishedStream() },
        remove: (@Sendable (String) async -> Void)? = nil
    ) -> (store: RecentlyViewedStore, calls: CallRecorder) {
        let store = withResolver(from: .test) { values in
            values[RecentlyViewedClientKey.self] = RecentlyViewedClient(
                record: { recorder.record("record(\($0.isbn))") },
                list: { [] },
                remove: { isbn in
                    recorder.record("remove(\(isbn))")
                    await remove?(isbn)
                },
                clear: { recorder.record("clear") },
                observe: {
                    recorder.record("observeItems")
                    return items()
                },
                reload: { recorder.record("reloadItems") },
                start: {}
            )
            values[FavoriteClientKey.self] = FavoriteClient(
                submitAdd: { _ in },
                submitRemove: { _ in },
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
            values[MemoClientKey.self] = MemoClient(
                save: { _, _ in },
                list: { [] },
                memo: { _ in .notFound },
                observe: {
                    recorder.record("observeMemos")
                    return memos()
                },
                reload: {},
                start: {}
            )
        } operation: {
            RecentlyViewedStore()
        }
        return (store, recorder)
    }

    @Test
    func 화면이뜨면_목록과즐겨찾기와메모를관찰한다() async {
        let (store, recorder) = self.makeStore()

        store.send(.start)

        let didObserve = await waitUntil {
            recorder.contains("observeItems")
                && recorder.contains("observeFavorites")
                && recorder.contains("observeMemos")
        }
        #expect(didObserve)
    }

    @Test
    func 목록스트림이오면_목록이상태에담긴다() async {
        let items = AsyncValueChannel<ResourceState<[ViewedBook]>>(.loaded([self.makeViewed("1")]))
        let (store, _) = self.makeStore(items: { items.stream() })

        store.send(.start)

        let didLoad = await waitUntil { @MainActor in store.state.items.value?.count == 1 }
        #expect(didLoad)
        #expect(store.state.items == .loaded([self.makeViewed("1")]))
    }

    @Test
    func 목록로드가실패하면_실패상태로남는다() async {
        let items = AsyncValueChannel<ResourceState<[ViewedBook]>>(.failed)
        let (store, _) = self.makeStore(items: { items.stream() })

        store.send(.start)

        let didFail = await waitUntil { @MainActor in store.state.items == .failed }
        #expect(didFail)
    }

    @Test
    func 즐겨찾기와메모스트림이오면_하트와배지대상이상태에담긴다() async {
        let favorites = AsyncValueChannel<ResourceState<[Book]>>(.loaded([self.makeBook("1")]))
        let memos = AsyncValueChannel<ResourceState<[BookMemo]>>(.loaded([self.makeMemo("2")]))
        let (store, _) = self.makeStore(
            favorites: { favorites.stream() },
            memos: { memos.stream() }
        )

        store.send(.start)

        let didLoad = await waitUntil { @MainActor in
            store.state.favoriteISBNs == ["1"] && store.state.memoISBNs == ["2"]
        }
        #expect(didLoad)
    }

    @Test
    func 즐겨찾기나메모스트림이로딩이나실패면_하트와배지를건드리지않는다() async {
        let recorder = CallRecorder()
        let favoriteValues: [ResourceState<[Book]>] = [.loaded([self.makeBook("1")]), .loading, .failed]
        let memoValues: [ResourceState<[BookMemo]>] = [.loaded([self.makeMemo("2")]), .loading, .failed]
        let (store, _) = self.makeStore(
            recorder: recorder,
            favorites: { pullRecordingStream(favoriteValues, label: "favorites", recorder: recorder) },
            memos: { pullRecordingStream(memoValues, label: "memos", recorder: recorder) }
        )

        store.send(.start)

        let didDrain = await waitUntil {
            recorder.contains("favorites.pull(4)") && recorder.contains("memos.pull(4)")
        }
        #expect(didDrain)
        #expect(store.state.favoriteISBNs == ["1"])
        #expect(store.state.memoISBNs == ["2"])
    }

    @Test
    func 다시시도를누르면_목록을다시읽는다() async {
        let (store, recorder) = self.makeStore()

        store.send(.retryLoad)

        let didReload = await waitUntil { recorder.contains("reloadItems") }
        #expect(didReload)
    }

    @Test
    func 항목을지우면_삭제를요청한다() async {
        let (store, recorder) = self.makeStore()

        store.send(.removeItem(isbn: "1"))

        let didRemove = await waitUntil { recorder.contains("remove(1)") }
        #expect(didRemove)
    }

    @Test
    func 전체지우기를확인하면_전체삭제를요청한다() async {
        let (store, recorder) = self.makeStore()

        store.send(.confirmClearAll)

        let didClear = await waitUntil { recorder.contains("clear") }
        #expect(didClear)
    }

    @Test
    func 화면이사라져도_진행중인삭제는끝까지간다() async {
        let gate = Gate()
        let recorder = CallRecorder()
        var store: RecentlyViewedStore? = self.makeStore(
            recorder: recorder,
            remove: { isbn in
                await gate.wait()
                recorder.record("removeFinished(\(isbn),cancelled:\(Task.isCancelled))")
            }
        ).store
        weak let released = store
        store?.send(.removeItem(isbn: "1"))
        await gate.waitUntilArrived()

        store = nil
        gate.open()

        #expect(released == nil)
        let didFinish = await waitUntil { recorder.contains("removeFinished(1,cancelled:false)") }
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
            items: { pullRecordingStream([.loading], label: "items", recorder: recorder) }
        )
        var rendered: [ResourceState<[ViewedBook]>] = []
        let observer = StateObserver { rendered.append(store.state.items) }

        store.send(.start)
        _ = await waitUntil { recorder.contains("items.pull(2)") }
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
