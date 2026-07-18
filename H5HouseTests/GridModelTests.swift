import XCTest
@testable import H5House

final class GridModelTests: XCTestCase {
    func testDefaultPlotDimensions() {
        let grid = GridModel()
        XCTAssertEqual(grid.width, 9)
        XCTAssertEqual(grid.depth, 9)
        XCTAssertEqual(grid.maxHeight, 4)
    }

    func testPlaceOnGroundSucceeds() {
        var grid = GridModel()
        let coord = GridCoord(x: 0, z: 0, y: 0)
        XCTAssertTrue(grid.place(.dirt, at: coord))
        XCTAssertEqual(grid.block(at: coord), .dirt)
    }

    func testPlaceOutOfBoundsFails() {
        var grid = GridModel(width: 9, depth: 9, maxHeight: 4)
        XCTAssertFalse(grid.place(.dirt, at: GridCoord(x: -1, z: 0, y: 0)))
        XCTAssertFalse(grid.place(.dirt, at: GridCoord(x: 9, z: 0, y: 0)))
        XCTAssertFalse(grid.place(.dirt, at: GridCoord(x: 0, z: 9, y: 0)))
        XCTAssertFalse(grid.place(.dirt, at: GridCoord(x: 0, z: 0, y: 4)))
        XCTAssertFalse(grid.place(.dirt, at: GridCoord(x: 0, z: 0, y: -1)))
    }

    func testCannotPlaceAboveEmptyCell() {
        var grid = GridModel()
        let floating = GridCoord(x: 2, z: 2, y: 1)
        XCTAssertFalse(grid.place(.wood, at: floating))
        XCTAssertNil(grid.block(at: floating))
    }

    func testCanPlaceOnTopOfExistingBlock() {
        var grid = GridModel()
        let base = GridCoord(x: 2, z: 2, y: 0)
        let above = GridCoord(x: 2, z: 2, y: 1)
        XCTAssertTrue(grid.place(.stone, at: base))
        XCTAssertTrue(grid.place(.wood, at: above))
        XCTAssertEqual(grid.block(at: above), .wood)
    }

    func testCannotPlaceOnAlreadyOccupiedCell() {
        var grid = GridModel()
        let coord = GridCoord(x: 3, z: 3, y: 0)
        XCTAssertTrue(grid.place(.dirt, at: coord))
        XCTAssertFalse(grid.place(.stone, at: coord))
        XCTAssertEqual(grid.block(at: coord), .dirt)
    }

    func testRemoveReturnsBlockTypeAndClearsCell() {
        var grid = GridModel()
        let coord = GridCoord(x: 1, z: 1, y: 0)
        _ = grid.place(.glass, at: coord)
        let removed = grid.remove(at: coord)
        XCTAssertEqual(removed, .glass)
        XCTAssertNil(grid.block(at: coord))
    }

    func testRemoveOnEmptyCellReturnsNil() {
        var grid = GridModel()
        XCTAssertNil(grid.remove(at: GridCoord(x: 5, z: 5, y: 0)))
    }

    func testMatchesBlueprintTrueWhenAllRequiredCellsPlacedCorrectly() {
        var grid = GridModel()
        let blueprint = Blueprint(required: [
            GridCoord(x: 0, z: 0, y: 0): .stone,
            GridCoord(x: 1, z: 0, y: 0): .wood
        ])
        XCTAssertTrue(grid.place(.stone, at: GridCoord(x: 0, z: 0, y: 0)))
        XCTAssertTrue(grid.place(.wood, at: GridCoord(x: 1, z: 0, y: 0)))
        XCTAssertTrue(grid.matches(blueprint))
    }

    func testMatchesBlueprintFalseWhenCellMissing() {
        let grid = GridModel()
        let blueprint = Blueprint(required: [
            GridCoord(x: 0, z: 0, y: 0): .stone
        ])
        XCTAssertFalse(grid.matches(blueprint))
    }

    func testMatchesBlueprintFalseWhenWrongType() {
        var grid = GridModel()
        let blueprint = Blueprint(required: [
            GridCoord(x: 0, z: 0, y: 0): .stone
        ])
        XCTAssertTrue(grid.place(.dirt, at: GridCoord(x: 0, z: 0, y: 0)))
        XCTAssertFalse(grid.matches(blueprint))
    }

    func testExtraBlockCountCountsCellsNotInBlueprint() {
        var grid = GridModel()
        let blueprint = Blueprint(required: [
            GridCoord(x: 0, z: 0, y: 0): .stone
        ])
        XCTAssertTrue(grid.place(.stone, at: GridCoord(x: 0, z: 0, y: 0)))
        XCTAssertTrue(grid.place(.dirt, at: GridCoord(x: 4, z: 4, y: 0)))
        XCTAssertTrue(grid.place(.dirt, at: GridCoord(x: 5, z: 5, y: 0)))
        XCTAssertEqual(grid.extraBlockCount(against: blueprint), 2)
    }

    func testStarterHouseIsNonEmptyAndHasDoorGap() {
        let blueprint = Blueprint.starterHouse(width: 9, depth: 9, maxHeight: 4)
        XCTAssertFalse(blueprint.required.isEmpty)

        let frontFaceCells = blueprint.required.keys.filter { $0.z == 0 && $0.y == 0 }
        let doorGapExists = (0..<9).contains { x in
            !frontFaceCells.contains(where: { $0.x == x })
        }
        XCTAssertTrue(doorGapExists, "starterHouse should have at least one missing wall cell on the front face for a door")
    }
}
