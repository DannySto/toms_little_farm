import StoreKitTest
import XCTest
@testable import MijnKleineBoerderij

final class GameAccessTests: XCTestCase {
    @MainActor
    func testOnlyAppleCatchingIsFree() {
        let access = GameAccess()
        XCTAssertTrue(access.allows(.western(.apples)))
        XCTAssertEqual(Activity.allCases.count + EastGame.allCases.count, 11)
        for game in Activity.allCases where game != .apples {
            XCTAssertFalse(access.allows(.western(game)))
        }
        for game in EastGame.allCases {
            XCTAssertFalse(access.allows(.eastern(game)))
        }
    }

    @MainActor
    func testPurchaseAndRestore() async throws {
        let configuration = try XCTUnwrap(Bundle(for: Self.self).url(forResource: "AllGames", withExtension: "storekit"))
        let session = try SKTestSession(contentsOf: configuration)
        session.resetToDefaultState()
        session.disableDialogs = true
        session.clearTransactions()
        defer { session.clearTransactions() }

        let access = GameAccess()
        await access.loadProduct()
        let product = try XCTUnwrap(access.product)
        XCTAssertEqual(product.id, GameAccess.productID)
        await access.purchase()
        XCTAssertTrue(access.hasFullAccess)

        let freshAccess = GameAccess()
        await freshAccess.refresh()
        XCTAssertTrue(freshAccess.hasFullAccess)

        let restoredAccess = GameAccess()
        await restoredAccess.restore()
        XCTAssertTrue(restoredAccess.hasFullAccess)
        for game in Activity.allCases {
            XCTAssertTrue(restoredAccess.allows(.western(game)))
        }
        for game in EastGame.allCases {
            XCTAssertTrue(restoredAccess.allows(.eastern(game)))
        }
    }
}
