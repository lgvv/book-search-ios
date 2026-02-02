import Foundation
import Testing

import BookDetailFeatureInterface
import DomainModels
import DependencyResolver
import FavoriteCore
import FeatureSupport
import MemoCore
import SharedFoundation
import TestSupport

@testable import BookDetailFeature

@MainActor
struct BookDetailStoreTests {

    private func makeBook(_ isbn: String) -> Book {
        Book(isbn: isbn, title: "책 \(isbn)")
    }

    private func makeMemo(_ isbn: String, _ text: String) -> BookMemo {
        BookMemo(book: self.makeBook(isbn), text: text, updatedAt: Date(timeIntervalSince1970: 0))
    }

    private func makeStore(
        isFavorite: Bool = false,
        memoText: String = "",
        recorder: CallRecorder = CallRecorder(),
        favorites: @escaping @Sendable () -> AsyncStream<ResourceState<[Book]>> = { finishedStream() },
        memos: @escaping @Sendable () -> AsyncStream<ResourceState<[BookMemo]>> = { finishedStream() },
        submitAdd: (@Sendable (Book) async -> Void)? = nil
    ) -> (store: BookDetailStore, calls: CallRecorder) {
        let payload = BookDetailPayload(book: self.makeBook("1"), isFavorite: isFavorite, memoText: memoText)
        let store = withResolver(from: .test) { values in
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
            BookDetailStore(payload: payload)
        }
        return (store, recorder)
    }

    @Test
    func 화면이뜨면_즐겨찾기와메모를관찰한다() async {
        let (store, recorder) = self.makeStore()

        store.send(.start)

        let didObserve = await waitUntil {
            recorder.contains("observeFavorites") && recorder.contains("observeMemos")
        }
        #expect(didObserve)
    }

    @Test
    func 즐겨찾기목록에이책이있으면_하트가켜진다() async {
        let favorites = AsyncValueChannel<ResourceState<[Book]>>(.loaded([self.makeBook("2"), self.makeBook("1")]))
        let (store, _) = self.makeStore(isFavorite: false, favorites: { favorites.stream() })

        store.send(.start)

        let didTurnOn = await waitUntil { @MainActor in store.state.isFavorite }
        #expect(didTurnOn)
    }

    @Test
    func 즐겨찾기목록에이책이없으면_하트가꺼진다() async {
        let favorites = AsyncValueChannel<ResourceState<[Book]>>(.loaded([self.makeBook("2")]))
        let (store, _) = self.makeStore(isFavorite: true, favorites: { favorites.stream() })

        store.send(.start)

        let didTurnOff = await waitUntil { @MainActor in !store.state.isFavorite }
        #expect(didTurnOff)
    }

    @Test
    func 즐겨찾기스트림이로딩이나실패면_하트를건드리지않는다() async {
        let recorder = CallRecorder()
        let values: [ResourceState<[Book]>] = [.loading, .failed]
        let (store, _) = self.makeStore(
            isFavorite: true,
            recorder: recorder,
            favorites: { pullRecordingStream(values, label: "favorites", recorder: recorder) }
        )

        store.send(.start)

        let didDrain = await waitUntil { recorder.contains("favorites.pull(3)") }
        #expect(didDrain)
        #expect(store.state.isFavorite)
    }

    @Test
    func 메모목록에서_이책의메모를골라담는다() async {
        let memos = AsyncValueChannel<ResourceState<[BookMemo]>>(
            .loaded([self.makeMemo("2", "다른 책 메모"), self.makeMemo("1", "이 책 메모")])
        )
        let (store, _) = self.makeStore(memos: { memos.stream() })

        store.send(.start)

        let didLoad = await waitUntil { @MainActor in store.state.memoText == "이 책 메모" }
        #expect(didLoad)
    }

    @Test
    func 메모목록에이책이없으면_빈메모가된다() async {
        let memos = AsyncValueChannel<ResourceState<[BookMemo]>>(.loaded([self.makeMemo("2", "다른 책 메모")]))
        let (store, _) = self.makeStore(memoText: "지워진 메모", memos: { memos.stream() })

        store.send(.start)

        let didClear = await waitUntil { @MainActor in store.state.memoText.isEmpty }
        #expect(didClear)
    }

    @Test
    func 메모스트림이로딩이나실패면_메모를건드리지않는다() async {
        let recorder = CallRecorder()
        let values: [ResourceState<[BookMemo]>] = [.loading, .failed]
        let (store, _) = self.makeStore(
            memoText: "기존 메모",
            recorder: recorder,
            memos: { pullRecordingStream(values, label: "memos", recorder: recorder) }
        )

        store.send(.start)

        let didDrain = await waitUntil { recorder.contains("memos.pull(3)") }
        #expect(didDrain)
        #expect(store.state.memoText == "기존 메모")
    }

    @Test
    func 꺼진하트를누르면_즐겨찾기추가를제출한다() async {
        let (store, recorder) = self.makeStore(isFavorite: false)

        store.send(.toggleFavorite)

        let didSubmit = await waitUntil { recorder.contains("submitAdd(1)") }
        #expect(didSubmit)
    }

    @Test
    func 켜진하트를누르면_즐겨찾기제거를제출한다() async {
        let (store, recorder) = self.makeStore(isFavorite: true)

        store.send(.toggleFavorite)

        let didSubmit = await waitUntil { recorder.contains("submitRemove(1)") }
        #expect(didSubmit)
        #expect(!(recorder.contains("submitAdd(1)")))
    }

    @Test
    func 화면이사라져도_진행중인즐겨찾기쓰기는끝까지간다() async {
        let gate = Gate()
        let recorder = CallRecorder()
        var store: BookDetailStore? = self.makeStore(
            recorder: recorder,
            submitAdd: { book in
                await gate.wait()
                recorder.record("submitAddFinished(\(book.isbn),cancelled:\(Task.isCancelled))")
            }
        ).store
        weak let released = store
        store?.send(.toggleFavorite)
        await gate.waitUntilArrived()

        store = nil
        gate.open()

        #expect(released == nil)
        let didFinish = await waitUntil { recorder.contains("submitAddFinished(1,cancelled:false)") }
        #expect(didFinish)
    }

    @Test
    func 메모편집을누르면_위임으로이책을넘긴다() {
        let (store, _) = self.makeStore()
        let requested = Locked<Book?>(nil)
        store.onDelegate = { action in
            if case let .didRequestMemoEdit(book) = action {
                requested.withValue { $0 = book }
            }
        }

        store.send(.editMemo)

        #expect(requested.value?.isbn == "1")
    }

    @Test
    func 상태가그대로인피드백은_다시렌더하지않는다() async {
        let recorder = CallRecorder()
        let (store, _) = self.makeStore(
            isFavorite: false,
            recorder: recorder,
            favorites: { pullRecordingStream([.loaded([])], label: "favorites", recorder: recorder) }
        )
        var rendered: [Bool] = []
        let observer = StateObserver { rendered.append(store.state.isFavorite) }

        store.send(.start)
        _ = await waitUntil { recorder.contains("favorites.pull(2)") }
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
