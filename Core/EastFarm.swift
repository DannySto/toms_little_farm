import Foundation

enum EastGame: String, CaseIterable, Identifiable {
    case families, bunny, fence, ducklings
    var id: String { rawValue }

    func title(_ english: Bool) -> String {
        switch self {
        case .families: english ? "Match the baby animals" : "Jong en oud"
        case .bunny: english ? "Hide and seek" : "Verstoppertje"
        case .fence: english ? "Fix the fence" : "Maak het hek"
        case .ducklings: english ? "Help the ducklings cross" : "De vijver"
        }
    }

    func instruction(_ english: Bool) -> String {
        switch self {
        case .families: english ? "Bring each baby to its parent." : "Breng elk kleintje naar zijn ouder."
        case .bunny: english ? "Find the little rabbit." : "Zoek het konijntje."
        case .fence: english ? "Place the planks in the empty spaces." : "Plaats de planken in de open plekken."
        case .ducklings: english ? "Make a path of stones across the water." : "Maak een pad van stenen door het water."
        }
    }

    func title(in language: FarmLanguage) -> String {
        guard language == .spanish else { return title(language == .english) }
        return switch self {
        case .families: "Crías y padres"
        case .bunny: "El escondite"
        case .fence: "Arregla la valla"
        case .ducklings: "Ayuda a los patitos"
        }
    }

    func instruction(in language: FarmLanguage) -> String {
        guard language == .spanish else { return instruction(language == .english) }
        return switch self {
        case .families: "Lleva a cada cría con su mamá o su papá."
        case .bunny: "Busca al conejito."
        case .fence: "Coloca las tablas en los huecos."
        case .ducklings: "Haz un camino de piedras por el agua."
        }
    }

    static func ducklingsOpeningVoiceFile(in language: FarmLanguage) -> String {
        language == .spanish ? "ayuda-a-los-patitos" : ducklingsOpeningVoiceFile(language == .english)
    }

    func voiceFile(in language: FarmLanguage) -> String {
        guard language == .spanish else { return voiceFile(language == .english) }
        return switch self {
        case .families: "cada-cria"
        case .bunny: "busca-el-conejito"
        case .fence: "coloca-las-tablas"
        case .ducklings: "haz-un-camino-de-piedras"
        }
    }

    static func ducklingsOpeningVoiceFile(_ english: Bool) -> String {
        english ? "can-you-help-the-ducklings-cross" : "kan-jij-de-eendjes-helpen-oversteken"
    }

    func voiceFile(_ english: Bool) -> String {
        switch self {
        case .families: english ? "bring-each-little-one-to-its-parent" : "breng-elk-kleintje-naar-zijn-ouder"
        case .bunny: english ? "find-the-little-rabbit" : "zoek-het-konijntje"
        case .fence: english ? "place-the-planks-in-the-empty-spaces" : "plaats-de-planken-in-de-open-plekken"
        case .ducklings: english ? "make-a-path-of-stones-through-the-water" : "maak-een-pad-van-stenen-door-het-water"
        }
    }
}

struct FarmPlacements: Codable {
    private(set) var pieces: [Int: Int] = [:]

    @discardableResult mutating func place(_ piece: Int, at slot: Int) -> Bool {
        guard !pieces.contains(where: { $0.key != piece && $0.value == slot }) else { return false }
        pieces[piece] = slot
        return true
    }

    mutating func returnToTray(_ piece: Int) { pieces.removeValue(forKey: piece) }
}

struct FenceProgress: Codable {
    static let plankCount = 8
    var placements = FarmPlacements()
    var drivenNails: Set<Int> = []

    var isComplete: Bool { drivenNails.count == Self.plankCount * 2 }

    func retainingTwoRows() -> Self {
        var updated = Self()
        for (_, slot) in placements.pieces.sorted(by: { $0.value < $1.value })
            where (0..<Self.plankCount).contains(slot) {
            updated.placements.place(slot, at: slot)
        }
        updated.drivenNails = drivenNails.filter { updated.placements.pieces[$0 / 2] != nil && $0 >= 0 }
        return updated
    }

    var isValid: Bool {
        let slots = Set(placements.pieces.values)
        return placements.pieces.count == slots.count
            && placements.pieces.keys.allSatisfy { (0..<Self.plankCount).contains($0) }
            && slots.allSatisfy { (0..<Self.plankCount).contains($0) }
            && drivenNails.allSatisfy { (0..<(Self.plankCount * 2)).contains($0) && slots.contains($0 / 2) }
    }
}

struct AnimalFamilies {
    static let speciesCount = 11
    let animals: [Int]
    private(set) var matched: Set<Int> = []

    init(round: Int = 0) {
        animals = (0..<3).map { (round % Self.speciesCount * 2 + $0) % Self.speciesCount }
    }

    @discardableResult mutating func match(baby: Int, parent: Int) -> Bool {
        guard animals.contains(baby), baby == parent else { return false }
        return matched.insert(baby).inserted
    }

    var isComplete: Bool { matched.count == animals.count }
}

struct BunnyRound {
    static let placeCount = 5
    let hidingPlace: Int
    init(previous: Int? = nil) {
        hidingPlace = (0..<Self.placeCount).filter { $0 != previous }.randomElement() ?? 0
    }
    func findsBunny(at place: Int) -> Bool { place == hidingPlace }
}

enum DuckCrossing {
    static let rows = 4
    static let columns = 5
    static let places = 0..<(rows * columns)
    static let playerStones = columns - 2

    static func starterStones() -> Set<Int> {
        let startRow = Int.random(in: 0..<rows)
        let endRow = (0..<rows).filter { abs($0 - startRow) == 1 }.randomElement() ?? 0
        let turn = Int.random(in: 1..<columns)
        return [
            startRow * columns + Int.random(in: 0..<turn),
            endRow * columns + Int.random(in: turn..<columns)
        ]
    }

    static func starterRoute(through starter: Set<Int>) -> [Int]? {
        guard starter.count == 2, starter.allSatisfy(places.contains) else { return nil }
        let ordered = starter.sorted { $0 % columns < $1 % columns }
        let first = ordered[0], last = ordered[1]
        let a = first / columns, b = last / columns
        let turn = first % columns + 1
        guard abs(a - b) == 1, turn <= last % columns else { return nil }
        return (0..<turn).map { a * columns + $0 } + (turn..<columns).map { b * columns + $0 }
    }

    static func route(occupied: Set<Int>) -> [Int]? {
        guard occupied.count == columns, occupied.allSatisfy(places.contains) else { return nil }
        let byColumn = occupied.sorted { $0 % columns < $1 % columns }
        guard byColumn.enumerated().allSatisfy({ $0.offset == $0.element % columns }) else { return nil }

        let rowChanges = zip(byColumn, byColumn.dropFirst()).map { abs($0 / columns - $1 / columns) }
        guard rowChanges.allSatisfy({ $0 <= 1 }), rowChanges.contains(1) else { return nil }
        return byColumn
    }

}

enum FarmMapGesture {
    static func isSwipe(horizontal: CGFloat, vertical: CGFloat, direction: CGFloat) -> Bool {
        horizontal * direction >= 48 && abs(horizontal) > abs(vertical) * 1.4
    }
}
