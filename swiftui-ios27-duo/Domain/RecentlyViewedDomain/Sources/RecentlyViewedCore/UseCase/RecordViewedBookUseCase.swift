import Foundation

import DomainModels

struct RecordViewedBookUseCase: Sendable {
    let service: DefaultRecentlyViewedService

    func callAsFunction(_ book: Book) async {
        await service.record(book)
    }
}
