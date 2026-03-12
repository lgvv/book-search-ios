import Foundation

import StorageCatalog
import BookDetailFeature
import BookData
import BookCore
import FavoriteData
import FavoriteCore
import DependencyResolver
import DomainModels
import FavoriteFeature
import ImageLoader
import ImageLoaderContainer
import MemoData
import MemoCore
import MemoFeature
import MockServer
import Networks
import NetworksInterface
import Persistence
import PersistenceInterface
import RecentSearchData
import RecentSearchCore
import RecentlyViewedData
import RecentlyViewedCore
import RecentlyViewedFeature
import RemoteConfig
import RemoteConfigInterface
import SearchFeature

final class ApplicationContainer {
    let searchSceneBuilder: SearchSceneBuilder
    let favoriteSceneBuilder: FavoriteSceneBuilder
    let memoSceneBuilder: MemoSceneBuilder
    let memoEditSceneBuilder: MemoEditSceneBuilder
    let bookDetailSceneBuilder: BookDetailSceneBuilder
    let recentlyViewedSceneBuilder: RecentlyViewedSceneBuilder

    private let client: UserDefaultsClient

    let connectivity: ConnectivityClient

    let favoriteClient: FavoriteClient
    private let memoClient: MemoClient
    private let recentlyViewedClient: RecentlyViewedClient

    private var didStart = false

    init() {
        let isUITesting = AppEnvironment.isUITesting
        let suiteName = isUITesting ? AppEnvironment.storageSuiteName + ".uitest" : AppEnvironment.storageSuiteName
        if isUITesting {
            UserDefaults(suiteName: suiteName)?.removePersistentDomain(forName: suiteName)
        }
        let storeFactory: SwiftDataStoreFactory = isUITesting ? .inMemory : .live

        let client = UserDefaultsClient.live(suiteName: suiteName)
        self.client = client

        let config = RemoteConfigClient.resolving(sources: [
            LocalOverrideSource(client: client, namespace: StorageKeys.configOverrideNamespace),
            SnapshotSource(client: client, key: StorageKeys.remoteConfigSnapshot),
        ])

        ImageLoaderContainer.bootstrap(
            dataLoader: .networks(client: .live),
            diskClient: .caches(directoryName: AppEnvironment.imageCacheDirectoryName)
        )

        var serverConfiguration = MockServer.Configuration(
            storeFactory: storeFactory,
            faultProfile: MockFaultProfile(
                failureRate: config.value(Configs.mockWriteFailureRate)
            )
        )
        if isUITesting {
            serverConfiguration.latencyNanoseconds = 0
            serverConfiguration.faultProfile = AppEnvironment.uiTestingFailsWrites
                ? MockFaultProfile(failureRate: 1)
                : .disabled
        }
        let mockSession = MockServer.install(serverConfiguration)
        var transport: any HTTPTransport = URLSessionTransport(urlSession: mockSession)
        if AppEnvironment.uiTestingBookLookupOffline {
            transport = UITestingBookLookupOfflineTransport(base: transport)
        }
        let httpClient = HTTPClient.live.replacingTransport(transport)

        let connectivity = ConnectivityClient.live()
        self.connectivity = connectivity

        let favoriteClient = FavoriteClient.liveValue(
            repository: makeFavoriteRepository(httpClient: httpClient, baseURL: MockServer.baseURL)
        )
        let memoClient = MemoClient.liveValue(repository: makeMemoRepository(storeFactory: storeFactory))
        let recentlyViewedClient = RecentlyViewedClient.liveValue(
            repository: makeRecentlyViewedRepository(storeFactory: storeFactory)
        )

        var values = ResolverValues()
        values[BookSearchClientKey.self] = BookSearchClient.liveValue(
            repository: makeBookRepository(
                httpClient: httpClient,
                baseURL: MockServer.baseURL,
                pageSize: config.value(Configs.searchPageSize),
                connectivity: connectivity,
                savedBooks: .saved(
                    recentlyViewed: recentlyViewedClient,
                    favorite: favoriteClient,
                    memo: memoClient
                )
            )
        )
        .signposted(by: PerformanceSignposts.makeSignposter())
        values[RecentSearchClientKey.self] = .liveValue(repository: makeRecentSearchRepository(client: client))

        self.favoriteClient = favoriteClient
        self.memoClient = memoClient
        self.recentlyViewedClient = recentlyViewedClient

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

nonisolated extension SavedBookLookup {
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

nonisolated private struct UITestingBookLookupOfflineTransport: HTTPTransport {
    let base: any HTTPTransport

    func send(request: HTTPRequest) async throws -> HTTPResponse {
        let path = request.url.pathComponents
        if request.method == .get, path.count == 4, path[1] == "v1", path[2] == "books" {
            throw URLError(.notConnectedToInternet)
        }
        return try await self.base.send(request: request)
    }
}
