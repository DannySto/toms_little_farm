import Foundation

/// Voice clips and effects share a queue so instructions never cover animal calls.
public enum AudioCue: Equatable, Sendable {
    case voice(VoiceLine)
    case optionalVoice(String)
    case narration(file: String, text: String, language: String)
    case recording(String)
    case pause(TimeInterval)
}

public enum VoiceLine: String, CaseIterable, Sendable {
    case greeting = "hoi-kom-je-spelen"
    case feed = "wat-eet-ik"
    case wash = "wil-je-mij-wassen"
    case brush = "wil-je-mij-borstelen"
    case rinse = "kun-je-mij-afspoelen"
    case animalQuiz = "welk-dier-hoor-je"
    case wellDone = "goed-gedaan"
    case excellent = "je-bent-geweldig"
    case takeHayToBarn = "breng-de-hooibaal-naar-de-schuur"
    case catchApples = "vang-de-appels-in-de-mand"
    case waterTree = "geef-de-boom-water"
    case barnWelcome = "welkom-in-de-stal-en-maak-een-keuze"
    case plantSeeds = "plant-de-zaadjes-in-de-aarde"
    case waterSeeds = "geef-de-zaadjes-water"
    case harvestVegetables = "doe-de-groente-in-de-mand"
    case whiteEgg = "zoek-het-witte-ei"
    case brownEgg = "zoek-het-bruine-ei"
    case twoWhiteEggs = "zoek-de-2-witte-eieren"
    case threeWhiteEggs = "zoek-de-3-witte-eieren"
    case fourWhiteEggs = "zoek-de-4-witte-eieren"
    case twoBrownEggs = "zoek-de-2-bruine-eieren"
    case threeBrownEggs = "zoek-de-3-bruine-eieren"
    case fourBrownEggs = "zoek-de-4-bruine-eieren"
    case one = "een"
    case two = "twee"
    case three = "drie"
    case four = "vier"

    func recording(in language: FarmLanguage) -> (name: String, directory: String) {
        switch language {
        case .dutch: (rawValue, "voices")
        case .english: (englishRecordingName, "voices/en")
        case .spanish: (spanishRecordingName, "voices/es")
        }
    }

    private var englishRecordingName: String {
        switch self {
        case .greeting: "hi-come-play-on-the-farm"
        case .feed: "what-do-i-eat"
        case .wash: "can-you-wash-me"
        case .brush: "can-you-brush-me"
        case .rinse: "can-you-rinse-me"
        case .animalQuiz: "what-animal-do-you-hear"
        case .wellDone: "well-done"
        case .excellent: "you-did-a-great-job"
        case .takeHayToBarn: "take-the-bale-of-hay-to-the-barn"
        case .catchApples: "catch-the-apples-in-the-basket"
        case .waterTree: "water-the-tree"
        case .barnWelcome: "welcome-to-the-barn-pick-a-game"
        case .plantSeeds: "plant-the-seeds-in-the-soil"
        case .waterSeeds: "water-the-seeds"
        case .harvestVegetables: "put-the-vegetables-in-the-basket"
        case .whiteEgg: "find-the-white-egg"
        case .brownEgg: "find-the-brown-egg"
        case .twoWhiteEggs: "find-the-two-white-eggs"
        case .twoBrownEggs: "find-the-two-brown-eggs"
        case .threeWhiteEggs: "find-the-three-white-eggs"
        case .threeBrownEggs: "find-the-three-brown-eggs"
        case .fourWhiteEggs: "find-the-four-white-eggs"
        case .fourBrownEggs: "find-the-four-brown-eggs"
        case .one: "one"
        case .two: "two"
        case .three: "three"
        case .four: "four"
        }
    }

    private var spanishRecordingName: String {
        switch self {
        case .greeting: "hola-quieres-jugar"
        case .feed: "que-como"
        case .wash: "lavar"
        case .brush: "cepillar"
        case .rinse: "enjuagar"
        case .animalQuiz: "que-animal-oyes"
        case .wellDone: "bien-hecho"
        case .excellent: "lo-has-hecho-genial"
        case .takeHayToBarn: "lleva-la-bala-de-heno"
        case .catchApples: "atrapa-las-manzanas"
        case .waterTree: "riega-el-arbol"
        case .barnWelcome: "bienvenido-al-granero"
        case .plantSeeds: "planta-las-semillas"
        case .waterSeeds: "riega-las-semillas"
        case .harvestVegetables: "pon-las-verduras-en-la-cesta"
        case .whiteEgg: "busca-el-huevo-blanco"
        case .brownEgg: "busca-el-huevo-marron"
        case .twoWhiteEggs: "busca-los-dos-huevos-blancos"
        case .threeWhiteEggs: "busca-los-tres-huevos-blancos"
        case .fourWhiteEggs: "busca-los-cuatro-huevos-blancos"
        case .twoBrownEggs: "busca-los-dos-huevos-marrones"
        case .threeBrownEggs: "busca-los-tres-huevos-marrones"
        case .fourBrownEggs: "busca-los-cuatro-huevos-marrones"
        case .one: "uno"
        case .two: "dos"
        case .three: "tres"
        case .four: "cuatro"
        }
    }

    static func eggRequest(color: EggColor, count: Int) -> Self? {
        let adjective = color.plural
        let name = count == 1 ? "zoek-het-\(adjective)-ei" : "zoek-de-\(count)-\(adjective)-eieren"
        return Self(rawValue: name)
    }

    static func eggCount(_ count: Int) -> Self? {
        switch count {
        case 1: .one
        case 2: .two
        case 3: .three
        case 4: .four
        default: nil
        }
    }
}
