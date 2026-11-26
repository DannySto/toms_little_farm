import Foundation
import Testing
#if SWIFT_PACKAGE
@testable import FarmLogic
#else
@testable import MijnKleineBoerderij
#endif

struct EastFarmTests {
    @Test func fenceProgressPreservesPlacedBoardsAndDrivenEnds() {
        let suite = "fence-test-" + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        var progress = FenceProgress()
        let placed = progress.placements.place(3, at: 5)
        #expect(placed)
        progress.drivenNails = [11]
        Preferences(defaults: defaults).fenceProgress = progress
        let restored = Preferences(defaults: defaults).fenceProgress
        #expect(restored.placements.pieces == [3: 5])
        #expect(restored.drivenNails == [11])
        #expect(!restored.isComplete)
        progress.drivenNails.insert(6)
        Preferences(defaults: defaults).fenceProgress = progress
        #expect(Preferences(defaults: defaults).fenceProgress.placements.pieces.isEmpty)
    }

    @Test func anExistingFenceKeepsItsFirstTwoRows() throws {
        let suite = "fence-migration-" + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        var legacy = FenceProgress()
        legacy.placements.place(10, at: 1)
        legacy.placements.place(2, at: 10)
        legacy.drivenNails = [2, 3, 20]
        defaults.set(try JSONEncoder().encode(legacy), forKey: "eastFenceProgress")

        let restored = Preferences(defaults: defaults).fenceProgress
        #expect(restored.placements.pieces == [1: 1])
        #expect(restored.drivenNails == [2, 3])
        #expect(restored.isValid)
    }

    @Test func acceptsOnlyHorizontalSwipesTowardTheOtherMap() {
        #expect(FarmMapGesture.isSwipe(horizontal: 60, vertical: 10, direction: 1))
        #expect(FarmMapGesture.isSwipe(horizontal: -60, vertical: 10, direction: -1))
        #expect(!FarmMapGesture.isSwipe(horizontal: 60, vertical: 10, direction: -1))
        #expect(!FarmMapGesture.isSwipe(horizontal: 18, vertical: 2, direction: 1))
        #expect(!FarmMapGesture.isSwipe(horizontal: 70, vertical: 60, direction: 1))
    }

    @Test func matchesOnlyTheRightParentAndCompletesAfterThreeDistinctPairs() {
        var family = AnimalFamilies()
        let accepted1 = family.match(baby: 0, parent: 1)
        #expect(!accepted1)
        let accepted2 = family.match(baby: 0, parent: 0)
        #expect(accepted2)
        let accepted3 = family.match(baby: 0, parent: 0)
        #expect(!accepted3)
        let accepted4 = family.match(baby: 1, parent: 1)
        #expect(accepted4)
        #expect(!family.isComplete)
        let accepted5 = family.match(baby: 2, parent: 2)
        #expect(accepted5)
        #expect(family.isComplete)
    }

    @Test func onlyOneBunnyHidingPlaceAndItChangesEachRound() {
        var round = BunnyRound()
        for _ in 0..<12 {
            #expect((0..<BunnyRound.placeCount).filter { round.findsBunny(at: $0) } == [round.hidingPlace])
            let next = BunnyRound(previous: round.hidingPlace)
            #expect(next.hidingPlace != round.hidingPlace)
            round = next
        }
    }

    @Test func slotsRejectOverlapsAndPlacedStonesCanMove() {
        var placements = FarmPlacements()
        let accepted6 = placements.place(0, at: 0)
        #expect(accepted6)
        let accepted7 = placements.place(1, at: 2)
        #expect(accepted7)
        let accepted8 = placements.place(0, at: 2)
        #expect(!accepted8)
        #expect(placements.pieces == [0: 0, 1: 2])
        let accepted9 = placements.place(0, at: 1)
        #expect(accepted9)
        let accepted10 = placements.place(2, at: 0)
        #expect(accepted10)
        placements.returnToTray(1)
        #expect(placements.pieces == [0: 1, 2: 0])
    }

    @Test func crossingFollowsOnlyTheConnectedPlacedStones() {
        #expect(DuckCrossing.route(occupied: [0, 1, 2, 3, 4]) == nil)
        #expect(DuckCrossing.route(occupied: [0, 1, 7, 8, 9]) == [0, 1, 7, 8, 9])
        #expect(DuckCrossing.route(occupied: [0, 1, 12, 13, 14]) == nil)
        #expect(DuckCrossing.route(occupied: [10, 11, 13, 14]) == nil)
        #expect(DuckCrossing.route(occupied: [1, 2, 3, 4]) == nil)
    }

    @Test func familyRoundsIntroduceNewSpeciesAndAlwaysContainThreeUniquePairs() {
        let rounds = (0..<AnimalFamilies.speciesCount).map { AnimalFamilies(round: $0) }
        #expect(Set(rounds[1].animals) == [2, 3, 4])
        #expect(Set(rounds.flatMap(\.animals)).count == AnimalFamilies.speciesCount)
        for round in rounds { #expect(Set(round.animals).count == 3) }
        var second = rounds[1]
        for animal in second.animals {
            let accepted = second.match(baby: animal, parent: animal)
            #expect(accepted)
        }
        #expect(second.isComplete)
    }

    @Test func staggeredStarterStonesAlwaysLeaveASolvableBend() {
        for _ in 0..<80 {
            let starter = DuckCrossing.starterStones()
            #expect(starter.count == 2)
            #expect(Set(starter.map { $0 / DuckCrossing.columns }).count == 2)
            guard let solution = DuckCrossing.starterRoute(through: starter) else {
                Issue.record("Starter stones have no solution")
                continue
            }
            let placed = Set(solution)
            #expect(starter.isSubset(of: placed))
            #expect(placed.subtracting(starter).count == DuckCrossing.playerStones)
            #expect(DuckCrossing.route(occupied: placed) == solution)
            for stone in placed.subtracting(starter) {
                #expect(DuckCrossing.route(occupied: placed.subtracting([stone])) == nil)
            }
        }
    }

    @Test func languageOverridesRegionAndActivitiesHaveTwoTranslations() {
        #expect(!(FarmLanguagePreference.automatic.resolved(for: Locale(identifier: "nl_BE")) == .english))
        #expect((FarmLanguagePreference.automatic.resolved(for: Locale(identifier: "nl_GB")) == .english))
        #expect((FarmLanguagePreference.english.resolved(for: Locale(identifier: "nl_NL")) == .english))
        #expect(!(FarmLanguagePreference.dutch.resolved(for: Locale(identifier: "nl_US")) == .english))
        for game in EastGame.allCases {
            #expect(game.title(true) != game.title(false))
            #expect(game.instruction(true) != game.instruction(false))
        }
    }
}
