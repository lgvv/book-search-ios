import Foundation
import Testing

import NetworksInterface

struct HTTPResponseTests {

    private struct Item: Decodable, Equatable {
        let title: String
    }

    private func response(body: Data?) -> HTTPResponse {
        HTTPResponse(
            requestURL: URL(string: "https://api.booksearch.dev/books")!,
            statusCode: 200,
            headers: [:],
            body: body
        )
    }

    @Test
    func 본문이있으면_요청한타입으로디코딩한다() throws {
        let sut = self.response(body: Data(#"{"title":"파친코"}"#.utf8))

        #expect(try sut.decode(Item.self) == Item(title: "파친코"))
    }

    @Test
    func 본문이없으면_디코딩은missingResponseData를던진다() {
        let sut = self.response(body: nil)

        do {
            _ = try sut.decode(Item.self)
            Issue.record("본문이 없으면 던져야 함")
        } catch HTTPClientError.missingResponseData {
        } catch {
            Issue.record("다른 오류: \(error)")
        }
    }

    @Test
    func bodyString은_본문을문자열로돌려주고_본문이없으면nil이다() {
        #expect(self.response(body: Data("안녕".utf8)).bodyString() == "안녕")
        #expect(self.response(body: nil).bodyString() == nil)
    }

    @Test
    func jsonObject는_JSON이면객체를_본문이없으면nil을돌려준다() throws {
        let object = try self.response(body: Data(#"{"count":2}"#.utf8)).jsonObject() as? [String: Int]

        #expect(object == ["count": 2])
        #expect(try self.response(body: nil).jsonObject() == nil)
    }

    @Test
    func jsonObject는_JSON이아니면던진다() {
        #expect(throws: (any Error).self) {
            try self.response(body: Data("not json".utf8)).jsonObject()
        }
    }

    @Test
    func prettyPrintedJSON은_JSON이아니면nil이다() {
        #expect(self.response(body: Data("not json".utf8)).prettyPrintedJSON() == nil)
        #expect(self.response(body: nil).prettyPrintedJSON() == nil)
    }

    @Test
    func prettyPrintedJSON은_들여쓴JSON을돌려준다() throws {
        let pretty = try #require(self.response(body: Data(#"{"a":1}"#.utf8)).prettyPrintedJSON())

        #expect(pretty.contains("\n"))
        #expect(pretty.contains(#""a" : 1"#))
    }

    @Test
    func DataResponseDecoder는_Data를그대로돌려준다() throws {
        let data = Data([0x01, 0x02])

        #expect(try DataResponseDecoder().decode(Data.self, from: data) == data)
    }

    @Test
    func DataResponseDecoder는_Data가아닌타입을요청하면decodingFailed를던진다() {
        let data = Data("x".utf8)

        do {
            _ = try DataResponseDecoder().decode(Item.self, from: data)
            Issue.record("Data가 아니면 던져야 함")
        } catch let HTTPClientError.decodingFailed(_, failedData) {
            #expect(failedData == data, "실패한 원본 데이터를 함께 넘겨야 함")
        } catch {
            Issue.record("다른 오류: \(error)")
        }
    }
}
