import Foundation

/// A cell in the build grid. `x`/`z` are the ground-plane axes, `y` is height.
struct GridCoord: Hashable {
    var x: Int
    var z: Int
    var y: Int
}

/// The player's build plot: a bounded grid of stackable blocks.
struct GridModel {
    let width: Int
    let depth: Int
    let maxHeight: Int

    private var blocks: [GridCoord: BlockType] = [:]

    init(width: Int = 9, depth: Int = 9, maxHeight: Int = 4) {
        self.width = width
        self.depth = depth
        self.maxHeight = maxHeight
    }

    func block(at coord: GridCoord) -> BlockType? {
        blocks[coord]
    }

    private func isInBounds(_ coord: GridCoord) -> Bool {
        coord.x >= 0 && coord.x < width &&
        coord.z >= 0 && coord.z < depth &&
        coord.y >= 0 && coord.y < maxHeight
    }

    /// Places a block at `coord`. Fails if out of bounds, already occupied,
    /// or floating (must rest on the ground or on top of an existing block).
    @discardableResult
    mutating func place(_ type: BlockType, at coord: GridCoord) -> Bool {
        guard isInBounds(coord), blocks[coord] == nil else { return false }
        if coord.y > 0 {
            let below = GridCoord(x: coord.x, z: coord.z, y: coord.y - 1)
            guard blocks[below] != nil else { return false }
        }
        blocks[coord] = type
        return true
    }

    @discardableResult
    mutating func remove(at coord: GridCoord) -> BlockType? {
        blocks.removeValue(forKey: coord)
    }

    /// True when every required blueprint cell holds the exact expected block type.
    func matches(_ blueprint: Blueprint) -> Bool {
        for (coord, type) in blueprint.required where blocks[coord] != type {
            return false
        }
        return true
    }

    /// Number of placed blocks that sit outside the blueprint's required cells.
    func extraBlockCount(against blueprint: Blueprint) -> Int {
        blocks.keys.filter { blueprint.required[$0] == nil }.count
    }
}
