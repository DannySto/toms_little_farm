import Foundation
import Testing
#if SWIFT_PACKAGE
@testable import FarmLogic
#else
@testable import MijnKleineBoerderij
#endif

struct AppleVisitTests {
    @Test func appleScoreCompletesAtFiftyAndStopsCounting() {
        var score = AppleCatchScore()
        for _ in 0..<49 {
            let caught = score.catchAtRim(from: 145, to: 144, horizontalDistance: 0)
            #expect(caught)
            #expect(!score.isComplete)
        }
        let fiftieth = score.catchAtRim(from: 145, to: 144, horizontalDistance: 0)
        #expect(fiftieth && score.isComplete)
        let extra = score.catchAtRim(from: 145, to: 144, horizontalDistance: 0)
        #expect(!extra)
        #expect(score.caught == 50)
    }

    @Test func finiteHarvestRegrowsOnlyAfterFiveSecondsOfWatering() {
        var harvest = AppleHarvest()
        var score = AppleCatchScore()
        let trunk = CGPoint(x: 580, y: 171)
        let wateredFullTree = harvest.beginWatering(at: trunk)
        #expect(!wateredFullTree)
        for index in 0..<AppleHarvest.capacity {
            let dropped = harvest.dropApple()
            let caught = score.catchAtRim(from: 145, to: 144, horizontalDistance: 0)
            #expect(dropped && caught)
            #expect(harvest.remaining == AppleHarvest.capacity - index - 1)
        }
        #expect(harvest.needsWater)
        let extraDrop = harvest.dropApple()
        #expect(!extraDrop)

        let wateredCrown = harvest.beginWatering(at: CGPoint(x: 615, y: 444))
        #expect(!wateredCrown)
        let started = harvest.beginWatering(at: trunk)
        let restarted = harvest.beginWatering(at: trunk)
        let early = harvest.advanceWatering(by: 4.75)
        #expect(started && !restarted && !early)
        #expect(!harvest.needsWater)
        #expect(harvest.remaining == 11)
        let ready = harvest.advanceWatering(by: 0.25)
        let repeated = harvest.advanceWatering(by: 1)
        #expect(ready && !repeated)
        #expect(harvest.remaining == AppleHarvest.capacity)
        #expect(!harvest.needsWater)
        #expect(score.caught == 12)
    }

    @Test func scoreCountsOnlyApplesThatCrossTheBasketRim() {
        var score = AppleCatchScore()
        #expect(score.caught == 0)
        let early = score.catchAtRim(from: 148, to: 145, horizontalDistance: 0)
        let missed = score.catchAtRim(from: 145, to: 144, horizontalDistance: 63)
        let tooLate = score.catchAtRim(from: 144, to: 130, horizontalDistance: 0)
        #expect(!early && !missed && !tooLate)
        #expect(score.caught == 0)
        let first = score.catchAtRim(from: 145, to: 144, horizontalDistance: -62)
        let second = score.catchAtRim(from: 146, to: 140, horizontalDistance: 0)
        #expect(first && second)
        #expect(score.caught == 2)
    }

    @Test func bothVisitorsReachTheAppleBeforeTakingFourBites() {
        for species in AppleVisit.Species.allCases {
            for facingRight in [true, false] {
                var visit = AppleVisit(species: species, facingRight: facingRight, destination: 530)
                var biteSequence: [Int] = []
                var lastBites = 0
                for _ in 0..<800 {
                    visit.advance(delta: 0.05)
                    if visit.stage == .approaching || visit.stage == .lowering {
                        #expect(visit.bites == 0)
                    }
                    if visit.stage == .eating {
                        #expect(visit.x == 530)
                        #expect(visit.headLowering == 1)
                        #expect(!visit.isWalking)
                    }
                    if visit.bites > lastBites {
                        biteSequence.append(visit.bites)
                        lastBites = visit.bites
                    }
                }
                #expect(biteSequence == [1, 2, 3, 4])
                #expect(visit.isComplete)
                #expect(visit.x == (facingRight ? 1194 : -170))
                #expect(visit.headLowering == 0)
            }
        }
    }

    @Test func loweringChewingAndSwallowingHaveDistinctTiming() {
        var visit = AppleVisit(species: .horse, facingRight: true, destination: 0)
        visit.advance(delta: 2)
        #expect(visit.stage == .lowering)
        #expect(visit.headLowering == 0)
        visit.advance(delta: 0.4)
        #expect(abs(visit.headLowering - 0.5) < 0.000001)
        #expect(visit.bites == 0)
        visit.advance(delta: 0.4)
        #expect(visit.stage == .eating)
        visit.advance(delta: 0.74)
        #expect(visit.bites == 0)
        visit.advance(delta: 0.02)
        #expect(visit.bites == 1)
        visit.advance(delta: 2.3)
        #expect(visit.bites == 4)
        #expect(visit.stage == .eating)
        visit.advance(delta: 0.65)
        #expect(visit.stage == .lifting)
        #expect(visit.bites == 4)
    }

    @Test func visitorCanEatSeveralApplesBeforeLeaving() {
        var visit = AppleVisit(species: .pig, facingRight: true, destination: 0)
        for target in [200.0, -100.0, 700.0] {
            while visit.stage != .leaving { visit.advance(delta: 0.05) }
            let previousX = visit.x
            visit.retarget(destination: target, facingRight: target > visit.x)
            #expect(visit.x == previousX)
            #expect(visit.stage == .approaching)
            #expect(visit.bites == 0)
            #expect(visit.destination == target)
        }
        visit.advance(delta: 100)
        #expect(visit.isComplete)
    }

    @Test func longFramePreservesVisitAndInvalidTimeDoesNotMoveAnimal() {
        var visit = AppleVisit(species: .pig, facingRight: false, destination: 400)
        visit.advance(delta: .nan)
        visit.advance(delta: .infinity)
        visit.advance(delta: -1)
        #expect(visit.x == 1194)
        visit.advance(delta: 100)
        #expect(visit.isComplete)
        #expect(visit.bites == 4)
        #expect(visit.x == -170)
    }
}
