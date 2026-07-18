import XCTest
@testable import H5House

/// Locks down the iso projection formula used by `GameScene`:
/// `screenX = (x - z) * tileWidth / 2`
/// `screenY = (x + z) * tileHeight / 2 - y * tileHeight`
final class IsometricMathTests: XCTestCase {
    func testProjectOriginIsScreenOrigin() {
        let point = IsometricMath.project(x: 0, y: 0, z: 0, tileWidth: 64, tileHeight: 32)
        XCTAssertEqual(point.x, 0, accuracy: 0.0001)
        XCTAssertEqual(point.y, 0, accuracy: 0.0001)
    }

    func testProjectUnitXOffset() {
        // (1 - 0) * 64/2 = 32; (1 + 0) * 32/2 - 0 * 32 = 16
        let point = IsometricMath.project(x: 1, y: 0, z: 0, tileWidth: 64, tileHeight: 32)
        XCTAssertEqual(point.x, 32, accuracy: 0.0001)
        XCTAssertEqual(point.y, 16, accuracy: 0.0001)
    }
}
