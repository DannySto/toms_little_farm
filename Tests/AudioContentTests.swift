import AVFoundation
import CryptoKit
import Foundation
import Testing
#if SWIFT_PACKAGE
@testable import FarmLogic
#else
@testable import MijnKleineBoerderij
#endif

struct AudioContentTests {
    private func resource(_ name: String, extension ext: String) throws -> URL {
        #if SWIFT_PACKAGE
        let content = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Content")
        return content.appendingPathComponent(ext == "wav" ? "Audio/\(name).\(ext)" : "\(name).\(ext)")
        #else
        return try #require(Bundle.main.url(forResource: name, withExtension: ext))
        #endif
    }

    @Test func suppliedEastInstructionsDecode() throws {
        let dutch = EastGame.allCases.map { $0.voiceFile(false) }
            + [EastGame.ducklingsOpeningVoiceFile(false), "sla-de-spijker-met-de-hamer-vast", "kan-je-het-hek-maken"]
        let english = EastGame.allCases.map { $0.voiceFile(true) }
            + [EastGame.ducklingsOpeningVoiceFile(true), "hammer-the-nail-in-with-the-hammer"]
        for (folder, names) in [("voices", dutch), ("voices/en", english)] {
            for name in names {
                #if SWIFT_PACKAGE
                let url = URL(fileURLWithPath: #filePath)
                    .deletingLastPathComponent().deletingLastPathComponent()
                    .appendingPathComponent(folder).appendingPathComponent(name + ".mp3")
                #else
                let url = try #require(Bundle.main.url(forResource: name, withExtension: "mp3", subdirectory: folder))
                #endif
                let file = try AVAudioFile(forReading: url)
                #expect(file.length > 0)
            }
        }
    }

    @Test(arguments: [FarmLanguage.dutch, .english, .spanish])
    func allVoiceClipsAreBundledDecodableAndAudible(language: FarmLanguage) throws {
        for line in VoiceLine.allCases {
            let recording = line.recording(in: language)
            #if SWIFT_PACKAGE
            let url = URL(fileURLWithPath: #filePath)
                .deletingLastPathComponent().deletingLastPathComponent()
                .appendingPathComponent("\(recording.directory)/\(recording.name).mp3")
            #else
            let url = try #require(Bundle.main.url(forResource: recording.name,
                withExtension: "mp3", subdirectory: recording.directory))
            #endif
            let file = try AVAudioFile(forReading: url)
            let buffer = try #require(AVAudioPCMBuffer(pcmFormat: file.processingFormat,
                frameCapacity: AVAudioFrameCount(file.length)))
            try file.read(into: buffer)
            #expect(buffer.frameLength > 0, "\(url.lastPathComponent) contains no audio")
            let channels = try #require(buffer.floatChannelData)
            let samples = UnsafeBufferPointer(start: channels[0], count: Int(buffer.frameLength))
            #expect(samples.contains { abs($0) > 0.01 }, "\(url.lastPathComponent) is silent")
        }
    }

    @Test func tractorAndOrchardPromptsUseTheSuppliedFilenames() {
        #expect(VoiceLine.takeHayToBarn.rawValue == "breng-de-hooibaal-naar-de-schuur")
        #expect(VoiceLine.catchApples.rawValue == "vang-de-appels-in-de-mand")
        #expect(VoiceLine.waterTree.rawValue == "geef-de-boom-water")
    }

    @Test func generatedEggInstructionsAndCountsHaveMatchingVoiceClips() {
        let expected: [(EggColor, [VoiceLine])] = [
            (.white, [.whiteEgg, .twoWhiteEggs, .threeWhiteEggs, .fourWhiteEggs]),
            (.brown, [.brownEgg, .twoBrownEggs, .threeBrownEggs, .fourBrownEggs])
        ]
        for (color, lines) in expected {
            for (index, line) in lines.enumerated() {
                #expect(VoiceLine.eggRequest(color: color, count: index + 1) == line)
            }
        }
        #expect((1...4).compactMap(VoiceLine.eggCount) == [.one, .two, .three, .four])
        #expect(CareTool.allCases.map(\.voiceLine) == [.wash, .brush, .rinse])
    }

    private func animals() throws -> [Animal] {
        try ContentLoader.animals(data: Data(contentsOf: resource("animals", extension: "json")))
    }

    @Test func allTwelveAnimalsHavePlayableFiveFoodMenus() throws {
        let items = try animals()
        #expect(items.count == 12)
        #expect(Set(["goose", "donkey", "dog", "cat"]).isSubset(of: Set(items.map(\.id))))
        for animal in items {
            let choices = FeedingChoices.make(for: animal)
            #expect(choices.count == 5)
            #expect(Set(animal.foods).isSubset(of: Set(choices.map(\.rawValue))))
        }
    }

    @Test func catsNeedMilkAndFishToFinishFeeding() throws {
        let cat = try #require(animals().first { $0.id == "cat" })
        let choices = FeedingChoices.make(for: cat)
        #expect(choices.contains(.catFood))
        #expect(choices.contains(.fish))
        #expect(Food.catFood.title == "Bakje melk")

        var progress = FeedingProgress()
        let gaveMilk = progress.give(.catFood, to: cat)
        #expect(gaveMilk)
        #expect(!progress.isComplete(for: cat))
        #expect(progress.remaining(for: cat) == 1)
        let gaveFish = progress.give(.fish, to: cat)
        #expect(gaveFish)
        #expect(progress.isComplete(for: cat))
        #expect(progress.remaining(for: cat) == 0)
    }

    @Test func recordingsAreBundledDecodableAndNotSilent() throws {
        let references = try animals().map(\.sound) + ["bird"]
        #expect(references.count == 13)
        #expect(Set(references).count == references.count)
        for reference in references {
            let file = try AVAudioFile(forReading: resource(reference, extension: "wav"))
            #expect(file.length > 0)
            #expect(file.processingFormat.sampleRate == 44100)
            #expect(file.processingFormat.channelCount == 1)
            #expect(Double(file.length) / file.processingFormat.sampleRate <= 6)
            let buffer = try #require(AVAudioPCMBuffer(
                pcmFormat: file.processingFormat, frameCapacity: AVAudioFrameCount(file.length)
            ))
            try file.read(into: buffer)
            let samples = try #require(buffer.floatChannelData)[0]
            let peak = UnsafeBufferPointer(start: samples, count: Int(buffer.frameLength))
                .reduce(Float.zero) { max($0, abs($1)) }
            #expect(peak > 0.05, "Recording \(reference) must be audible")
            #expect(peak <= 0.51, "Recording \(reference) must not clip")
        }
    }

    @Test func tractorEffectsAreBundledAndAudible() throws {
        for name in ["tractor-engine", "tractor-horn"] {
            let file = try AVAudioFile(forReading: resource(name, extension: "wav"))
            #expect(file.length > 0)
            let buffer = try #require(AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: AVAudioFrameCount(file.length)))
            try file.read(into: buffer)
            let samples = try #require(buffer.floatChannelData)[0]
            let peak = UnsafeBufferPointer(start: samples, count: Int(buffer.frameLength)).reduce(Float.zero) { max($0, abs($1)) }
            #expect(peak > 0.1)
            #expect(peak < 1)
        }
    }

    @Test func suppliedTractorHornIsMonoWithQuietEdges() throws {
        let horn = try AVAudioFile(forReading: resource("tractor-horn", extension: "wav"))
        #expect(horn.processingFormat.sampleRate == 44100)
        #expect(horn.processingFormat.channelCount == 1)
        #expect(abs(Double(horn.length) / 44100 - 2.0604) < 0.01)
        let buffer = try #require(AVAudioPCMBuffer(pcmFormat: horn.processingFormat,
            frameCapacity: AVAudioFrameCount(horn.length)))
        try horn.read(into: buffer)
        let samples = try #require(buffer.floatChannelData)[0]
        #expect(samples[0] == 0)
        #expect(samples[Int(buffer.frameLength) - 1] == 0)
    }

    @Test func waterEffectsMatchTheirAnimations() throws {
        for (name, duration) in [("care-shower", 0.65), ("watering", 2.2), ("orchard-watering", 5.0)] {
            let file = try AVAudioFile(forReading: resource(name, extension: "wav"))
            #expect(file.processingFormat.sampleRate == 44100)
            #expect(file.processingFormat.channelCount == 1)
            #expect(abs(Double(file.length) / file.processingFormat.sampleRate - duration) < 0.01)
            let buffer = try #require(AVAudioPCMBuffer(pcmFormat: file.processingFormat,
                frameCapacity: AVAudioFrameCount(file.length)))
            try file.read(into: buffer)
            let samples = try #require(buffer.floatChannelData)
            #expect(samples[0][0] == 0)
            #expect(samples[0][Int(buffer.frameLength) - 1] == 0)
        }
    }

    @Test func gameplayEffectsAreBundledAudibleAndGentle() throws {
        for name in ["success", "error", "swipe", "hammer-tap", "fish-splash", "chick-peeps", "apple-pop", "fly-buzz", "growth", "munch", "care-sponge", "care-brush", "care-shower", "coop-ambience", "ambience", "barn-music", "farm-animals", "coop-animals", "stream-water", "rabbit-eat", "tractor-idle"] {
            let file = try AVAudioFile(forReading: resource(name, extension: "wav"))
            let buffer = try #require(AVAudioPCMBuffer(pcmFormat: file.processingFormat,
                frameCapacity: AVAudioFrameCount(file.length)))
            try file.read(into: buffer)
            let samples = try #require(buffer.floatChannelData)[0]
            let peak = UnsafeBufferPointer(start: samples, count: Int(buffer.frameLength))
                .reduce(Float.zero) { max($0, abs($1)) }
            #expect(peak > 0.05, "Effect \(name) must be audible")
            #expect(peak <= 0.51, "Effect \(name) must remain gentle")
        }
    }

    @Test func everyRecordingHasMatchingCC0Provenance() throws {
        struct Source: Decodable {
            let file: String
            let license: String
            let sourceURL: URL
            let sha256: String
        }
        let sources = try JSONDecoder().decode(
            [Source].self, from: Data(contentsOf: resource("audio-sources", extension: "json"))
        )
        let expected = Set(try animals().map { $0.sound + ".wav" } + ["bird.wav"])
        #expect(Set(sources.map(\.file)) == expected)
        #expect(sources.count == expected.count)
        for source in sources {
            #expect(source.license == "CC0 1.0")
            #expect(source.sourceURL.scheme == "https")
            #expect(["freesound.org", "bigsoundbank.com"].contains(source.sourceURL.host ?? ""))
            let name = (source.file as NSString).deletingPathExtension
            let data = try Data(contentsOf: resource(name, extension: "wav"))
            let digest = SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
            #expect(digest == source.sha256, "Recording and source manifest must match")
        }
    }
}
