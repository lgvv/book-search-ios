import Foundation

import DomainModels

struct ListMemosUseCase: Sendable {
    let service: DefaultMemoService

    func callAsFunction() async -> [BookMemo] {
        await service.list()
    }
}
