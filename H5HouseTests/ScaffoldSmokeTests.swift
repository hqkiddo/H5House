import XCTest
@testable import H5House

final class ScaffoldSmokeTests: XCTestCase {
    func testAppNameConstant() {
        XCTAssertEqual(H5HouseApp.displayName, "H5House")
    }
}
