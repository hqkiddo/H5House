import Foundation

/// A target arrangement of blocks the player must recreate on their grid.
struct Blueprint {
    var required: [GridCoord: BlockType]

    /// A simple house: stone side walls, wood front/back walls with a door
    /// gap on the front face, and glass roof accents at the top corners.
    static func starterHouse(width: Int = 9, depth: Int = 9, maxHeight: Int = 4) -> Blueprint {
        var required: [GridCoord: BlockType] = [:]

        let minX = 0
        let maxX = width - 1
        let minZ = 0
        let maxZ = depth - 1
        let wallHeight = min(2, maxHeight)
        let doorX = width / 2

        for y in 0..<wallHeight {
            for x in minX...maxX {
                let isDoorGap = (y == 0 && x == doorX)
                if !isDoorGap {
                    required[GridCoord(x: x, z: minZ, y: y)] = .wood
                }
                required[GridCoord(x: x, z: maxZ, y: y)] = .wood
            }
            for z in minZ...maxZ {
                required[GridCoord(x: minX, z: z, y: y)] = .stone
                required[GridCoord(x: maxX, z: z, y: y)] = .stone
            }
        }

        let roofY = min(wallHeight, maxHeight - 1)
        for x in [minX, maxX] {
            for z in [minZ, maxZ] {
                required[GridCoord(x: x, z: z, y: roofY)] = .glass
            }
        }

        return Blueprint(required: required)
    }
}
