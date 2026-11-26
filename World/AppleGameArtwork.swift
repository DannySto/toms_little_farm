import SpriteKit

/// Keep the planted feet on one baseline while the orchard visitors walk and eat.
@MainActor final class AppleEatingAnimal: SKNode {
    private let figure = SKNode()
    private let upright = SKSpriteNode()
    private let lowered = SKSpriteNode()
    private let walkFrames: [SKTexture]
    private let eatFrames: [SKTexture]

    let species: AppleVisit.Species
    let loweredMouth: CGPoint
    var mouthInScene: CGPoint { figure.convert(loweredMouth, to: scene ?? self) }

    init(species: AppleVisit.Species, facingRight: Bool) {
        self.species = species
        let horse = species == .horse
        let prefix = horse ? "East-OrchardHorse" : "East-OrchardPig"
        walkFrames = ["WalkA", "WalkB"].map { SKTexture(imageNamed: prefix + $0) }
        eatFrames = ["EatA", "EatB"].map { SKTexture(imageNamed: prefix + $0) }
        loweredMouth = horse ? CGPoint(x: 89, y: 13) : CGPoint(x: 70, y: 22)
        super.init()

        let width: CGFloat = horse ? 206 : 168
        let shadow = SKShapeNode(ellipseOf: CGSize(width: width * 0.88, height: 14))
        shadow.fillColor = .black.withAlphaComponent(0.14)
        shadow.strokeColor = .clear
        addChild(shadow)
        addChild(figure)
        face(right: facingRight)
        for (node, texture) in [(upright, walkFrames[0]), (lowered, eatFrames[0])] {
            let pixels = texture.size()
            node.texture = texture
            node.size = CGSize(width: width, height: width * pixels.height / max(1, pixels.width))
            node.anchorPoint = CGPoint(x: 0.5, y: 0)
            figure.addChild(node)
        }
        lowered.alpha = 0
        lowered.zPosition = 1
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func face(right: Bool) { figure.xScale = right ? 1 : -1 }

    func pose(walkDistance: Double, walking: Bool, lowering: Double, chewingTime: Double?) {
        let stride = walkDistance / 24
        upright.texture = walkFrames[walking ? Int(stride) % walkFrames.count : 0]
        upright.position.y = walking ? abs(sin(stride * .pi)) * 2 : 0
        lowered.texture = eatFrames[chewingTime.map { Int($0 / 0.18) % eatFrames.count } ?? 0]
        upright.alpha = 1 - lowering
        lowered.alpha = lowering
    }
}

@MainActor final class OrchardApple: SKNode {
    private(set) var bites = 0

    override init() {
        super.init()
        redraw()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func takeBites(_ count: Int, fromRight: Bool) {
        guard count != bites else { return }
        bites = count
        xScale = fromRight ? 1 : -1
        redraw()
    }

    private func redraw() {
        removeAllChildren()
        guard bites < 4 else { return }
        let outline = SKColor(red: 0.35, green: 0.16, blue: 0.10, alpha: 1)
        let flesh = SKColor(red: 1, green: 0.92, blue: 0.68, alpha: 1)
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 0, y: 15))
        path.addCurve(to: CGPoint(x: -17, y: 10), control1: CGPoint(x: -10, y: 22), control2: CGPoint(x: -20, y: 20))
        if bites >= 2 {
            path.addCurve(to: CGPoint(x: -7, y: -12), control1: CGPoint(x: 6, y: 8), control2: CGPoint(x: -6, y: -4))
        } else {
            path.addCurve(to: CGPoint(x: -11, y: -18), control1: CGPoint(x: -24, y: -2), control2: CGPoint(x: -18, y: -21))
        }
        path.addQuadCurve(to: CGPoint(x: 0, y: -17), control: CGPoint(x: -5, y: -21))
        path.addQuadCurve(to: CGPoint(x: 11, y: -18), control: CGPoint(x: 7, y: -21))
        if bites >= 1 {
            path.addCurve(to: CGPoint(x: 8, y: -8), control1: CGPoint(x: 14, y: -13), control2: CGPoint(x: 2, y: -14))
            path.addQuadCurve(to: CGPoint(x: 7, y: 1), control: CGPoint(x: -2, y: -4))
            path.addQuadCurve(to: CGPoint(x: 13, y: 13), control: CGPoint(x: 1, y: 9))
        } else {
            path.addCurve(to: CGPoint(x: 17, y: 10), control1: CGPoint(x: 24, y: -15), control2: CGPoint(x: 23, y: 4))
        }
        path.addQuadCurve(to: CGPoint(x: 0, y: 15), control: CGPoint(x: 13, y: 24))
        path.closeSubpath()
        let fruit = SKShapeNode(path: path)
        fruit.fillColor = bites >= 2 ? flesh : SKColor(red: 0.94, green: 0.12, blue: 0.21, alpha: 1)
        fruit.strokeColor = outline; fruit.lineWidth = 2
        addChild(fruit)
        if bites == 1 {
            let edge = SKShapeNode(ellipseOf: CGSize(width: 6, height: 16))
            edge.fillColor = flesh; edge.strokeColor = .clear
            edge.position = CGPoint(x: 5, y: 0)
            addChild(edge)
        }
        if bites >= 2 {
            for x in [-2.0, 3.0] {
                let seed = SKShapeNode(ellipseOf: CGSize(width: 3, height: 6))
                seed.fillColor = outline; seed.strokeColor = .clear
                seed.position = CGPoint(x: x, y: -2)
                addChild(seed)
            }
        }
        if bites == 3 { fruit.xScale = 0.55 }
        let stem = SKShapeNode(rectOf: CGSize(width: 3, height: 9), cornerRadius: 1)
        stem.fillColor = outline; stem.strokeColor = .clear
        stem.position = CGPoint(x: 1, y: 21); stem.zRotation = -0.25
        addChild(stem)
        let leaf = SKShapeNode(ellipseOf: CGSize(width: 11, height: 5))
        leaf.fillColor = SKColor(red: 0.20, green: 0.48, blue: 0.13, alpha: 1)
        leaf.strokeColor = outline; leaf.lineWidth = 1
        leaf.position = CGPoint(x: 7, y: 22); leaf.zRotation = 0.45
        addChild(leaf)
        if bites == 0 {
            let shine = SKShapeNode(ellipseOf: CGSize(width: 5, height: 8))
            shine.fillColor = .white.withAlphaComponent(0.45); shine.strokeColor = .clear
            shine.position = CGPoint(x: -10, y: 10)
            addChild(shine)
        }
    }
}

@MainActor enum FarmBirdArtwork {
    static func make() -> SKNode {
        let bird = SKNode()
        let art = SKSpriteNode(imageNamed: "FarmBird")
        art.size = CGSize(width: 64, height: 64)
        bird.addChild(art)
        let path = CGMutablePath()
        path.move(to: .zero)
        path.addCurve(to: CGPoint(x: 20, y: -13), control1: CGPoint(x: 24, y: 9), control2: CGPoint(x: 26, y: -8))
        path.addQuadCurve(to: .zero, control: CGPoint(x: 3, y: -22))
        let wing = SKShapeNode(path: path)
        wing.position = CGPoint(x: -2, y: -1)
        wing.fillColor = SKColor(red: 0.31, green: 0.66, blue: 0.89, alpha: 1)
        wing.strokeColor = SKColor(red: 0.28, green: 0.15, blue: 0.06, alpha: 1)
        wing.lineWidth = 1.5
        wing.name = "flightWing"
        bird.addChild(wing)
        return bird
    }

    static func wander(west: [CGPoint], east: [CGPoint] = [], atScale scale: CGFloat,
                       preferEast: @escaping () -> Bool = { false },
                       perchPause: ClosedRange<Double> = 1.4...3.8,
                       excursionRange: ClosedRange<CGFloat>? = nil,
                       onLand: @escaping () -> Void = {}) -> SKNode {
        let bird = make()
        bird.position = west[0]
        bird.setScale(scale)
        scheduleWander(bird, west: west, east: east, scale: scale, preferEast: preferEast, perchPause: perchPause, excursionRange: excursionRange, onLand: onLand)
        return bird
    }

    private static func scheduleWander(_ bird: SKNode, west: [CGPoint], east: [CGPoint],
                                       scale: CGFloat, preferEast: @escaping () -> Bool,
                                       perchPause: ClosedRange<Double>, excursionRange: ClosedRange<CGFloat>?,
                                       onLand: @escaping () -> Void) {
        let offscreen = !west.contains(bird.position) && !east.contains(bird.position)
        let pause = Double.random(in: offscreen ? 3...6 : perchPause)
        bird.run(.sequence([.wait(forDuration: pause), .run { [weak bird] in
            guard let bird, let wing = bird.childNode(withName: "flightWing") else { return }
            let start = bird.position
            let onEast = east.contains(start)
            let preferred = preferEast()
            let nextEast = !east.isEmpty
                && (onEast != preferred ? preferred : (Int.random(in: 0..<4) == 0 ? !preferred : preferred))
            let candidates = (nextEast ? east : west).filter { $0 != start }
            guard let perch = candidates.randomElement() else { return }
            let exit = !offscreen && Int.random(in: 0..<3) == 0 ? excursionRange : nil
            let target = exit.map { CGPoint(x: Bool.random() ? $0.lowerBound : $0.upperBound,
                                            y: start.y + .random(in: 12...60)) } ?? perch
            let dx = target.x - start.x
            bird.xScale = dx > 0 ? -scale : scale
            wing.run(.repeatForever(.sequence([
                .rotate(toAngle: 0.9, duration: 0.11), .rotate(toAngle: -0.6, duration: 0.11)
            ])), withKey: "flap")
            let path = CGMutablePath()
            path.move(to: start)
            path.addCurve(to: target, control1: CGPoint(x: start.x + dx * 0.28, y: start.y + CGFloat.random(in: 38...82)),
                          control2: CGPoint(x: target.x - dx * 0.22, y: target.y + CGFloat.random(in: 45...90)))
            let flight = SKAction.follow(path, asOffset: false, orientToPath: false,
                                         duration: max(0.85, abs(dx) / CGFloat.random(in: 175...225)))
            flight.timingMode = .easeInEaseOut
            bird.run(.sequence([flight, .run { [weak bird, weak wing] in
                guard let bird else { return }
                bird.position = target
                wing?.removeAction(forKey: "flap")
                wing?.run(.rotate(toAngle: 0, duration: 0.12))
                if exit == nil { onLand() }
                scheduleWander(bird, west: west, east: east, scale: scale, preferEast: preferEast, perchPause: perchPause, excursionRange: excursionRange, onLand: onLand)
            }]))
        }]))
    }

    static func traverse(_ perches: [CGPoint], atScale scale: CGFloat) -> SKNode {
        let bird = make()
        guard let first = perches.first else { return bird }
        bird.position = first
        bird.setScale(scale)
        let wing = bird.childNode(withName: "flightWing")
        var sequence: [SKAction] = []
        for (index, start) in perches.enumerated() {
            let end = perches[(index + 1) % perches.count]
            let dx = end.x - start.x
            let path = CGMutablePath()
            path.move(to: start)
            path.addCurve(to: end, control1: CGPoint(x: start.x + dx * 0.25, y: start.y + 75),
                          control2: CGPoint(x: start.x + dx * 0.75, y: end.y + 60))
            let flight = SKAction.follow(path, asOffset: false, orientToPath: false,
                                         duration: max(0.8, abs(dx) / 185))
            flight.timingMode = .easeInEaseOut
            sequence += [
                .wait(forDuration: [2.4, 3.7, 2.9, 4.2][index % 4]),
                .run { [weak bird, weak wing] in
                    bird?.xScale = dx > 0 ? -scale : scale
                    wing?.run(.repeatForever(.sequence([
                        .rotate(toAngle: 0.9, duration: 0.11),
                        .rotate(toAngle: -0.6, duration: 0.11)
                    ])), withKey: "flap")
                },
                flight,
                .run { [weak wing] in
                    wing?.removeAction(forKey: "flap")
                    wing?.run(.rotate(toAngle: 0, duration: 0.12))
                }
            ]
        }
        bird.run(.repeatForever(.sequence(sequence)))
        return bird
    }
}
