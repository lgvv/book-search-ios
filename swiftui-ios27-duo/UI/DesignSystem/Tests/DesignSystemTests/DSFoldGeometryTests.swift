import SwiftUI
import Testing

@testable import DesignSystem

struct DSFoldGeometryTests {

    private let screen = CGSize(width: 951, height: 669)
    private let verticalFold = CGRect(x: 455.5, y: 0, width: 40, height: 669)
    private let margins = EdgeInsets(top: 20, leading: 20, bottom: 20, trailing: 20)

    @Test
    func 세로접힘이_가운데있으면_leading패널만남긴다() {
        let insets = DSFoldGeometry.insets(avoiding: self.verticalFold, margins: self.margins, in: self.screen)

        #expect(insets.leading == 0)
        #expect(insets.trailing == self.screen.width - 435.5)
        #expect(insets.top == 0)
        #expect(insets.bottom == 0)
    }

    @Test
    func 접힘선이_뷰의leading가장자리에걸치면_trailing쪽을쓴다() {
        let pane = CGSize(width: 455, height: 669)
        let fold = CGRect(x: -20, y: 0, width: 40, height: 669)

        let insets = DSFoldGeometry.insets(avoiding: fold, margins: self.margins, in: pane)

        #expect(insets.leading == 40)
        #expect(insets.trailing == 0)
    }

    @Test
    func 접힘선이_뷰와겹치지않으면_변화없다() {
        let pane = CGSize(width: 455, height: 669)
        let fold = CGRect(x: 500, y: 0, width: 40, height: 669)

        let insets = DSFoldGeometry.insets(avoiding: fold, margins: self.margins, in: pane)

        #expect(insets == EdgeInsets())
    }

    @Test
    func 가로접힘이면_위패널만남긴다() {
        let screen = CGSize(width: 669, height: 951)
        let fold = CGRect(x: 0, y: 455.5, width: 669, height: 40)

        let insets = DSFoldGeometry.insets(avoiding: fold, margins: self.margins, in: screen)

        #expect(insets.top == 0)
        #expect(insets.bottom == screen.height - 435.5)
        #expect(insets.leading == 0)
        #expect(insets.trailing == 0)
    }

    @Test
    func 접힘선이_뷰전체를덮으면_변화없다() {
        let pane = CGSize(width: 40, height: 669)
        let fold = CGRect(x: 0, y: 0, width: 40, height: 669)

        let insets = DSFoldGeometry.insets(avoiding: fold, margins: self.margins, in: pane)

        #expect(insets == EdgeInsets())
    }
}

struct DSFoldColumnBoundaryTests {

    private let screen = CGSize(width: 951, height: 669)

    @Test
    func 세로접힘선이면_가운데가_열경계다() {
        let fold = CGRect(x: 455.5, y: 0, width: 40, height: 669)

        #expect(DSFoldGeometry.columnBoundary(atFold: fold, in: self.screen) == 475.5)
    }

    @Test
    func 가로접힘선은_열경계가아니다() {
        let fold = CGRect(x: 0, y: 314.5, width: 951, height: 40)

        #expect(DSFoldGeometry.columnBoundary(atFold: fold, in: self.screen) == nil)
    }

    @Test
    func 뷰와겹치지않는접힘선은_무시한다() {
        let fold = CGRect(x: 1000, y: 0, width: 40, height: 669)

        #expect(DSFoldGeometry.columnBoundary(atFold: fold, in: self.screen) == nil)
    }

    @Test
    func 가운데가_뷰밖이면_무시한다() {
        let fold = CGRect(x: 940, y: 0, width: 40, height: 669)

        #expect(DSFoldGeometry.columnBoundary(atFold: fold, in: self.screen) == nil)
    }
}
