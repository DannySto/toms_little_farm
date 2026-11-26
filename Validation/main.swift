import Foundation
import CoreGraphics

func check(_ condition: @autoclosure () -> Bool, _ message: String) {
    guard condition() else { fatalError(message) }
}
let animals = try ContentLoader.animals(data: Data(contentsOf: URL(fileURLWithPath: "Content/animals.json")))
check(animals.count == 12, "Twelve animals required")
for animal in animals {
    for food in Food.allCases {
        check(FeedingRule.accepts(food, animal: animal) == animal.foods.contains(food.rawValue), "Feeding mismatch")
    }
}
var garden = Garden()
for phase in [Growth.planted, .watered, .growing, .ready, .harvested, .empty] {
    _ = garden.advance(0); check(garden.plots[0] == phase, "Growth transition")
}
for color in EggColor.allCases {
    var eggs = EggBasket(targetColor: color)
    for (i, eggColor) in eggs.colors.enumerated() {
        if color == eggColor {
            let expectedCount = eggs.count + 1
            check(eggs.collect(i) == .collected(expectedCount), "Collect matching egg")
            check(eggs.collect(i) == .ignored, "Duplicate egg")
        } else {
            check(eggs.collect(i) == .wrongColor, "Reject wrong color")
        }
    }
    check(eggs.isComplete, "All requested eggs collected")
    eggs.reset(); check(eggs.count == 0, "Reset")
}
var quiz = Quiz(); var previous = ""
for _ in 0..<32 {
    let options = quiz.next(animals: animals)
    check(Set(options.map(\.id)).count == 3, "Distinct quiz options")
    check(options.contains { $0.id == quiz.answer }, "Answer in choices")
    check(quiz.accepts(quiz.answer) && !quiz.accepts("invalid"), "Quiz answer")
    check(quiz.answer != previous, "No immediate repeat")
    previous = quiz.answer
}
var mask = CareMask()
mask.clean(from: .zero, to: CGPoint(x: 1000, y: 0), spots: (0..<CareMask.spotCount).map { CGPoint(x: CGFloat($0*40),y: 0) })
check(mask.dirty.isEmpty, "Fast swipe must clean interpolated path")
var tractor = TractorState()
tractor.move(delta: -100); check(tractor.position == 0, "Reverse movement")
tractor.move(delta: 450); check(!tractor.loaded, "Passing hay does not load")
check(tractor.stop() == .pickedUp && tractor.loaded, "Stop to pick up")
tractor.move(delta: 400); check(!tractor.delivered, "Passing barn does not unload")
check(tractor.stop() == .delivered && tractor.delivered, "Stop to deliver")
tractor.beginReturn()
check(tractor.advanceReturn(delta: 2000), "Return completes")
check(tractor.position == TractorState.startPosition && !tractor.delivered, "New round")
let prefs = Preferences(defaults: UserDefaults(suiteName: "farm-validation")!)
prefs.sound = false; prefs.music = true; prefs.lastActivity = "feed"
let loaded = Preferences(defaults: UserDefaults(suiteName: "farm-validation")!)
check(!loaded.sound && loaded.music && loaded.lastActivity == "feed", "Persistence")
UserDefaults(suiteName: "farm-validation")!.removePersistentDomain(forName: "farm-validation")
print("PASS: content, feeding, growth, eggs, 32 quiz rounds, fast swipes, tractor and persistence")
