import Foundation
import CoreGraphics
import Testing
#if canImport(UIKit)
import UIKit
#endif
#if SWIFT_PACKAGE
@testable import FarmLogic
#else
@testable import MijnKleineBoerderij
#endif

struct GameLogicTests {
    @Test func audioPreferencesMigrateAndRemainIndependent() {
        let suite = "audio-preferences-" + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(false, forKey: "sound")
        defaults.set(false, forKey: "music")
        let preferences = Preferences(defaults: defaults)
        #expect(!preferences.animalAmbience)
        #expect(!preferences.spokenInstructions)
        preferences.music = true
        preferences.sound = true
        #expect(!preferences.animalAmbience)
        #expect(!preferences.spokenInstructions)
        preferences.animalAmbience = true
        preferences.spokenInstructions = true
        preferences.music = false
        preferences.sound = false
        #expect(preferences.animalAmbience)
        #expect(preferences.spokenInstructions)
    }

    @Test func spanishInstructionsMatchRecordedPrompts() {
        #expect(Activity.apples.title(in: .spanish) == "Atrapar manzanas")
        #expect(EggBasket(targetColor: .brown, colors: [.brown, .brown]).instruction(in: .spanish) == "Busca los dos huevos marrones")
        #expect(EastGame.fence.instruction(in: .spanish) == "Coloca las tablas en los huecos.")
        #expect(VoiceLine.fourWhiteEggs.recording(in: .spanish).name == "busca-los-cuatro-huevos-blancos")
        #expect(FarmLanguage.spanish.voiceDirectory == "voices/es")
    }

    @Test func farmLanguageFollowsRegionUnlessOverridden() {
        let netherlands = Locale(identifier: "en_NL")
        let belgium = Locale(identifier: "fr_BE")
        let unitedKingdom = Locale(identifier: "nl_GB")
        #expect(FarmLanguagePreference.automatic.resolved(for: netherlands) == .dutch)
        #expect(FarmLanguagePreference.automatic.resolved(for: belgium) == .dutch)
        #expect(FarmLanguagePreference.automatic.resolved(for: unitedKingdom) == .english)
        #expect(FarmLanguagePreference.english.resolved(for: netherlands) == .english)
        #expect(FarmLanguagePreference.dutch.resolved(for: unitedKingdom) == .dutch)
        #expect(FarmLanguagePreference.automatic.resolved(for: Locale(identifier: "es_ES")) == .spanish)
        #expect(FarmLanguagePreference.spanish.resolved(for: netherlands) == .spanish)
    }

    @Test func eggInstructionsMatchLanguageColorAndCount() {
        let single = EggBasket(targetColor: .white, colors: [.white, .brown])
        let pair = EggBasket(targetColor: .brown, colors: [.white, .brown, .brown])
        #expect(single.instruction(in: .english) == "Find the white egg")
        #expect(pair.instruction(in: .english) == "Find the 2 brown eggs")
        #expect(single.instruction(in: .dutch) == "Zoek het witte ei")
        #expect(pair.instruction(in: .dutch) == "Zoek de 2 bruine eieren")
    }

    @Test func eggSessionFinishesTheRoundAfterReachingFifty() {
        var basket = EggBasket(resumingTotal: 49)
        basket.reset(targetColor: .white, colors: [.white, .white, .brown])
        #expect(basket.collect(0) == .collected(1))
        #expect(basket.totalCollected == 50)
        #expect(!basket.isSessionComplete)
        #expect(basket.savedTotal == 49)
        #expect(basket.collect(2) == .wrongColor)
        #expect(basket.collect(1) == .collected(2))
        #expect(basket.isSessionComplete)
        #expect(basket.savedTotal == 0)
    }

    #if canImport(UIKit)
    @Test func greetingTimingAndQuizSlidesMatchTheScreenBehavior() {
        #expect(GreetingSchedule.openingDelay == 2)
        #expect(GreetingSchedule.repeatInterval == 90)
        for direction in QuizSlideDirection.allCases {
            let exit = direction.exitOffset(sceneWidth: 1024)
            #expect(abs(exit) > 1024)
            #expect(direction.entranceOffset(sceneWidth: 1024) == -exit)
        }
        #expect(QuizSlideDirection.left.exitOffset(sceneWidth: 1024) < 0)
        #expect(QuizSlideDirection.right.exitOffset(sceneWidth: 1024) > 0)
    }

    @Test func eggSessionStopsAtFiftyEvenAcrossRounds() {
        var basket = EggBasket(targetColor: .white, colors: [.white, .white])
        for _ in 0..<25 {
            basket.reset(targetColor: .white, colors: [.white, .white])
            _ = basket.collect(0)
            _ = basket.collect(1)
        }
        #expect(basket.totalCollected == 50)
        #expect(basket.isSessionComplete)
        basket.reset(targetColor: .white, colors: [.white])
        let extra = basket.collect(0)
        #expect(extra == .ignored)
    }

    @Test func tractorProgressRestoresLoadPositionAndStoredBalesUntilTheBarnFills() throws {
        let suite = "tractor-progress-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let preferences = Preferences(defaults: defaults)
        var tractor = TractorState()
        tractor.move(delta: TractorState.hayPosition - TractorState.startPosition)
        _ = tractor.stop()
        preferences.tractorProgress = tractor
        tractor = preferences.tractorProgress
        #expect(tractor.loaded)
        #expect(tractor.position == TractorState.hayPosition)
        #expect(TractorState.barnCapacity == 18)
        for delivery in 1...18 {
            tractor.move(delta: TractorState.barnPosition - TractorState.hayPosition)
            _ = tractor.stop()
            #expect(tractor.deliveredCount == delivery)
            preferences.tractorProgress = tractor
            if delivery < TractorState.barnCapacity {
                tractor = preferences.tractorProgress
                tractor.beginReturn()
                _ = tractor.advanceReturn(delta: 2_000)
                tractor.move(delta: TractorState.hayPosition - TractorState.startPosition)
                _ = tractor.stop()
            }
        }
        #expect(tractor.isComplete)
        tractor.beginReturn()
        #expect(!tractor.returning)
        #expect(preferences.tractorProgress.deliveredCount == 0)
    }

    @Test func gardenVoicePromptsPlayOncePerVisitWhenTheirMilestonesAreReached() {
        var prompts = GardenVoicePrompts()
        let beforeAllSeeds = prompts.afterPlanting(seedsRemaining: 1)
        let allSeeds = prompts.afterPlanting(seedsRemaining: 0)
        let extraSeeds = prompts.afterPlanting(seedsRemaining: 0)
        #expect(beforeAllSeeds == nil)
        #expect(allSeeds == .waterSeeds)
        #expect(extraSeeds == nil)

        let beforeRipe = prompts.afterGrowth(hasRipeCrop: false)
        let ripe = prompts.afterGrowth(hasRipeCrop: true)
        let anotherRipe = prompts.afterGrowth(hasRipeCrop: true)
        #expect(beforeRipe == nil)
        #expect(ripe == .harvestVegetables)
        #expect(anotherRipe == nil)

        var nextVisit = GardenVoicePrompts()
        let nextWater = nextVisit.afterPlanting(seedsRemaining: 0)
        let nextHarvest = nextVisit.afterGrowth(hasRipeCrop: true)
        #expect(nextWater == .waterSeeds)
        #expect(nextHarvest == .harvestVegetables)
    }

    @Test func eggTotalSurvivesRoundResetAndIgnoresWrongEggs() {
        var basket = EggBasket(targetColor: .white, colors: [.white, .brown])
        _ = basket.collect(1)
        _ = basket.collect(0)
        _ = basket.collect(0)
        #expect(basket.totalCollected == 1)
        basket.reset(targetColor: .brown, colors: [.white, .brown])
        #expect(basket.count == 0)
        _ = basket.collect(1)
        #expect(basket.totalCollected == 2)
    }

    @Test func unfinishedAppleAndEggTotalsResumeAndCompletedTotalsReset() throws {
        let suite = "play-totals-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let preferences = Preferences(defaults: defaults)
        #expect(preferences.appleTotal == 0)
        #expect(preferences.eggTotal == 0)
        preferences.appleTotal = 49
        preferences.eggTotal = 49

        let reopened = Preferences(defaults: defaults)
        var apples = AppleCatchScore(resumingTotal: reopened.appleTotal)
        var eggs = EggBasket(resumingTotal: reopened.eggTotal)
        #expect(apples.caught == 49)
        #expect(eggs.totalCollected == 49)
        #expect(eggs.count == 0)

        let caughtApple = apples.catchAtRim(from: 145, to: 144, horizontalDistance: 0)
        #expect(caughtApple)
        eggs.reset(targetColor: .white, colors: [.white, .brown, .white])
        let firstEgg = eggs.collect(0)
        #expect(firstEgg == .collected(1))
        #expect(eggs.totalCollected == 50)
        #expect(!eggs.isSessionComplete)
        #expect(eggs.savedTotal == 49)
        let lastEgg = eggs.collect(2)
        #expect(lastEgg == .collected(2))
        #expect(apples.isComplete)
        #expect(eggs.isSessionComplete)
        reopened.appleTotal = apples.caught
        #expect(eggs.savedTotal == 0)
        reopened.eggTotal = eggs.savedTotal
        #expect(AppleCatchScore(resumingTotal: preferences.appleTotal).caught == 0)
        #expect(EggBasket(resumingTotal: preferences.eggTotal).totalCollected == 0)
    }

    @Test func hayTotalSurvivesTheDriveBack() {
        var tractor = TractorState()
        for delivery in 1...2 {
            tractor.move(delta: TractorState.hayPosition - TractorState.startPosition)
            _ = tractor.stop()
            tractor.move(delta: TractorState.barnPosition - TractorState.hayPosition)
            _ = tractor.stop()
            #expect(tractor.deliveredCount == delivery)
            tractor.beginReturn()
            _ = tractor.advanceReturn(delta: 2_000)
            #expect(tractor.deliveredCount == delivery)
        }
    }

    @Test func appStoreVersionsAreComparedByNumber() throws {
        #expect(AppStoreRelease.isNewer("1.10", than: "1.9.3"))
        #expect(!AppStoreRelease.isNewer("1.2.0", than: "1.2"))
        #expect(!AppStoreRelease.isNewer("2.beta", than: "1"))
        let data = Data(#"{"results":[{"bundleId":"other","version":"9.9","trackId":1},{"bundleId":"farm","version":"1.2","trackId":42}]}"#.utf8)
        let release = try AppStoreRelease.lookup(in: data, bundleID: "farm")
        #expect(release?.version == "1.2")
        #expect(release?.storeURL?.host == "apps.apple.com")
        let missing = try AppStoreRelease.lookup(in: data, bundleID: "missing")
        #expect(missing == nil)
    }

    @Test func showerRequestAsksToRinseTheAnimal() {
        #expect(CareTool.shower.request == "Kun je mij afspoelen?")
        #expect(CareTool.shower.instruction.contains(CareTool.shower.request))
    }

    @Test func outdoorSkyColorsMatchTheGardenReference() throws {
        func skyColor(in backdrop: Backdrop) throws -> [Int] {
            #if SWIFT_PACKAGE
            let url = try #require(Bundle.module.url(forResource: backdrop.rawValue, withExtension: "png"))
            let image = try #require(UIImage(contentsOfFile: url.path)?.cgImage)
            #else
            let image = try #require(UIImage(named: backdrop.rawValue)?.cgImage)
            #endif
            // This location is open sky in every outdoor illustration.
            let point = CGRect(x: Int(Double(image.width) * 0.55),
                               y: Int(Double(image.height) * 0.07), width: 1, height: 1)
            let sample = try #require(image.cropping(to: point))
            let canvas = try #require(CGContext(data: nil, width: 1, height: 1, bitsPerComponent: 8,
                bytesPerRow: 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
            canvas.draw(sample, in: CGRect(x: 0, y: 0, width: 1, height: 1))
            let pixel = try #require(canvas.data).assumingMemoryBound(to: UInt8.self)
            return (0..<3).map { Int(pixel[$0]) }
        }

        let reference = try skyColor(in: .garden)
        for backdrop in [Backdrop.map, .field, .orchard] {
            let actual = try skyColor(in: backdrop)
            #expect(zip(actual, reference).allSatisfy { abs($0 - $1) <= 15 })
        }
    }
    #endif

    @Test func outdoorCloudWindowsLeaveRoomForHorizontalMotion() {
        let texture = CGRect(x: 0, y: 0, width: 1, height: 1)
        let outdoors: [(Backdrop, Int)] = [(.map, 3), (.field, 3), (.garden, 2), (.orchard, 3)]
        for (backdrop, count) in outdoors {
            #expect(backdrop.outdoorCloudWindows.count == count)
            for window in backdrop.outdoorCloudWindows {
                #expect(texture.contains(window.insetBy(dx: -0.006, dy: 0)))
            }
        }
        #expect(Backdrop.barn.outdoorCloudWindows.isEmpty)
        #expect(Backdrop.coop.outdoorCloudWindows.isEmpty)
    }

    @Test func onlyOutdoorBackdropsHaveAnAnimatedSun() {
        for backdrop in [Backdrop.map, .field, .garden, .orchard] {
            #expect(backdrop.showsSun)
        }
        for backdrop in [Backdrop.barn, .coop] {
            #expect(!backdrop.showsSun)
        }
    }

    @Test func mouseCrossesBothDirectionsWithoutTurningBack() {
        for goingRight in [true, false] {
            var mouse = MouseWalk(goingRight: goingRight)
            var previous = mouse.x
            var slowest = mouse.speed
            var fastest = mouse.speed
            for _ in 0..<400 {
                mouse.advance(delta: 0.05)
                #expect(goingRight ? mouse.x >= previous : mouse.x <= previous)
                slowest = min(slowest, mouse.speed)
                fastest = max(fastest, mouse.speed)
                previous = mouse.x
            }
            #expect(mouse.isComplete)
            #expect(mouse.x == (goingRight ? 1104 : -80))
            #expect(slowest < 70)
            #expect(fastest > 170)
        }
    }

    @Test func mouseEatsBeforeReturningToItsEntry() {
        for entersFromLeft in [true, false] {
            var mouse = MouseWalk(goingRight: entersFromLeft, returnsToEntry: true, snackX: 430)
            var eatingFrames = 0
            var turned = false
            for _ in 0..<700 {
                let previous = mouse.x
                mouse.advance(delta: 0.05)
                if mouse.isEating {
                    eatingFrames += 1
                    #expect(mouse.x == 430)
                    #expect(!mouse.isComplete)
                }
                if mouse.hasEaten && !mouse.isComplete {
                    turned = true
                    #expect(mouse.goingRight != entersFromLeft)
                    #expect(entersFromLeft ? mouse.x <= previous : mouse.x >= previous)
                }
            }
            #expect(eatingFrames >= 49)
            #expect(turned)
            #expect(mouse.isComplete)
            #expect(mouse.x == (entersFromLeft ? -80 : 1104))
        }
    }

    private func animals() throws -> [Animal] {
        let json = """
        [{"id":"cow","name":"Koe","illustration":"cow","sound":"cow","foods":["hay"],"activities":["feed"],"idleDuration":1},{"id":"pig","name":"Varken","illustration":"pig","sound":"pig","foods":["grain","apple","tomato"],"activities":["care"],"idleDuration":1},{"id":"duck","name":"Eend","illustration":"duck","sound":"duck","foods":["grain"],"activities":["sounds"],"idleDuration":1}]
        """
        return try ContentLoader.animals(data: Data(json.utf8))
    }
    @Test func feedingRules() throws {
        let cow = try animals()[0]
        #expect(FeedingRule.accepts(.hay, animal: cow))
        #expect(!FeedingRule.accepts(.carrot, animal: cow))
        let pig = try animals()[1]
        #expect(FeedingRule.accepts(.apple, animal: pig))
        #expect(FeedingRule.accepts(.tomato, animal: pig))
        #expect(!FeedingRule.accepts(.tomato, animal: cow))
    }
    @Test func fiveFoodChoicesAlwaysIncludeEveryAcceptedFood() throws {
        let items = try animals()
        for animal in items {
            var arrangements = Set<[Food]>()
            var previous: [Food] = []
            for _ in 0..<40 {
                let choices = FeedingChoices.make(for: animal, previous: previous)
                #expect(Set(choices) != Set(previous))
                previous = choices
                #expect(choices.count == 5)
                #expect(Set(choices).count == 5)
                #expect(Set(animal.foods).isSubset(of: Set(choices.map(\.rawValue))))
                arrangements.insert(choices)
            }
            #expect(arrangements.count > 1)
        }
        #expect(CareTool.brush.request == "Wil je mij borstelen?")
    }

    @Test func quizRoundsAndAnswers() throws {
        var quiz = Quiz(); let items = try animals(); var previous = ""
        for _ in 0..<20 {
            let choices = quiz.next(animals: items)
            #expect(Set(choices.map(\.id)).count == 3)
            #expect(choices.contains { $0.id == quiz.answer })
            #expect(quiz.accepts(quiz.answer))
            #expect(!quiz.accepts("unknown"))
            #expect(previous != quiz.answer)
            previous = quiz.answer
        }
    }
    @Test func growthCycleAndBounds() {
        var garden = Garden()
        for expected in [Growth.planted,.watered,.growing,.ready,.harvested,.empty] {
            let advanced = garden.advance(0)
            #expect(advanced)
            #expect(garden.plots[0] == expected)
        }
        let advancedNegativeIndex = garden.advance(-1)
        let advancedPastEnd = garden.advance(4)
        #expect(!advancedNegativeIndex)
        #expect(!advancedPastEnd)
    }
    @Test func eggInstructionUsesSingularForOneEgg() {
        #expect(EggBasket(targetColor: .white, colors: [.white, .brown]).instruction == "Zoek het witte ei")
        #expect(EggBasket(targetColor: .brown, colors: [.white, .brown]).instruction == "Zoek het bruine ei")
        #expect(EggBasket(targetColor: .white, colors: [.white, .white, .brown]).instruction == "Zoek de 2 witte eieren")
    }

    @Test func eggCountingAndDuplicateDrop() {
        for color in EggColor.allCases {
            let layout: [EggColor] = [.white, .brown, .white, .brown, .white]
            var basket = EggBasket(targetColor: color, colors: layout)
            #expect(basket.instruction.contains(color.plural))
            #expect(!basket.isComplete)
            var accepted = 0
            for (index, eggColor) in basket.colors.enumerated() {
                let result = basket.collect(index)
                if eggColor == color {
                    accepted += 1
                    #expect(result == .collected(accepted))
                    #expect(basket.collect(index) == .ignored)
                } else {
                    #expect(result == .wrongColor)
                    #expect(basket.collect(index) == .wrongColor)
                    #expect(!basket.collected.contains(index))
                }
                #expect(basket.count == accepted)
            }
            #expect(basket.isComplete)
            #expect(basket.count == (color == .white ? 3 : 2))
            #expect(basket.collect(-1) == .ignored)
            #expect(basket.collect(5) == .ignored)
            basket.reset(targetColor: color == .white ? .brown : .white, colors: layout)
            #expect(basket.count == 0)
            #expect(!basket.isComplete)
            #expect(basket.targetColor != color)
            #expect(basket.goal == (color == .white ? 2 : 3))
        }
    }
    @Test func randomizedEggRoundsKeepBothColorsAndVaryCountsAndPositions() {
        var basket = EggBasket()
        var layouts = Set<String>()
        var counts = Set<Int>()
        for _ in 0..<100 {
            basket.reset()
            #expect(basket.colors.count == 5)
            #expect(Set(basket.colors).count == 2)
            #expect((1...4).contains(basket.goal))
            if basket.goal == 1 {
                #expect(basket.instruction.hasSuffix(" ei"))
            } else {
                #expect(basket.instruction.contains(String(basket.goal)))
            }
            layouts.insert(basket.colors.map(\.rawValue).joined())
            counts.insert(basket.goal)
        }
        #expect(layouts.count > 1)
        #expect(counts.count > 1)
    }
    @Test func feedingRequiresEveryDistinctAcceptedFood() throws {
        let pig = try animals()[1]
        var progress = FeedingProgress()
        let rejected = progress.give(.hay, to: pig)
        #expect(!rejected)
        #expect(!progress.isComplete(for: pig))
        for raw in pig.foods {
            let food = try #require(Food(rawValue: raw))
            let accepted = progress.give(food, to: pig)
            let repeated = progress.give(food, to: pig)
            #expect(accepted)
            #expect(!repeated)
        }
        #expect(progress.isComplete(for: pig))
        #expect(progress.given.count == pig.foods.count)
    }
    @Test func careSequenceContainsEveryToolExactlyOnce() {
        var sequence = CareSequence()
        var completed = Set<CareTool>()
        for _ in 0..<3 {
            #expect(!sequence.isComplete)
            #expect(completed.insert(sequence.tool).inserted)
            sequence.completeTool()
        }
        #expect(sequence.isComplete)
        #expect(completed == Set(CareTool.allCases))
    }
    @Test func fastCareSwipe() {
        var care = CareMask()
        care.clean(from: CGPoint(x: 0,y: 0), to: CGPoint(x: 1000,y: 0), spots: (0..<CareMask.spotCount).map { CGPoint(x: CGFloat($0*40),y: 0) })
        #expect(care.dirty.isEmpty)
    }
    @Test func careNeedsCoverageAcrossTheWholeAnimal() {
        var care = CareMask()
        let spots = (0..<CareMask.spotCount).map {
            CGPoint(x: 412 + ($0 % 6) * 40, y: 255 + ($0 / 6) * 38)
        }
        care.clean(from: CGPoint(x: 512, y: 330), to: CGPoint(x: 512, y: 330), spots: spots)
        #expect(!care.dirty.isEmpty)
        #expect(care.dirty.count < CareMask.spotCount)
        for row in 0..<4 {
            care.clean(from: CGPoint(x: 412, y: 255 + row * 38),
                       to: CGPoint(x: 612, y: 255 + row * 38), spots: spots)
        }
        #expect(care.dirty.isEmpty)
    }

    @Test func tractorMustStopToPickUpAndUnload() {
        var tractor = TractorState()
        tractor.move(delta: 350)
        #expect(!tractor.loaded)
        let pickup = tractor.stop()
        #expect(pickup == .pickedUp)
        #expect(tractor.loaded)
        tractor.move(delta: 460)
        let missedBarn = tractor.stop()
        #expect(missedBarn == .none)
        #expect(tractor.loaded)
        tractor.move(delta: -60)
        #expect(!tractor.delivered)
        let delivery = tractor.stop()
        #expect(delivery == .delivered)
        #expect(!tractor.loaded)
        #expect(tractor.delivered)
    }

    @Test func tractorPassingHayDoesNotLoad() {
        var tractor = TractorState()
        tractor.move(delta: 400)
        let missedHay = tractor.stop()
        #expect(missedHay == .none)
        #expect(!tractor.loaded)
        tractor.move(delta: 350)
        let emptyAtBarn = tractor.stop()
        #expect(emptyAtBarn == .none)
        #expect(!tractor.delivered)
    }

    @Test func tractorWrapsWithCargoInBothDirections() {
        var tractor = TractorState()
        tractor.move(delta: 350)
        _ = tractor.stop()
        tractor.move(delta: 850)
        #expect(tractor.position == -164)
        #expect(tractor.loaded)
        tractor.move(delta: -100)
        #expect(tractor.position == 1200)
        #expect(tractor.loaded)
        #expect(!tractor.delivered)
    }

    @Test func tractorAutomaticallyReturnsAndStartsNextRound() {
        var tractor = TractorState()
        tractor.beginReturn()
        #expect(!tractor.returning)
        tractor.move(delta: 350)
        _ = tractor.stop()
        tractor.move(delta: 400)
        _ = tractor.stop()
        tractor.beginReturn()
        tractor.move(delta: -100)
        #expect(tractor.position == 850)
        let firstStep = tractor.advanceReturn(delta: 450)
        #expect(!firstStep)
        #expect(tractor.position == -164)
        let finalStep = tractor.advanceReturn(delta: 1000)
        #expect(finalStep)
        #expect(tractor.position == TractorState.startPosition)
        #expect(!tractor.returning)
        #expect(!tractor.loaded)
        #expect(!tractor.delivered)
        tractor.move(delta: 350)
        let nextPickup = tractor.stop()
        #expect(nextPickup == .pickedUp)
    }
    @Test func preferencesPersist() throws {
        let suite = "farm-tests-" + UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let first = Preferences(defaults: defaults)
        #expect(first.sound)
        #expect(first.music)
        first.sound = false; first.music = true; first.lastActivity = "feed"
        let loaded = Preferences(defaults: defaults)
        #expect(!loaded.sound)
        #expect(loaded.music)
        #expect(loaded.lastActivity == "feed")
    }
    @Test func invalidContentRejected() {
        #expect(throws: CocoaError.self) {
            try ContentLoader.animals(data: Data("[]".utf8))
        }
    }
}
