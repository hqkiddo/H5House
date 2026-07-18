import SpriteKit
import UIKit

/// Programmatic block palette — no external art assets.
extension BlockType {
    var color: SKColor {
        switch self {
        case .dirt: return SKColor(red: 0.55, green: 0.36, blue: 0.20, alpha: 1)
        case .wood: return SKColor(red: 0.80, green: 0.62, blue: 0.35, alpha: 1)
        case .stone: return SKColor(red: 0.58, green: 0.59, blue: 0.61, alpha: 1)
        case .glass: return SKColor(red: 0.62, green: 0.85, blue: 0.93, alpha: 0.85)
        }
    }
}

/// Isometric block-builder scene: tap to place/remove blocks against a ghost
/// blueprint outline, drag to pan the camera, race a countdown timer.
final class GameScene: SKScene {
    private let tileWidth: CGFloat = 64
    private let tileHeight: CGFloat = 32

    private let blueprint: Blueprint
    private var grid: GridModel
    private let bridge: GameSceneBridge

    /// Toggle from the host view to reflect `AppModel.hapticsEnabled`.
    var hapticsEnabled: Bool = true

    private let originNode = SKNode()
    private let panNode = SKNode()
    private let groundNode = SKNode()
    private let worldNode = SKNode()

    private var isGamePaused = false
    private var isFinished = false
    private var lastUpdateTime: TimeInterval?

    private var dragStartLocation: CGPoint?
    private var dragStartPanPosition: CGPoint = .zero
    private var dragDistance: CGFloat = 0
    private let panThreshold: CGFloat = 8

    init(bridge: GameSceneBridge, grid: GridModel = GridModel(), blueprint: Blueprint = .starterHouse()) {
        self.bridge = bridge
        self.grid = grid
        self.blueprint = blueprint
        super.init(size: CGSize(width: 1, height: 1))
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func didMove(to view: SKView) {
        scaleMode = .resizeFill
        backgroundColor = SKColor(red: 0.53, green: 0.80, blue: 0.92, alpha: 1)
        isUserInteractionEnabled = true

        addChild(originNode)
        originNode.addChild(panNode)
        panNode.addChild(groundNode)
        panNode.addChild(worldNode)

        updateOrigin()
        rebuildGround()
        rebuildWorld()
    }

    override func didChangeSize(_ oldSize: CGSize) {
        updateOrigin()
    }

    private func updateOrigin() {
        originNode.position = CGPoint(x: size.width / 2, y: size.height * 0.64)
    }

    // MARK: - Pause

    func setExternallyPaused(_ paused: Bool) {
        isGamePaused = paused
        isPaused = paused
        if paused {
            lastUpdateTime = nil
        }
    }

    // MARK: - Timer

    override func update(_ currentTime: TimeInterval) {
        guard !isFinished, !isGamePaused else {
            lastUpdateTime = nil
            return
        }
        defer { lastUpdateTime = currentTime }
        guard let last = lastUpdateTime else { return }

        let dt = currentTime - last
        bridge.timeRemaining = max(0, bridge.timeRemaining - dt)
        recomputeLiveScore()
        if bridge.timeRemaining <= 0 {
            finish()
        }
    }

    // MARK: - Geometry

    private func screenPosition(x: Int, y: Int, z: Int) -> CGPoint {
        let iso = IsometricMath.project(
            x: Double(x), y: Double(y), z: Double(z),
            tileWidth: Double(tileWidth), tileHeight: Double(tileHeight)
        )
        return CGPoint(x: iso.x, y: -iso.y)
    }

    private func depthKey(x: Int, z: Int, y: Int) -> CGFloat {
        CGFloat((x + z) * 10 + y)
    }

    // MARK: - Ground

    private func rebuildGround() {
        groundNode.removeAllChildren()
        for x in 0..<grid.width {
            for z in 0..<grid.depth {
                let tile = makeGroundTile(x: x, z: z)
                tile.position = screenPosition(x: x, y: 0, z: z)
                tile.zPosition = -100_000 + depthKey(x: x, z: z, y: 0)
                tile.name = "ground"
                tile.userData = NSMutableDictionary(dictionary: ["x": x, "z": z])
                groundNode.addChild(tile)
            }
        }
    }

    private func makeGroundTile(x: Int, z: Int) -> SKShapeNode {
        let halfW = tileWidth / 2
        let halfH = tileHeight / 2
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 0, y: halfH))
        path.addLine(to: CGPoint(x: halfW, y: 0))
        path.addLine(to: CGPoint(x: 0, y: -halfH))
        path.addLine(to: CGPoint(x: -halfW, y: 0))
        path.closeSubpath()

        let tile = SKShapeNode(path: path)
        let isLight = (x + z).isMultiple(of: 2)
        tile.fillColor = isLight
            ? SKColor(red: 0.47, green: 0.72, blue: 0.35, alpha: 1)
            : SKColor(red: 0.41, green: 0.65, blue: 0.31, alpha: 1)
        tile.strokeColor = SKColor(red: 0.33, green: 0.53, blue: 0.25, alpha: 1)
        tile.lineWidth = 0.5
        return tile
    }

    // MARK: - Blocks + ghosts

    private func allOccupiedCoords() -> [GridCoord] {
        var result: [GridCoord] = []
        for x in 0..<grid.width {
            for z in 0..<grid.depth {
                for y in 0..<grid.maxHeight {
                    let coord = GridCoord(x: x, z: z, y: y)
                    if grid.block(at: coord) != nil {
                        result.append(coord)
                    }
                }
            }
        }
        return result
    }

    private func rebuildWorld() {
        worldNode.removeAllChildren()

        for coord in allOccupiedCoords() {
            guard let type = grid.block(at: coord) else { continue }
            let node = makeCubeNode(baseColor: type.color, ghost: false)
            node.position = screenPosition(x: coord.x, y: coord.y + 1, z: coord.z)
            node.zPosition = depthKey(x: coord.x, z: coord.z, y: coord.y)
            node.name = "block"
            node.userData = NSMutableDictionary(dictionary: ["x": coord.x, "y": coord.y, "z": coord.z])
            worldNode.addChild(node)
        }

        for (coord, type) in blueprint.required where grid.block(at: coord) != type {
            let node = makeCubeNode(baseColor: type.color, ghost: true)
            node.position = screenPosition(x: coord.x, y: coord.y + 1, z: coord.z)
            node.zPosition = depthKey(x: coord.x, z: coord.z, y: coord.y) + 0.5
            worldNode.addChild(node)
        }
    }

    private func makeCubeNode(baseColor: SKColor, ghost: Bool) -> SKNode {
        let halfW = tileWidth / 2
        let halfH = tileHeight / 2

        let top = CGPoint(x: 0, y: halfH)
        let left = CGPoint(x: -halfW, y: 0)
        let right = CGPoint(x: halfW, y: 0)
        let front = CGPoint(x: 0, y: -halfH)
        let leftBottom = CGPoint(x: -halfW, y: -tileHeight)
        let rightBottom = CGPoint(x: halfW, y: -tileHeight)
        let frontBottom = CGPoint(x: 0, y: -halfH - tileHeight)

        func face(_ points: [CGPoint]) -> SKShapeNode {
            let path = CGMutablePath()
            path.move(to: points[0])
            for point in points.dropFirst() { path.addLine(to: point) }
            path.closeSubpath()
            return SKShapeNode(path: path)
        }

        let topFace = face([top, right, front, left])
        let leftFace = face([left, front, frontBottom, leftBottom])
        let rightFace = face([right, front, frontBottom, rightBottom])

        if ghost {
            topFace.fillColor = baseColor.withAlphaComponent(0.16)
            leftFace.fillColor = baseColor.withAlphaComponent(0.10)
            rightFace.fillColor = baseColor.withAlphaComponent(0.13)
            for shape in [topFace, leftFace, rightFace] {
                shape.strokeColor = baseColor.withAlphaComponent(0.85)
                shape.lineWidth = 1.5
            }
        } else {
            topFace.fillColor = baseColor
            leftFace.fillColor = shaded(baseColor, 0.55)
            rightFace.fillColor = shaded(baseColor, 0.75)
            for shape in [topFace, leftFace, rightFace] {
                shape.strokeColor = shaded(baseColor, 0.35)
                shape.lineWidth = 0.5
            }
        }

        let container = SKNode()
        container.addChild(leftFace)
        container.addChild(rightFace)
        container.addChild(topFace)
        return container
    }

    private func shaded(_ color: SKColor, _ factor: CGFloat) -> SKColor {
        var h: CGFloat = 0, s: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        color.getHue(&h, saturation: &s, brightness: &b, alpha: &a)
        return SKColor(hue: h, saturation: s, brightness: max(0, min(1, b * factor)), alpha: a)
    }

    // MARK: - Touch handling (tap to place/remove, drag to pan)

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        dragStartLocation = touch.location(in: self)
        dragStartPanPosition = panNode.position
        dragDistance = 0
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, let start = dragStartLocation else { return }
        let location = touch.location(in: self)
        let dx = location.x - start.x
        let dy = location.y - start.y
        dragDistance = max(dragDistance, hypot(dx, dy))
        if dragDistance > panThreshold {
            panNode.position = CGPoint(x: dragStartPanPosition.x + dx, y: dragStartPanPosition.y + dy)
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, dragStartLocation != nil else { return }
        let location = touch.location(in: self)
        if dragDistance <= panThreshold {
            handleTap(at: location)
        }
        dragStartLocation = nil
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        dragStartLocation = nil
    }

    private func hitTestBlock(at point: CGPoint) -> GridCoord? {
        let candidates = nodes(at: point).filter { $0.name == "block" }
        guard let top = candidates.max(by: { $0.zPosition < $1.zPosition }) else { return nil }
        guard let data = top.userData,
              let x = data["x"] as? Int, let y = data["y"] as? Int, let z = data["z"] as? Int else {
            return nil
        }
        return GridCoord(x: x, z: z, y: y)
    }

    private func hitTestGround(at point: CGPoint) -> (x: Int, z: Int)? {
        guard let tile = nodes(at: point).first(where: { $0.name == "ground" }) else { return nil }
        guard let data = tile.userData, let x = data["x"] as? Int, let z = data["z"] as? Int else { return nil }
        return (x, z)
    }

    private func handleTap(at point: CGPoint) {
        guard !isFinished, !isGamePaused else { return }

        let tappedBlock = hitTestBlock(at: point)

        if bridge.isDigMode {
            guard let coord = tappedBlock, grid.remove(at: coord) != nil else { return }
            triggerHaptic()
            rebuildWorld()
            recomputeLiveScore()
            checkWinCondition()
            return
        }

        var target: GridCoord?
        if let coord = tappedBlock {
            target = GridCoord(x: coord.x, z: coord.z, y: coord.y + 1)
        } else if let ground = hitTestGround(at: point) {
            target = GridCoord(x: ground.x, z: ground.z, y: 0)
        }

        guard let target, grid.place(bridge.selectedBlock, at: target) else { return }
        triggerHaptic()
        rebuildWorld()
        recomputeLiveScore()
        checkWinCondition()
    }

    private func triggerHaptic() {
        guard hapticsEnabled else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    private func triggerFinishHaptic(won: Bool) {
        guard hapticsEnabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(won ? .success : .warning)
    }

    // MARK: - Scoring / finish

    private func computeResult() -> (score: Int, won: Bool) {
        var correct = 0
        for (coord, type) in blueprint.required where grid.block(at: coord) == type {
            correct += 1
        }
        let wrong = blueprint.required.count - correct
        let extras = grid.extraBlockCount(against: blueprint)
        let score = ScoreCalculator.score(
            correctCells: correct,
            wrongCells: wrong,
            extras: extras,
            timeRemaining: bridge.timeRemaining
        )
        return (score, grid.matches(blueprint))
    }

    private func recomputeLiveScore() {
        bridge.score = computeResult().score
    }

    private func checkWinCondition() {
        if grid.matches(blueprint) {
            finish()
        }
    }

    private func finish() {
        guard !isFinished else { return }
        isFinished = true
        let result = computeResult()
        bridge.score = result.score
        triggerFinishHaptic(won: result.won)
        bridge.onFinished?(result.won, result.score)
    }
}
