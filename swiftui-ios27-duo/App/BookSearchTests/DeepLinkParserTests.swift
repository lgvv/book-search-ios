import Foundation
import Testing

@testable import BookSearch

struct DeepLinkParserTests {

    private let hosts: Set<String> = ["booksearch.app", "www.booksearch.app"]

    private func parse(_ string: String) -> DeepLink? {
        guard let url = URL(string: string) else { return nil }
        return DeepLinkParser.standard(universalLinkHosts: self.hosts).parse(url)
    }

    @Test
    func 자체스킴의도서링크를_상세로해석한다() {
        #expect(self.parse("booksearch://book/9788937400018") == .book(isbn: "9788937400018"))
    }

    @Test
    func 자체스킴의메모링크를_메모목록으로해석한다() {
        #expect(self.parse("booksearch://memo") == .memoList)
    }

    @Test
    func 모르는스킴은_해석하지않는다() {
        #expect(self.parse("unknownscheme://book/9788937400018") == nil)
    }

    @Test
    func 카카오링크의쿼리ISBN을_상세로해석한다() {
        #expect(self.parse("kakaolink://book?isbn=9788937400018") == .book(isbn: "9788937400018"))
    }

    @Test
    func 허용호스트의링크만_해석한다() {
        #expect(self.parse("https://booksearch.app/book/9788937400018") == .book(isbn: "9788937400018"))
        #expect(self.parse("https://evil.example.com/book/9788937400018") == nil)
    }

    @Test
    func 호스트대소문자는_무시한다() {
        #expect(self.parse("https://BookSearch.App/book/9788937400018") == .book(isbn: "9788937400018"))
    }

    @Test
    func ISBN13숫자13자리를_통과시킨다() {
        #expect(self.parse("booksearch://book/9788937400018") == .book(isbn: "9788937400018"))
    }

    @Test
    func ISBN10의체크문자X를_허용한다() {
        #expect(self.parse("booksearch://book/897332472X") == .book(isbn: "897332472X"))
    }

    @Test
    func 하이픈이있어도_걷어내고통과시킨다() {
        #expect(self.parse("booksearch://book/978-89-374-0001-8") == .book(isbn: "9788937400018"))
    }

    @Test
    func 자리수가맞지않으면_해석하지않는다() {
        #expect(self.parse("booksearch://book/12345") == nil)
    }

    @Test
    func 숫자가아닌13자리는_해석하지않는다() {
        #expect(self.parse("booksearch://book/97889374000AB") == nil)
    }

    @Test
    func 경로주입시도를_걸러낸다() {
        #expect(self.parse("booksearch://book/../admin") == nil)
        #expect(self.parse("booksearch://book/9788937400018%2F..%2Fadmin") == nil)
    }

    @Test
    func 앞선파서가해석하면_뒤는보지않는다() {
        #expect(self.parse("booksearch://memo") == .memoList)
    }
}
