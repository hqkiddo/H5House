import CoreGraphics

/// Pure isometric projection math shared by `GameScene`'s rendering and hit-testing.
struct IsometricMath {
    /// Projects a 3D grid point `(x, y, z)` — where `y` is height — onto 2D screen space.
    ///
    /// - `screenX = (x - z) * tileWidth / 2`
    /// - `screenY = (x + z) * tileHeight / 2 - y * tileHeight`
    static func project(x: Double, y: Double, z: Double, tileWidth: Double, tileHeight: Double) -> CGPoint {
        let screenX = (x - z) * tileWidth / 2
        let screenY = (x + z) * tileHeight / 2 - y * tileHeight
        return CGPoint(x: screenX, y: screenY)
    }
}
