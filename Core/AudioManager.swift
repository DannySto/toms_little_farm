import AVFoundation
import OSLog

@MainActor final class AudioManager: NSObject {
    static let shared = AudioManager()
    private var player: BackgroundAudioPlayer?
    private var effect: BackgroundAudioPlayer?
    private var music: BackgroundAudioPlayer?
    private var animalBed: BackgroundAudioPlayer?
    private var ambientEffect: BackgroundAudioPlayer?
    private var tractorEngine: BackgroundAudioPlayer?
    private var tractorIdle: BackgroundAudioPlayer?
    private lazy var speech: AVSpeechSynthesizer = {
        let synthesizer = AVSpeechSynthesizer()
        synthesizer.delegate = self
        return synthesizer
    }()
    private var utterance: AVSpeechUtterance?
    private var pauseTask: Task<Void, Never>?
    private var pending: [AudioCue] = []
    private var activeCue: AudioCue?
    private var cueCompletion: (() -> Void)?
    private var activationTask: Task<Bool, Never>?
    private var configurationTask: Task<Void, Never>?
    private var sessionIsActive = false
    private var tractorRequested: TractorSound?
    private var coopAmbience = false
    private var indoorAmbience = false
    private var streamAmbience = false
    private var rabbitEating = false
    private var showerLoop: BackgroundAudioPlayer?
    private var showerRequested = false
    private let preferences = Preferences()
    private let logger = Logger(subsystem: "nl.mijnkleineboerderij.app", category: "Audio")

    /// Starting a new prompt cancels both the current sound and any queued instruction.
    func play(_ cues: [AudioCue], onFinish: (() -> Void)? = nil) {
        stopVoice()
        guard !rabbitEating else { onFinish?(); return }
        let audible = cues.filter(isEnabled)
        guard audible.contains(where: { if case .pause = $0 { return false }; return true }) else {
            onFinish?()
            return
        }
        cueCompletion = onFinish
        pending = audible
        music?.setVolume(0.04, fadeDuration: 0.12)
        playNextCue()
    }

    /// Queue feedback and animal calls in order without cutting off the current cue.
    func enqueue(_ cues: [AudioCue]) {
        guard !rabbitEating else { return }
        let audible = cues.filter(isEnabled)
        guard !audible.isEmpty else { return }
        pending.append(contentsOf: audible)
        if pauseTask == nil && player == nil && utterance == nil {
            music?.setVolume(0.04, fadeDuration: 0.12)
            playNextCue()
        }
    }

    private func isEnabled(_ cue: AudioCue) -> Bool {
        switch cue {
        case .voice, .optionalVoice, .narration: preferences.spokenInstructions
        case .recording: preferences.sound
        case .pause: true
        }
    }

    func playAmbientEffect(_ reference: String, volume: Float = 1) {
        guard !rabbitEating, preferences.animalAmbience, sessionIsActive,
              let url = Bundle.main.url(forResource: reference, withExtension: "wav"),
              let next = try? BackgroundAudioPlayer(contentsOf: url, delegate: self) else { return }
        ambientEffect?.stop(fadeDuration: 0.025)
        ambientEffect = next
        next.volume = volume
        next.play()
    }

    func refreshAudioPreferences() {
        pending.removeAll { !isEnabled($0) }
        if let activeCue, !isEnabled(activeCue) { stopCurrentCue() }
        if !preferences.sound { stopEffect() }
        if !preferences.animalAmbience {
            ambientEffect?.stop(fadeDuration: 0.02)
            ambientEffect = nil
        }
        configure()
    }

    /// Play a short touch effect without interrupting the current prompt or water sound.
    func playEffect(_ reference: String) {
        guard !rabbitEating else { return }
        startEffect(reference)
    }

    private func startEffect(_ reference: String) {
        guard preferences.sound, sessionIsActive,
              let url = Bundle.main.url(forResource: reference, withExtension: "wav"),
              let next = try? BackgroundAudioPlayer(contentsOf: url, delegate: self) else { return }
        effect?.stop(fadeDuration: 0.025)
        effect = next
        next.play()
    }

    func stopEffect() {
        effect?.stop(fadeDuration: 0.025)
        effect = nil
    }

    private func playNextCue() {
        guard sessionIsActive else {
            configure()
            return
        }
        while !pending.isEmpty {
            let cue = pending.removeFirst()
            guard isEnabled(cue) else { continue }
            let url: URL?
            switch cue {
            case .voice(let line):
                let recording = line.recording(in: preferences.language)
                url = Bundle.main.url(forResource: recording.name, withExtension: "mp3",
                                      subdirectory: recording.directory)
                if url == nil { continue }
            case .optionalVoice(let name):
                url = voiceURL(name)
                if url == nil { continue }
            case .narration(let file, let text, let language):
                if let recording = voiceURL(file) {
                    url = recording
                } else {
                    let prompt = AVSpeechUtterance(string: text)
                    prompt.voice = AVSpeechSynthesisVoice(language: language)
                    prompt.rate = AVSpeechUtteranceDefaultSpeechRate * 0.91
                    activeCue = cue
                    utterance = prompt
                    speech.speak(prompt)
                    return
                }
            case .recording(let reference):
                url = Bundle.main.url(forResource: reference, withExtension: "wav")
            case .pause(let duration):
                pauseTask = Task { [weak self] in
                    do { try await Task.sleep(for: .seconds(duration)) }
                    catch { return }
                    guard let self, !Task.isCancelled else { return }
                    self.pauseTask = nil
                    self.playNextCue()
                }
                return
            }
            guard let url else {
                logger.error("Missing audio resource for playback cue")
                continue
            }
            do {
                let next = try BackgroundAudioPlayer(contentsOf: url, delegate: self)
                activeCue = cue
                player = next
                next.play()
                return
            } catch {
                logger.error("Invalid recording \(url.lastPathComponent, privacy: .public): \(error.localizedDescription, privacy: .public)")
            }
        }
        music?.setVolume(0.13, fadeDuration: 0.2)
        completeCueQueue()
    }

    private func completeCueQueue() {
        let completed = cueCompletion
        cueCompletion = nil
        completed?()
    }

    private func voiceURL(_ name: String) -> URL? {
        return Bundle.main.url(forResource: name, withExtension: "mp3",
                               subdirectory: preferences.language == .english ? "voices/en" : "voices")
    }

    func configure() {
        configurationTask?.cancel()
        configurationTask = Task { [weak self] in
            guard let self else { return }
            if !sessionIsActive {
                if activationTask == nil {
                    activationTask = Task {
                        do {
                            // Older systems expose only blocking activation; keep it off the UI thread.
                            return try await Task.detached {
                                let session = AVAudioSession.sharedInstance()
                                // Instructions and animal sounds must remain audible in Silent Mode.
                                try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
                                if #available(iOS 27.0, *) {
                                    return try await session.activate()
                                }
                                try session.setActive(true)
                                return true
                            }.value
                        } catch {
                            self.logger.error("Audio activation failed: \(error.localizedDescription, privacy: .public)")
                            return false
                        }
                    }
                }
                sessionIsActive = await activationTask?.value ?? false
                activationTask = nil
            }
            guard !Task.isCancelled else { return }
            guard sessionIsActive else {
                pending.removeAll()
                completeCueQueue()
                return
            }
            updateMusic()
            if pauseTask == nil && player == nil && utterance == nil { playNextCue() }
            setTractorSound(tractorRequested)
            setShowerRunning(showerRequested)
        }
    }

    func setAmbience(indoors: Bool, coop: Bool) {
        guard coopAmbience != coop || indoorAmbience != indoors else { return }
        coopAmbience = coop
        indoorAmbience = indoors
        animalBed?.stop()
        animalBed = nil
        ambientEffect?.stop()
        ambientEffect = nil
        if sessionIsActive { updateMusic() }
    }

    func setStreamAmbience(_ enabled: Bool) {
        guard streamAmbience != enabled else { return }
        streamAmbience = enabled
        animalBed?.stop()
        animalBed = nil
        if sessionIsActive { updateMusic() }
    }

    func setRabbitEating(_ eating: Bool) {
        guard rabbitEating != eating else { return }
        rabbitEating = eating
        stopEffect()
        if eating {
            stopVoice()
            ambientEffect?.stop()
            ambientEffect = nil
        }
        if sessionIsActive { updateMusic() }
        if eating { startEffect("rabbit-eat") }
    }

    private func updateMusic() {
        let busy = pauseTask != nil || player != nil || utterance != nil
        updateLoop(&music, name: "barn-music", enabled: preferences.music && !rabbitEating, volume: busy ? 0.04 : 0.13)
        let ambience = streamAmbience ? "stream-water" : (coopAmbience ? "coop-animals" : "farm-animals")
        updateLoop(&animalBed, name: ambience,
                   enabled: preferences.animalAmbience && !rabbitEating && (streamAmbience || !indoorAmbience || coopAmbience),
                   volume: streamAmbience ? 0.17 : 0.13)
    }

    private func updateLoop(_ loop: inout BackgroundAudioPlayer?, name: String, enabled: Bool, volume: Float) {
        guard enabled else { loop?.stop(); return }
        if loop == nil, let url = Bundle.main.url(forResource: name, withExtension: "wav") {
            loop = try? BackgroundAudioPlayer(contentsOf: url, delegate: self)
            loop?.numberOfLoops = -1
        }
        loop?.volume = volume
        if loop?.isPlaying != true { loop?.play() }
    }

    func setShowerRunning(_ running: Bool) {
        showerRequested = running
        let shouldPlay = running && preferences.sound && sessionIsActive
        guard shouldPlay != (showerLoop?.isPlaying == true) else { return }
        updateLoop(&showerLoop, name: "care-shower-loop", enabled: shouldPlay, volume: 0.60)
    }

    enum TractorSound { case idle, driving }

    func setTractorSound(_ requested: TractorSound?) {
        tractorRequested = requested
        let audible = preferences.sound && sessionIsActive ? requested : nil
        let driving = audible == .driving
        let idling = audible == .idle
        if (tractorEngine?.isPlaying == true) != driving {
            updateLoop(&tractorEngine, name: "tractor-engine", enabled: driving, volume: 0.28)
        }
        if (tractorIdle?.isPlaying == true) != idling {
            updateLoop(&tractorIdle, name: "tractor-idle", enabled: idling, volume: 0.14)
        }
    }

    func stopVoice() {
        // Clear identity first: late delegate callbacks must not resume an old queue.
        pending.removeAll()
        pauseTask?.cancel()
        pauseTask = nil
        stopCurrentCue()
        music?.setVolume(0.13, fadeDuration: 0.15)
        completeCueQueue()
    }

    private func stopCurrentCue() {
        activeCue = nil
        player?.stop(fadeDuration: 0.025)
        player = nil
        if utterance != nil {
            utterance = nil
            speech.stopSpeaking(at: .immediate)
        }
    }

    func stop() {
        configurationTask?.cancel()
        setTractorSound(nil)
        setShowerRunning(false)
        stopVoice()
        stopEffect()
        music?.stop()
        animalBed?.stop()
        ambientEffect?.stop()
        ambientEffect = nil
    }
}

extension AudioManager: AVSpeechSynthesizerDelegate {
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        finishSpeech(utterance)
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        finishSpeech(utterance)
    }

    nonisolated private func finishSpeech(_ utterance: AVSpeechUtterance) {
        let finished = ObjectIdentifier(utterance)
        Task { @MainActor [weak self] in
            guard let self, let utterance = self.utterance, ObjectIdentifier(utterance) == finished else { return }
            self.utterance = nil
            self.activeCue = nil
            self.playNextCue()
        }
    }
}

extension AudioManager: AVAudioPlayerDelegate {
    nonisolated func audioPlayerDidFinishPlaying(_ finished: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor [weak self] in
            guard let self else { return }
            if self.effect?.underlyingPlayer === finished {
                self.effect = nil
                return
            }
            if self.ambientEffect?.underlyingPlayer === finished {
                self.ambientEffect = nil
                return
            }
            guard self.player?.underlyingPlayer === finished else { return }
            self.player = nil
            self.activeCue = nil
            self.playNextCue()
        }
    }
}

// AVAudioPlayer implicitly activates the session during preparation/playback.
// Serialize every player operation off the main thread, including stop, so a
// delayed start cannot overtake a later stop request.
@MainActor private final class BackgroundAudioPlayer {
    let underlyingPlayer: AVAudioPlayer
    private let queue = DispatchQueue(label: "nl.mijnkleineboerderij.player")
    private(set) var isPlaying = false

    var numberOfLoops = 0 {
        didSet {
            let value = numberOfLoops
            queue.async { [underlyingPlayer] in underlyingPlayer.numberOfLoops = value }
        }
    }

    var volume: Float = 1 {
        didSet { setVolume(volume, fadeDuration: 0) }
    }

    init(contentsOf url: URL, delegate: AVAudioPlayerDelegate) throws {
        underlyingPlayer = try AVAudioPlayer(contentsOf: url)
        underlyingPlayer.delegate = delegate
    }

    func play() {
        guard !isPlaying else { return }
        isPlaying = true
        queue.async { [underlyingPlayer] in
            if !underlyingPlayer.play() {
                underlyingPlayer.delegate?.audioPlayerDidFinishPlaying?(underlyingPlayer, successfully: false)
            }
        }
    }

    func stop(fadeDuration: TimeInterval = 0) {
        isPlaying = false
        queue.async { [underlyingPlayer, queue] in
            if fadeDuration > 0 {
                underlyingPlayer.setVolume(0, fadeDuration: fadeDuration)
                queue.asyncAfter(deadline: .now() + fadeDuration) { underlyingPlayer.stop() }
            } else {
                underlyingPlayer.stop()
            }
        }
    }

    func setVolume(_ volume: Float, fadeDuration: TimeInterval) {
        queue.async { [underlyingPlayer] in
            underlyingPlayer.setVolume(volume, fadeDuration: fadeDuration)
        }
    }
}
