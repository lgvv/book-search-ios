import Foundation

import BookCore
import BookData
import BookDetailFeature
import DependencyResolver
import FavoriteCore
import FavoriteData
import FavoriteFeature
import ImageLoader
import ImageLoaderContainer
import MemoCore
import MemoData
import MemoFeature
import MockServer
import Networks
import NetworksInterface
import Persistence
import PersistenceInterface
import RecentSearchCore
import RecentSearchData
import RecentlyViewedCore
import RecentlyViewedData
import RecentlyViewedFeature
import RemoteConfig
import RemoteConfigInterface
import SearchFeature
import StorageCatalog

@MainActor
final class ApplicationContainer {
    let searchSceneBuilder: SearchSceneBuilder
    let favoriteSceneBuilder: FavoriteSceneBuilder
    let memoSceneBuilder: MemoSceneBuilder
    let memoEditSceneBuilder: MemoEditSceneBuilder
    let bookDetailSceneBuilder: BookDetailSceneBuilder
    let recentlyViewedSceneBuilder: RecentlyViewedSceneBuilder

    private let client: UserDefaultsClient

    let favoriteClient: FavoriteClient
    private let memoClient: MemoClient
    private let recentlyViewedClient: RecentlyViewedClient

    private var didStart = false

    init() {
        let client = UserDefaultsClient.live(suiteName: AppEnvironment.storageSuiteName)
        self.client = client

        let config = RemoteConfigClient.resolving(sources: [
            LocalOverrideSource(client: client, namespace: StorageKeys.configOverrideNamespace),
            SnapshotSource(client: client, key: StorageKeys.remoteConfigSnapshot),
        ])

        ImageLoaderContainer.bootstrap(
            dataLoader: .networks(client: .live),
            diskClient: .caches(directoryName: AppEnvironment.imageCacheDirectoryName)
        )

        let mockSession = MockServer.install(
            .init(
                storeFactory: .live,
                faultProfile: MockFaultProfile(
                    failureRate: config.value(Configs.mockWriteFailureRate)
                )
            )
        )
        let httpClient = HTTPClient.live.replacingTransport(URLSessionTransport(urlSession: mockSession))

        var values = ResolverValues()
        values[RecentSearchClientKey.self] = .liveValue(repository: makeRecentSearchRepository(client: client))

        let favoriteClient = FavoriteClient.liveValue(
            repository: makeFavoriteRepository(httpClient: httpClient, baseURL: MockServer.baseURL)
        )
        let memoClient = MemoClient.liveValue(repository: makeMemoRepository(storeFactory: .live))
        let recentlyViewedClient = RecentlyViewedClient.liveValue(
            repository: makeRecentlyViewedRepository(storeFactory: .live)
        )
        self.favoriteClient = favoriteClient
        self.memoClient = memoClient
        self.recentlyViewedClient = recentlyViewedClient

        values[BookSearchClientKey.self] = .liveValue(
            repository: makeBookRepository(
                httpClient: httpClient,
                baseURL: MockServer.baseURL,
                pageSize: config.value(Configs.searchPageSize),
                connectivity: .live(),
                savedBooks: .saved(
                    recentlyViewed: recentlyViewedClient,
                    favorite: favoriteClient,
                    memo: memoClient
                )
            )
        )

        values[FavoriteClientKey.self] = favoriteClient
        values[MemoClientKey.self] = memoClient
        values[RecentlyViewedClientKey.self] = recentlyViewedClient
        Resolver.install(values)

        self.searchSceneBuilder = SearchSceneBuilder()
        self.favoriteSceneBuilder = FavoriteSceneBuilder()
        self.memoSceneBuilder = MemoSceneBuilder()
        self.memoEditSceneBuilder = MemoEditSceneBuilder()
        self.bookDetailSceneBuilder = BookDetailSceneBuilder()
        self.recentlyViewedSceneBuilder = RecentlyViewedSceneBuilder()
    }

    func start() {
        precondition(!self.didStart, "ApplicationContainer.start()는 프로세스당 1회만 호출한다")
        self.didStart = true

        RemoteConfigFetcher.fetchForNextLaunch(client: self.client)

        Task { [favoriteClient, memoClient, recentlyViewedClient] in
            async let favorite: Void = favoriteClient.start()
            async let memo: Void = memoClient.start()
            async let recentlyViewed: Void = recentlyViewedClient.start()
            _ = await (favorite, memo, recentlyViewed)
        }
    }
}

extension SavedBookLookup {
    static func saved(
        recentlyViewed: RecentlyViewedClient,
        favorite: FavoriteClient,
        memo: MemoClient
    ) -> Self {
        SavedBookLookup { isbn in
            if let viewed = await recentlyViewed.list().first(where: { $0.book.isbn == isbn }) {
                return viewed.book
            }
            if let book = await favorite.list().first(where: { $0.isbn == isbn }) {
                return book
            }
            return (try? await memo.memo(isbn))?.memo?.book
        }
    }
}
