import Foundation

import DomainModels

nonisolated struct ListMemosUseCase: Sendable {
    let service: DefaultMemoService

    func callAsFunction() async -> [BookMemo] {
        await service.list()
    }
}
