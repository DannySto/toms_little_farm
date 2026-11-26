import Foundation
import CoreGraphics

enum Backdrop: String {
    case map = "FarmMapBackground"
    case barn = "BarnBackground"
    case field = "FieldBackground"
    case garden = "GardenBackground"
    case coop = "CoopBackground"
    case orchard = "OrchardBackground"

    var showsSun: Bool {
        switch self {
        case .map, .field, .garden, .orchard: true
        case .barn, .coop: false
        }
    }

    // Texture coordinates for the sky around each painted cloud.
    var outdoorCloudWindows: [CGRect] {
        switch self {
        case .map:
            [CGRect(x: 0.165, y: 0.827, width: 0.173, height: 0.173),
             CGRect(x: 0.695, y: 0.857, width: 0.115, height: 0.121),
             CGRect(x: 0.850, y: 0.862, width: 0.136, height: 0.121)]
        case .field:
            [CGRect(x: 0.151, y: 0.819, width: 0.171, height: 0.178),
             CGRect(x: 0.669, y: 0.850, width: 0.115, height: 0.122),
             CGRect(x: 0.830, y: 0.851, width: 0.134, height: 0.124)]
        case .garden:
            [CGRect(x: 0.150, y: 0.841, width: 0.165, height: 0.157),
             CGRect(x: 0.692, y: 0.874, width: 0.120, height: 0.115)]
        case .orchard:
            [CGRect(x: 0.051, y: 0.769, width: 0.232, height: 0.228),
             CGRect(x: 0.319, y: 0.857, width: 0.144, height: 0.139),
             CGRect(x: 0.827, y: 0.797, width: 0.165, height: 0.187)]
        case .barn, .coop: []
        }
    }
}

enum GreetingSchedule {
    static let openingDelay: TimeInterval = 2
    static let repeatInterval: TimeInterval = 90
}

enum QuizSlideDirection: CGFloat, CaseIterable {
    case left = -1
    case right = 1

    func exitOffset(sceneWidth: CGFloat) -> CGFloat { rawValue * (sceneWidth + 130) }
    func entranceOffset(sceneWidth: CGFloat) -> CGFloat { -exitOffset(sceneWidth: sceneWidth) }
}

public enum Activity: String, CaseIterable, Codable, Sendable {
    case feed, care, tractor, garden, eggs, sounds, apples
    public var title: String { title(in: .dutch) }
    func title(in language: FarmLanguage) -> String { switch self {
    case .feed: return language.text("Dieren voeren", "Feed the animals")
    case .care: return language.text("Lekker schoon", "Wash and brush")
    case .tractor: return language.text("Met de tractor", "Drive the tractor")
    case .garden: return language.text("De moestuin", "The vegetable garden")
    case .eggs: return language.text("Eieren zoeken", "Find the eggs")
    case .sounds: return language.text("Wie hoor je?", "What animal do you hear?")
    case .apples: return language.text("Appels vangen", "Catch apples")
    } }
    public var symbol: String { switch self {
    case .feed: return "🥕"; case .care: return "🧽"; case .tractor: return "🚜"
    case .garden: return "🌱"; case .eggs: return "🥚"; case .sounds: return "🎵"; case .apples: return "🍎"
    } }
}
public struct Animal: Codable, Identifiable, Equatable, Sendable {
    public let id: String
    public let name: String
    public let illustration: String
    /// Name of the bundled WAV recording, without its extension.
    public let sound: String
    public let foods: [String]
    public let activities: [Activity]
    public let idleDuration: Double

    func name(in language: FarmLanguage) -> String {
        if language == .spanish { return SpanishText.animalNames[id] ?? id.capitalized }
        return language == .english ? id.capitalized : name
    }
}
public enum Food: String, CaseIterable, Codable, Sendable {
    case hay, grain, carrot, apple, tomato, peas, dogFood, catFood, fish
    public var symbol: String { switch self {
        case .hay: "🌾"; case .grain: "🌽"; case .carrot: "🥕"; case .apple: "🍎"
        case .tomato: "🍅"; case .peas: "🫛"; case .dogFood: "🦴"
        case .catFood: "🥣"; case .fish: "🐟"
    } }
    public var title: String { title(in: .dutch) }
    func title(in language: FarmLanguage) -> String { switch self {
        case .hay: language.text("Hooi", "Hay"); case .grain: language.text("Graan", "Grain"); case .carrot: language.text("Wortel", "Carrot"); case .apple: language.text("Appel", "Apple")
        case .tomato: language.text("Tomaat", "Tomato"); case .peas: language.text("Erwten", "Peas"); case .dogFood: language.text("Bot", "Bone")
        case .catFood: language.text("Bakje melk", "Bowl of milk"); case .fish: language.text("Vis", "Fish")
    } }

}
public enum Phase: Equatable, Sendable { case exploring, playing, celebrating }
public struct FeedingRule {
    public static func accepts(_ food: Food, animal: Animal) -> Bool { animal.foods.contains(food.rawValue) }
}
public enum FeedingChoices {
    /// Every accepted food is present; fill the remaining slots with random distractors.
    public static func make(for animal: Animal, previous: [Food] = []) -> [Food] {
        let accepted = Food.allCases.filter { animal.foods.contains($0.rawValue) }
        let distractors = Food.allCases.filter { !animal.foods.contains($0.rawValue) }.shuffled()
        var choices = accepted + distractors.prefix(max(0, 5 - accepted.count))
        if Set(choices) == Set(previous), choices.count > accepted.count,
           let alternative = distractors.first(where: { !choices.contains($0) }) {
            choices[choices.count - 1] = alternative
        }
        return choices.shuffled()
    }
}
public struct FeedingProgress {
    public private(set) var given: Set<Food> = []
    public init() {}
    @discardableResult public mutating func give(_ food: Food, to animal: Animal) -> Bool {
        guard FeedingRule.accepts(food, animal: animal) else { return false }
        return given.insert(food).inserted
    }
    public func remaining(for animal: Animal) -> Int {
        Set(animal.foods).subtracting(given.map(\.rawValue)).count
    }

    public func isComplete(for animal: Animal) -> Bool { remaining(for: animal) == 0 }
}
public struct CareSequence {
    public private(set) var remaining: [CareTool] = CareTool.allCases.shuffled()
    public init() {}
    public var tool: CareTool { remaining.first ?? .sponge }
    public var isComplete: Bool { remaining.isEmpty }
    public mutating func completeTool() { if !remaining.isEmpty { remaining.removeFirst() } }
}
public enum Growth: Int, Codable, Sendable { case empty, planted, watered, growing, ready, harvested }
struct GardenVoicePrompts {
    private var gaveWaterPrompt = false
    private var gaveHarvestPrompt = false

    mutating func afterPlanting(seedsRemaining: Int) -> VoiceLine? {
        guard seedsRemaining == 0, !gaveWaterPrompt else { return nil }
        gaveWaterPrompt = true
        return .waterSeeds
    }

    mutating func afterGrowth(hasRipeCrop: Bool) -> VoiceLine? {
        guard hasRipeCrop, !gaveHarvestPrompt else { return nil }
        gaveHarvestPrompt = true
        return .harvestVegetables
    }
}

public struct Garden: Sendable {
    public private(set) var plots = Array(repeating: Growth.empty, count: 4)
    public init() {}
    @discardableResult public mutating func advance(_ index: Int) -> Bool {
        guard plots.indices.contains(index) else { return false }
        plots[index] = Growth(rawValue: (plots[index].rawValue + 1) % 6)!
        return true
    }
}
public enum EggColor: String, CaseIterable, Sendable {
    case white, brown
    public var plural: String { self == .white ? "witte" : "bruine" }
}
public enum EggDrop: Equatable, Sendable {
    case collected(Int), wrongColor, ignored
}
public struct EggBasket: Sendable {
    static let sessionGoal = 50
    public private(set) var colors: [EggColor]
    public private(set) var collected: Set<Int> = []
    public private(set) var totalCollected = 0
    public private(set) var targetColor: EggColor
    public init(targetColor: EggColor = EggColor.allCases.randomElement()!, colors: [EggColor]? = nil) {
        self.targetColor = targetColor
        self.colors = colors ?? Self.randomColors()
    }
    init(resumingTotal total: Int) {
        self.init()
        totalCollected = (0..<Self.sessionGoal).contains(total) ? total : 0
    }
    private static func randomColors() -> [EggColor] {
        let whites = Int.random(in: 1...4)
        return (Array(repeating: EggColor.white, count: whites)
            + Array(repeating: EggColor.brown, count: 5 - whites)).shuffled()
    }
    public var instruction: String { instruction(in: .dutch) }
    func instruction(in language: FarmLanguage) -> String {
        if language == .spanish {
            let color = targetColor == .white ? "blanco" : "marrón"
            return goal == 1 ? "Busca el huevo \(color)" : "Busca los \(SpanishText.number(goal)) huevos \(targetColor == .white ? "blancos" : "marrones")"
        }
        if language == .english {
            return goal == 1 ? "Find the \(targetColor.rawValue) egg" : "Find the \(goal) \(targetColor.rawValue) eggs"
        }
        if goal == 1 { return "Zoek het \(targetColor.plural) ei" }
        return "Zoek de \(goal) \(targetColor.plural) eieren"
    }
    public var count: Int { collected.count }
    public var goal: Int { colors.filter { $0 == targetColor }.count }
    public var isComplete: Bool { count == goal }
    private(set) var isSessionComplete = false
    var savedTotal: Int { isSessionComplete ? 0 : min(totalCollected, Self.sessionGoal - 1) }
    @discardableResult public mutating func collect(_ index: Int) -> EggDrop {
        guard !isSessionComplete, colors.indices.contains(index), !collected.contains(index) else { return .ignored }
        guard colors[index] == targetColor else { return .wrongColor }
        collected.insert(index)
        totalCollected += 1
        isSessionComplete = totalCollected >= Self.sessionGoal && isComplete
        return .collected(count)
    }
    public mutating func reset(targetColor: EggColor = EggColor.allCases.randomElement()!, colors: [EggColor]? = nil) {
        collected.removeAll()
        self.targetColor = targetColor
        self.colors = colors ?? Self.randomColors()
    }
}
public struct Quiz: Sendable {
    public private(set) var round = 0
    public private(set) var answer = ""
    public init() {}
    public mutating func next(animals: [Animal]) -> [Animal] {
        guard !animals.isEmpty else { return [] }
        let start = round % animals.count
        let choices = (0..<min(3, animals.count)).map { animals[(start + $0) % animals.count] }
        answer = choices[round % choices.count].id
        round += 1
        return choices
    }
    public func accepts(_ id: String) -> Bool { id == answer }
}
public enum CareTool: String, CaseIterable, Sendable {
    case sponge, brush, shower

    public var title: String {
        switch self {
        case .sponge: "Spons"
        case .brush: "Borstel"
        case .shower: "Douche"
        }
    }
    var voiceLine: VoiceLine {
        switch self {
        case .sponge: .wash
        case .brush: .brush
        case .shower: .rinse
        }
    }
    public var request: String {
        switch self {
        case .sponge: "Wil je mij wassen?"
        case .brush: "Wil je mij borstelen?"
        case .shower: "Kun je mij afspoelen?"
        }
    }
    public var instruction: String { instruction(in: .dutch) }
    func instruction(in language: FarmLanguage) -> String {
        switch self {
        case .sponge: language.text("Wil je mij met de spons wassen? Sleep de spons over mijn vacht.", "Can you wash me with the sponge? Move it over my coat.")
        case .brush: language.text("Wil je mij borstelen? Sleep de borstel over mijn vacht.", "Can you brush me? Move the brush over my coat.")
        case .shower: language.text("Kun je mij afspoelen? Sleep de douche over mijn vacht.", "Can you rinse me? Move the shower head over my coat.")
        }
    }
    public var correction: String {
        switch self {
        case .sponge: "Hmm, ik word liever met de spons gewassen."
        case .brush: "Hmm, ik word liever geborsteld."
        case .shower: "Hmm, ik wil graag afgespoeld worden."
        }
    }
}

public struct CareMask: Sendable {
    public static let spotCount = 24
    public private(set) var dirty: Set<Int> = Set(0..<Self.spotCount)
    public init() {}
    public mutating func clean(from: CGPoint, to: CGPoint, spots: [CGPoint], radius: CGFloat = 38) {
        let dx = to.x - from.x, dy = to.y - from.y
        let length = dx * dx + dy * dy
        for (i, spot) in spots.enumerated() {
            let t = length == 0 ? 0 : max(0, min(1, ((spot.x-from.x)*dx + (spot.y-from.y)*dy)/length))
            if hypot(spot.x-from.x-t*dx, spot.y-from.y-t*dy) <= radius { dirty.remove(i) }
        }
    }
}
public struct TractorState: Codable, Sendable {
    static let barnCapacity = 18
    public enum StopResult { case none, pickedUp, delivered }
    public static let startPosition: Double = 100
    public static let hayPosition: Double = 450
    public static let barnPosition: Double = 850
    public static let parkingTolerance: Double = 20
    // Include the trailer in the offscreen margin.
    private static let leftEdge: Double = -220
    private static let rightEdge: Double = 1244
    public private(set) var position: Double = startPosition
    public private(set) var loaded = false
    public private(set) var delivered = false
    public private(set) var deliveredCount = 0
    public private(set) var returning = false
    private var returnDistance: Double = 0
    var isComplete: Bool { deliveredCount >= Self.barnCapacity }
    public init() {}

    private mutating func advance(_ delta: Double) {
        let span = Self.rightEdge - Self.leftEdge
        position = Self.leftEdge + ((position + delta - Self.leftEdge)
            .truncatingRemainder(dividingBy: span) + span).truncatingRemainder(dividingBy: span)
    }

    public mutating func move(delta: Double) {
        guard !delivered, delta.isFinite else { return }
        advance(delta)
    }

    /// Passing either stop never transfers cargo; the driver must release the control.
    public mutating func stop() -> StopResult {
        guard !delivered else { return .none }
        if !loaded, abs(position - Self.hayPosition) <= Self.parkingTolerance {
            loaded = true
            return .pickedUp
        }
        if loaded, abs(position - Self.barnPosition) <= Self.parkingTolerance {
            loaded = false
            delivered = true
            deliveredCount += 1
            return .delivered
        }
        return .none
    }

    public mutating func beginReturn() {
        guard delivered, !returning, !isComplete else { return }
        returning = true
        returnDistance = Self.rightEdge - position + Self.startPosition - Self.leftEdge
    }

    /// Clamp the final step so even a long frame stops exactly at the next round's start.
    @discardableResult public mutating func advanceReturn(delta: Double) -> Bool {
        guard returning, delta.isFinite, delta > 0 else { return false }
        let step = min(delta, returnDistance)
        advance(step)
        returnDistance -= step
        if returnDistance <= 0 {
            let total = deliveredCount
            self = Self()
            deliveredCount = total
            return true
        }
        return false
    }
}
struct AppStoreRelease: Decodable {
    let bundleId: String
    let version: String
    let trackId: Int

    var storeURL: URL? { URL(string: "https://apps.apple.com/app/id\(trackId)") }

    static func isNewer(_ offered: String, than installed: String) -> Bool {
        func components(_ version: String) -> [Int]? {
            let parts = version.split(separator: ".", omittingEmptySubsequences: false)
            let numbers = parts.compactMap { part in
                part.utf8.allSatisfy { (48...57).contains($0) } ? Int(part) : nil
            }
            return !parts.isEmpty && parts.count == numbers.count ? numbers : nil
        }
        guard let left = components(offered), let right = components(installed) else { return false }
        for index in 0..<max(left.count, right.count) {
            let newer = index < left.count ? left[index] : 0
            let current = index < right.count ? right[index] : 0
            if newer != current { return newer > current }
        }
        return false
    }

    static func lookup(in data: Data, bundleID: String) throws -> AppStoreRelease? {
        struct Response: Decodable { let results: [AppStoreRelease] }
        return try JSONDecoder().decode(Response.self, from: data).results.first {
            $0.bundleId == bundleID && $0.trackId > 0
        }
    }
}

enum FarmLanguage: String {
    case dutch = "nl"
    case english = "en"
    case spanish = "es"

    static func automatic(for locale: Locale = .current) -> Self {
        switch locale.region?.identifier {
        case "NL", "BE", "SR", "AW", "CW", "SX", "BQ": return .dutch
        case nil: return locale.language.languageCode?.identifier == "nl" ? .dutch : (locale.language.languageCode?.identifier == "es" ? .spanish : .english)
        case "ES", "MX", "AR", "CO", "CL", "PE", "VE", "EC", "GT", "CU", "BO", "DO", "HN", "PY", "SV", "NI", "CR", "PA", "UY", "PR": return .spanish
        default: return .english
        }
    }

    var voiceDirectory: String {
        switch self {
        case .dutch: "voices"
        case .english: "voices/en"
        case .spanish: "voices/es"
        }
    }

    var speechCode: String { self == .dutch ? "nl-NL" : (self == .spanish ? "es-ES" : "en-GB") }

    func text(_ dutch: String, _ english: String) -> String {
        self == .dutch ? dutch : (self == .spanish ? SpanishText.translate(english) : english)
    }
}

enum FarmLanguagePreference: String {
    static let storageKey = "farmLanguage"
    case automatic, dutch, english, spanish

    func resolved(for locale: Locale) -> FarmLanguage {
        switch self {
        case .automatic: .automatic(for: locale)
        case .dutch: .dutch
        case .english: .english
        case .spanish: .spanish
        }
    }
}

public final class Preferences {
    private let defaults: UserDefaults
    public init(defaults: UserDefaults = .standard) { self.defaults = defaults }
    var language: FarmLanguage {
        let stored = defaults.string(forKey: FarmLanguagePreference.storageKey) ?? ""
        return (FarmLanguagePreference(rawValue: stored) ?? .automatic).resolved(for: .current)
    }
    public var sound: Bool {
        get { defaults.object(forKey: "sound") as? Bool ?? true }
        set {
            if defaults.object(forKey: "spokenInstructions") == nil {
                defaults.set(sound, forKey: "spokenInstructions")
            }
            defaults.set(newValue, forKey: "sound")
        }
    }
    public var music: Bool {
        get { defaults.object(forKey: "music") as? Bool ?? true }
        set {
            if defaults.object(forKey: "animalAmbience") == nil {
                defaults.set(music, forKey: "animalAmbience")
            }
            defaults.set(newValue, forKey: "music")
        }
    }
    public var animalAmbience: Bool {
        get { defaults.object(forKey: "animalAmbience") as? Bool ?? music }
        set { defaults.set(newValue, forKey: "animalAmbience") }
    }
    public var spokenInstructions: Bool {
        get { defaults.object(forKey: "spokenInstructions") as? Bool ?? sound }
        set { defaults.set(newValue, forKey: "spokenInstructions") }
    }
    var fenceProgress: FenceProgress {
        get {
            let current = defaults.data(forKey: "eastFenceProgressTwoRows")
            guard let data = current ?? defaults.data(forKey: "eastFenceProgress"),
                  let saved = try? JSONDecoder().decode(FenceProgress.self, from: data) else { return FenceProgress() }
            let progress = current == nil ? saved.retainingTwoRows() : saved
            return progress.isValid ? progress : FenceProgress()
        }
        set { defaults.set(try? JSONEncoder().encode(newValue), forKey: "eastFenceProgressTwoRows") }
    }
    var tractorProgress: TractorState {
        get {
            guard let data = defaults.data(forKey: "tractorProgress"),
                  let progress = try? JSONDecoder().decode(TractorState.self, from: data),
                  !progress.isComplete else { return TractorState() }
            return progress
        }
        set {
            if newValue.isComplete { defaults.removeObject(forKey: "tractorProgress") }
            else { defaults.set(try? JSONEncoder().encode(newValue), forKey: "tractorProgress") }
        }
    }
    var appleTotal: Int {
        get { defaults.integer(forKey: "appleTotal") }
        set { defaults.set((0..<AppleCatchScore.goal).contains(newValue) ? newValue : 0, forKey: "appleTotal") }
    }
    var eggTotal: Int {
        get { defaults.integer(forKey: "eggTotal") }
        set { defaults.set((0..<EggBasket.sessionGoal).contains(newValue) ? newValue : 0, forKey: "eggTotal") }
    }
    public var lastActivity: String? {
        get { defaults.string(forKey: "lastActivity") }
        set { defaults.set(newValue, forKey: "lastActivity") }
    }
}
public enum ContentLoader {
    public static func animals(data: Data) throws -> [Animal] {
        let animals = try JSONDecoder().decode([Animal].self, from: data)
        guard animals.count >= 3, Set(animals.map(\.id)).count == animals.count,
              animals.allSatisfy({ !$0.foods.isEmpty && Set($0.foods).count <= 5
                  && $0.foods.allSatisfy { Food(rawValue: $0) != nil } && $0.id != "" }) else { throw CocoaError(.fileReadCorruptFile) }
        return animals
    }
}

/// A complete mouse visit: walk in, optionally nibble, then cross or return.
public struct MouseWalk: Sendable {
    private enum Stage: Sendable { case approaching, eating, leaving, finished }
    private var stage = Stage.approaching
    private let entersFromLeft: Bool
    public let returnsToEntry: Bool
    public let snackX: Double?
    public private(set) var elapsed: Double = 0
    public private(set) var distance: Double = 0
    public private(set) var x: Double
    public private(set) var eatingElapsed: Double = 0
    public private(set) var hasEaten = false
    private var legTime: Double = 0

    public init(goingRight: Bool, returnsToEntry: Bool = false, snackX: Double? = nil) {
        entersFromLeft = goingRight
        self.returnsToEntry = returnsToEntry
        self.snackX = snackX.map { min(900, max(120, $0)) }
        x = goingRight ? -80 : 1104
    }
    public var goingRight: Bool { stage == .leaving && returnsToEntry ? !entersFromLeft : entersFromLeft }
    public var isEating: Bool { stage == .eating }
    public var speed: Double { isEating || isComplete ? 0 : 65 + 110 * (0.5 - 0.5 * cos(legTime * .pi * 2 / 5)) }
    public var isComplete: Bool { stage == .finished }
    public mutating func advance(delta: Double) {
        guard delta > 0, !isComplete else { return }
        elapsed += delta
        if isEating {
            eatingElapsed += delta
            if eatingElapsed >= 2.5 {
                hasEaten = true
                stage = .leaving
                legTime = 0
            }
            return
        }
        let entry = entersFromLeft ? -80.0 : 1104.0
        let farSide = entersFromLeft ? 1104.0 : -80.0
        let destination: Double
        if stage == .approaching { destination = snackX ?? (returnsToEntry ? 420 : farSide) }
        else { destination = returnsToEntry ? entry : farSide }
        let frequency = Double.pi * 2 / 5
        let next = legTime + delta
        let travel = max(0, 120 * delta - 55 / frequency * (sin(next * frequency) - sin(legTime * frequency)))
        let step = min(abs(destination - x), travel)
        x += destination > x ? step : -step
        distance += step
        legTime = next
        if abs(x - destination) < 0.000001 {
            x = destination
            if stage == .approaching && snackX != nil { stage = .eating }
            else if stage == .approaching && returnsToEntry { stage = .leaving; legTime = 0 }
            else { stage = .finished }
        }
    }
}
