import Foundation
import CoreGraphics

struct AppleCatchScore {
    static let goal = 50
    private(set) var caught: Int

    init(resumingTotal total: Int = 0) {
        caught = (0..<Self.goal).contains(total) ? total : 0
    }
    var isComplete: Bool { caught == Self.goal }

    mutating func catchAtRim(from oldY: CGFloat, to newY: CGFloat, horizontalDistance: CGFloat) -> Bool {
        guard !isComplete, oldY >= 145, newY < 145, abs(horizontalDistance) <= 62 else { return false }
        caught += 1
        return true
    }
}

struct AppleHarvest {
    static let capacity = 12
    static let wateringDuration: TimeInterval = 5

    private(set) var remaining = AppleHarvest.capacity
    private(set) var wateringRemaining: TimeInterval?
    private var startCount = AppleHarvest.capacity
    var isWatering: Bool { wateringRemaining != nil }
    var needsWater: Bool { remaining == 0 && !isWatering }

    mutating func dropApple() -> Bool {
        guard remaining > 0, !isWatering else { return false }
        remaining -= 1
        return true
    }

    mutating func beginWatering(at point: CGPoint) -> Bool {
        let trunk = CGRect(x: 516, y: 88, width: 132, height: 190)
        guard trunk.contains(point), remaining < Self.capacity, !isWatering else { return false }
        startCount = remaining
        wateringRemaining = Self.wateringDuration
        return true
    }

    /// Return true once, when the full crop has grown back.
    mutating func advanceWatering(by delta: TimeInterval) -> Bool {
        guard let time = wateringRemaining, delta.isFinite, delta > 0 else { return false }
        if delta < time {
            let next = time - delta
            wateringRemaining = next
            let fraction = (Self.wateringDuration - next) / Self.wateringDuration
            remaining = startCount + Int(fraction * Double(Self.capacity - startCount))
            return false
        }
        wateringRemaining = nil
        remaining = Self.capacity
        return true
    }
}

/// A visitor reaches the apple before lowering its head; bites only happen at contact.
struct AppleVisit {
    enum Species: String, CaseIterable { case pig, horse }
    enum Stage { case approaching, lowering, eating, lifting, leaving, finished }

    let species: Species
    private(set) var facingRight: Bool
    private(set) var destination: Double
    private(set) var x: Double
    private(set) var stage = Stage.approaching
    private(set) var elapsed: Double = 0
    private(set) var distance: Double = 0

    init(species: Species, facingRight: Bool, destination: Double) {
        self.species = species
        self.facingRight = facingRight
        self.destination = destination
        x = facingRight ? -170 : 1194
    }

    var isWalking: Bool { stage == .approaching || stage == .leaving }
    var isComplete: Bool { stage == .finished }
    var bites: Int {
        switch stage {
        case .approaching, .lowering: return 0
        case .eating: return min(4, Int(elapsed / 0.75))
        case .lifting, .leaving, .finished: return 4
        }
    }
    var headLowering: Double {
        let fraction: Double
        switch stage {
        case .approaching, .leaving, .finished: fraction = 0
        case .lowering: fraction = min(1, elapsed / 0.8)
        case .eating: fraction = 1
        case .lifting: fraction = max(0, 1 - elapsed / 0.8)
        }
        return fraction * fraction * (3 - 2 * fraction)
    }

    /// Continue the same visit from the current position to another fallen apple.
    mutating func retarget(destination: Double, facingRight: Bool) {
        guard stage == .leaving else { return }
        self.destination = destination
        self.facingRight = facingRight
        stage = .approaching
        elapsed = 0
    }

    mutating func advance(delta: Double) {
        guard delta.isFinite, delta > 0, !isComplete else { return }
        var remaining = delta
        // Consume phase boundaries so a long frame cannot skip a bite or delay departure.
        while remaining > 0, !isComplete {
            if isWalking {
                let target = stage == .approaching ? destination : (facingRight ? 1194.0 : -170.0)
                let duration = abs(target - x) / 85
                let used = min(remaining, duration)
                let step = used * 85
                x += target >= x ? step : -step
                distance += step
                remaining -= used
                if used >= duration {
                    x = target
                    stage = stage == .approaching ? .lowering : .finished
                    elapsed = 0
                } else { break }
            } else {
                let duration = stage == .eating ? 3.7 : 0.8
                let used = min(remaining, duration - elapsed)
                elapsed += used
                remaining -= used
                if elapsed >= duration {
                    switch stage {
                    case .lowering: stage = .eating
                    case .eating: stage = .lifting
                    case .lifting: stage = .leaving
                    default: break
                    }
                    elapsed = 0
                } else { break }
            }
        }
    }
}
