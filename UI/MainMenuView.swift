import SwiftUI
import SpriteKit
import UIKit

struct MainMenuView: View {
    @Environment(\.scenePhase) private var phase
    @Environment(\.locale) private var locale
    @AppStorage(FarmLanguagePreference.storageKey) private var preference = FarmLanguagePreference.automatic
    private var language: FarmLanguage { preference.resolved(for: locale) }

    @State private var access = GameAccess()
    @State private var lockedGame = false
    @State private var playing = false
    @State private var parents = false
    @State private var cloudDrift = false
    @State private var hasGreeted = false
    var body: some View {
        ZStack {
            Color(red: 0.83, green: 0.94, blue: 0.91).ignoresSafeArea()
            if playing { GameContainerView(greetingAlreadyPlayed: hasGreeted, language: language, access: access) {
                lockedGame = true
            } } else {
                VStack(spacing: 18) {
                    HStack(spacing: 18) {
                        Image("FarmBird").resizable().scaledToFit()
                            .frame(width: 54, height: 54).accessibilityHidden(true)
                        Text("☁️")
                            .offset(x: cloudDrift ? 15 : -15, y: cloudDrift ? -2 : 2)
                            .animation(.easeInOut(duration: 8).repeatForever(autoreverses: true), value: cloudDrift)
                            .onAppear { cloudDrift = true }
                    }.font(.system(size: 44))
                    Text(language.text("Toms Kleine Boederij", "Toms Little Farm")).font(.system(size: 38, weight: .heavy, design: .rounded)).foregroundStyle(Color(red: 0.18, green: 0.36, blue: 0.26))
                    HStack(spacing: 8) {
                        AnimalIllustrationView(reference: "cow").frame(width: 125, height: 110)
                        AnimalIllustrationView(reference: "pig").frame(width: 115, height: 100)
                        AnimalIllustrationView(reference: "sheep").frame(width: 125, height: 110)
                    }
                    Button { playing = true } label: { Image(systemName: "play.fill").font(.system(size: 42)).frame(width: 130, height: 85) }
                        .buttonStyle(.borderedProminent).tint(.orange).accessibilityLabel(language.text("Spelen", "Play")).accessibilityIdentifier("play")
                }
            }
            if !playing { FarmSun().ignoresSafeArea() }
            VStack { HStack { Spacer(); Button { parents = true } label: { Image(systemName: "gearshape.fill").frame(width: 64, height: 64) }.accessibilityLabel(language.text("Voor ouders", "For parents")) }; Spacer() }
        }
        .onChange(of: language) { _, _ in AudioManager.shared.stopVoice() }
        .sheet(isPresented: $parents, onDismiss: { AudioManager.shared.configure() }) {
            ParentAreaView(preference: $preference, access: access)
        }
        .alert(language.text("Dit spel is vergrendeld", "This game is locked"), isPresented: $lockedGame) {
            Button(language.text("Voor ouders", "For parents")) { parents = true }
            Button(language.text("Terug", "Back"), role: .cancel) {}
        } message: {
            Text(language.text("Je kunt altijd appels vangen. Vraag een ouder om hulp bij de andere spellen.",
                               "You can always catch apples. Ask a parent for help with the other games."))
        }
        .task { await access.observeTransactions() }
        .task(id: phase) {
            if phase == .active { await access.refresh() }
        }
            .task(id: playing || parents || phase != .active) {
                guard !playing, !parents, phase == .active else { return }
                do {
                    try await Task.sleep(for: .seconds(hasGreeted ? GreetingSchedule.repeatInterval : GreetingSchedule.openingDelay))
                    while !Task.isCancelled {
                        hasGreeted = true
                        AudioManager.shared.play([.voice(.greeting)])
                        try await Task.sleep(for: .seconds(GreetingSchedule.repeatInterval))
                    }
                } catch { /* Leaving the menu cancels its greeting timer. */ }
            }
    }
}
struct AnimatedSunView: View {
    @State private var scene: SKScene = {
        let scene = SKScene(size: CGSize(width: 128, height: 128))
        scene.backgroundColor = .clear
        scene.scaleMode = .aspectFit
        let sun = GardenArtwork.sun()
        sun.position = CGPoint(x: 64, y: 64)
        scene.addChild(sun)
        return scene
    }()
    var body: some View {
        SpriteView(scene: scene, options: [.allowsTransparency])
            .clipShape(Circle())
            .allowsHitTesting(false).accessibilityHidden(true)
    }
}
struct GameContainerView: View {
    let greetingAlreadyPlayed: Bool
    let language: FarmLanguage
    let access: GameAccess
    let onLockedGame: () -> Void
    @Environment(\.scenePhase) private var phase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var scene = FarmWorldScene(size: CGSize(width: 1024, height: 640))
    @State private var backdrop: Backdrop = .map
    private var onMainMap: Bool { backdrop == .map }
    @State private var showingEast = false
    @State private var game: EastGame?
    @State private var viewportWidth: CGFloat = 0
    @State private var mapPage: CGFloat = 0
    @State private var settling = false
    @State private var hasEnteredWestMap = false
    @State private var lastMapDrag: ContinuousClock.Instant?
    @GestureState private var mapDragging = false

    var body: some View {
        GeometryReader { geometry in
            pages(in: geometry.size)
        }
        .ignoresSafeArea()
    }

    private func pages(in viewport: CGSize) -> some View {
        ZStack {
            if onMainMap {
                FarmMapBoard { board, _, format in
                    Image(format.scenery(named: "FarmMapPanorama"))
                        .resizable()
                        .scaledToFill()
                        .frame(width: board.width * 2, height: board.height)
                        .position(x: board.width - mapPage * viewport.width, y: board.height / 2)
                }
                .background(FarmColors.sky)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
            ZStack {
                SpriteView(scene: scene, options: [.ignoresSiblingOrder, .allowsTransparency])
                    .frame(width: viewport.width, height: viewport.height)
                    .accessibilityIdentifier("farmWorld")
                if onMainMap {
                    FarmMapBoard { board, unit, format in
                        let sx = board.width / 1024
                        let sy = board.height / 640
                        FarmMapFarmerWave(board: board, format: format)
                        ForEach(FarmMapLandmark.western) { landmark in
                            let game = Activity(rawValue: landmark.id) ?? .feed
                            FarmMapMarker(title: landmark.title(in: language),
                                          size: CGSize(width: landmark.rect.width * sx, height: landmark.rect.height * sy),
                                          unit: unit, isLocked: !access.allows(.western(game)))
                                .position(x: landmark.rect.midX * sx, y: landmark.rect.midY * sy)
                                .allowsHitTesting(false)
                                .accessibilityHidden(true)
                        }
                        ForEach(["sheep", "pig"], id: \.self) { sound in
                            let isPig = sound == "pig"
                            let x: CGFloat = switch format {
                            case .wide: isPig ? 594 : 307
                            case .tablet: isPig ? 617 : 276
                            case .original: isPig ? 617 : 248
                            }
                            Button {
                                if acceptsMapTap { AudioManager.shared.playEffect(sound) }
                            } label: {
                                Rectangle().fill(.clear).frame(width: 95 * sx, height: 103 * sy)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(language == .spanish ? (isPig ? "Cerdo" : "Cordero") : ((language == .english) ? (isPig ? "Pig" : "Lamb") : (isPig ? "Varken" : "Lammetje")))
                            .accessibilityIdentifier("farmAnimal-\(sound)")
                            .position(x: x * sx, y: 557 * sy)
                        }
                        Button {
                            if acceptsMapTap {
                                AudioManager.shared.play([.voice(.greeting)])
                            }
                        } label: {
                            Rectangle().fill(.clear).frame(width: 105 * sx, height: 130 * sy)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(language == .spanish ? "Granjero" : ((language == .english) ? "Farmer" : "Boer"))
                        .accessibilityIdentifier("farmFarmer")
                        .position(x: board.width * (format == .original ? 0.38 : 0.40), y: board.height * 0.81)
                        FarmArrow(east: true, english: (language == .english), action: tapMapArrow)
                            .position(x: board.width * 935 / 1024, y: board.height * 552 / 640)
                    }
                }
            }
            .frame(width: viewport.width, height: viewport.height)
            .clipped()
            .offset(x: mapOffset(east: false))
            .allowsHitTesting(!showingEast && !settling)
            .accessibilityElement(children: .contain)
            .accessibilityHidden(showingEast || settling)
            if onMainMap, game == nil {
                EastMapView(language: language,
                            isLocked: { !access.allows(.eastern($0)) }, back: tapMapArrow,
                            open: {
                                guard acceptsMapTap, canOpen(.eastern($0)) else { return }
                                game = $0
                            })
                    .frame(width: viewport.width, height: viewport.height)
                    .background(Color.clear.contentShape(Rectangle()))
                    .clipped()
                    .offset(x: mapOffset(east: true))
                    .allowsHitTesting(showingEast && !settling)
                    .accessibilityElement(children: .contain)
                    .accessibilityHidden(!showingEast || settling)
            }
            if onMainMap, game == nil {
                FarmMapBirdView(offset: mapOffset(east: false), east: showingEast, paused: phase != .active || reduceMotion)
            }
            if let game {
                EastGameView(game: game, language: language) { self.game = nil }
            }
            if backdrop.showsSun { FarmSun() }
        }
        .frame(width: viewport.width, height: viewport.height)
        .clipped()
        .contentShape(Rectangle())
        .onChange(of: viewport, initial: true) { _, size in
            viewportWidth = size.width
            scene.setMapViewport(size)
        }
        .simultaneousGesture(DragGesture(minimumDistance: 16, coordinateSpace: .global)
            .updating($mapDragging) { _, dragging, _ in dragging = true }
            .onChanged {
                lastMapDrag = .now
                updateMapDrag($0.translation, false)
            }
            .onEnded {
                lastMapDrag = .now
                updateMapDrag($0.translation, true)
            },
            including: onMainMap && game == nil ? .all : .none)
        .task(id: canGreet) {
            guard canGreet else { return }
            let delay = hasEnteredWestMap || greetingAlreadyPlayed
                ? GreetingSchedule.repeatInterval : GreetingSchedule.openingDelay
            hasEnteredWestMap = true
            do {
                try await Task.sleep(for: .seconds(delay))
                while !Task.isCancelled {
                    AudioManager.shared.play([.voice(.greeting)])
                    try await Task.sleep(for: .seconds(GreetingSchedule.repeatInterval))
                }
            } catch { return }
        }
        .task(id: mapDragging) {
            guard !mapDragging else { return }
            await Task.yield()
            guard !Task.isCancelled, !settling else { return }
            updateMapDrag(.zero, true)
        }
        .onAppear {
            scene.setLanguage(language)
            scene.onBackdropChanged = { backdrop = $0 }
            scene.canStartActivity = { canOpen(.western($0)) }
            AudioManager.shared.configure()
        }
        .onChange(of: language) { _, value in scene.setLanguage(value) }
        .onChange(of: access.hasFullAccess, initial: true) { _, _ in
            scene.barnGamesLocked = !access.allows(.western(.feed))
        }
        .onChange(of: phase) { _, value in
            scene.isPaused = value != .active || showingEast
            if value != .active {
                scene.cancelInput()
                updateMapDrag(.zero, true)
            }
        }
        .onDisappear {
            scene.cancelInput()
            scene.isPaused = true
            scene.setLanguage(language)
            scene.onBackdropChanged = nil
            scene.canStartActivity = nil
            AudioManager.shared.stopVoice()
        }
    }

    private func canOpen(_ game: GameAccess.Game) -> Bool {
        guard access.allows(game) else {
            onLockedGame()
            return false
        }
        return true
    }

    private var acceptsMapTap: Bool {
        // SwiftUI can deliver a button tap after the gesture state has already reset.
        !mapDragging && !settling
            && (lastMapDrag.map { $0.duration(to: .now) >= .milliseconds(180) } ?? true)
    }

    private func tapMapArrow() {
        if acceptsMapTap { switchMap() }
    }

    private var canGreet: Bool { phase == .active && onMainMap && !showingEast && !settling }
    private var swipeDirection: CGFloat { showingEast ? 1 : -1 }

    private func mapOffset(east: Bool) -> CGFloat {
        guard onMainMap else { return 0 }
        return ((east ? 1 : 0) - mapPage) * viewportWidth
    }

    private func updateMapDrag(_ translation: CGSize, _ finished: Bool) {
        guard onMainMap, game == nil, !settling, viewportWidth > 0 else { return }
        let dx = translation.width, dy = translation.height
        if finished {
            if FarmMapGesture.isSwipe(horizontal: dx, vertical: dy, direction: swipeDirection) {
                switchMap()
            } else {
                withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { mapPage = showingEast ? 1 : 0 }
            }
        } else if (mapPage != (showingEast ? 1 : 0) || (abs(dx) > 10 && abs(dx) > abs(dy) * 1.2)) {
            mapPage = min(1, max(0, (showingEast ? 1 : 0) - dx / viewportWidth))
        }
    }

    private func switchMap() {
        guard onMainMap, !settling, game == nil else { return }
        settling = true
        AudioManager.shared.stopVoice()
        AudioManager.shared.playEffect("swipe")
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.28)) {
            mapPage = showingEast ? 0 : 1
        } completion: {
            var transaction = Transaction(animation: nil)
            transaction.disablesAnimations = true
            withTransaction(transaction) {
                showingEast.toggle()
                scene.isPaused = phase != .active || showingEast
                settling = false
            }
        }
    }
}
struct ParentAreaView: View {
    @Environment(\.locale) private var locale
    @Binding var preference: FarmLanguagePreference
    let access: GameAccess
    private var language: FarmLanguage { preference.resolved(for: locale) }
    @Environment(\.dismiss) private var dismiss
    @State private var unlocked = false
    @State private var answer = ""
    @State private var incorrectAnswer = false
    @State private var sound = Preferences().sound
    @State private var music = Preferences().music
    @State private var animalAmbience = Preferences().animalAmbience
    @State private var spokenInstructions = Preferences().spokenInstructions
    @State private var latestRelease: AppStoreRelease?
    @State private var updateMessage: (dutch: String, english: String)?
    @State private var checkingForUpdate = false
    @State private var purchasing = false
    @State private var purchaseOrientationFailed = false
    private let installedVersion = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0"
    private let buildNumber = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "0"

    var body: some View {
        NavigationStack {
            Form {
                if !unlocked {
                    parentGate
                } else {
                    purchaseSection
                    Section {
                        Picker(language.text("Taal", "Language"), selection: $preference) {
                            Text(language.text("Automatisch (regio)", "Automatic (region)"))
                                .tag(FarmLanguagePreference.automatic)
                            Text("Nederlands").tag(FarmLanguagePreference.dutch)
                            Text("English").tag(FarmLanguagePreference.english)
                            Text("Español").tag(FarmLanguagePreference.spanish)
                        }
                        .pickerStyle(.menu)
                        .accessibilityIdentifier("farmLanguagePicker")
                    }
                    Section(language.text("Appversie", "App version")) {
                        Text(language.text("Versie \(installedVersion) (\(buildNumber))", "Version \(installedVersion) (\(buildNumber))"))
                        if let release = latestRelease, let url = release.storeURL {
                            Link(language.text("Open versie \(release.version) in de App Store", "Open version \(release.version) in the App Store"), destination: url)
                        }
                        if let updateMessage { Text(language.text(updateMessage.dutch, updateMessage.english)) }
                        Button(language.text("Controleer op updates", "Check for updates")) { Task { await checkForUpdate() } }
                            .disabled(checkingForUpdate)
                    }
                    Section(language.text("Geluid", "Sound")) {
                        Toggle(language.text("Muziek", "Music"), isOn: $music).onChange(of: music) { _, value in
                            Preferences().music = value
                            AudioManager.shared.refreshAudioPreferences()
                        }
                        Toggle(language.text("Dieren op de achtergrond", "Animal ambience"), isOn: $animalAmbience).onChange(of: animalAmbience) { _, value in
                            Preferences().animalAmbience = value
                            AudioManager.shared.refreshAudioPreferences()
                        }
                        Toggle(language.text("Gesproken instructies", "Spoken instructions"), isOn: $spokenInstructions).onChange(of: spokenInstructions) { _, value in
                            Preferences().spokenInstructions = value
                            AudioManager.shared.refreshAudioPreferences()
                        }
                        Toggle(language.text("Spelgeluiden", "Game sounds"), isOn: $sound).onChange(of: sound) { _, value in
                            Preferences().sound = value
                            AudioManager.shared.refreshAudioPreferences()
                        }
                    }
                    Section(language.text("Over de app", "About the app")) { Text(language.text("Vrij ontdekken voor kinderen van 3–5 jaar. Zonder tijdsdruk of ranglijsten.", "Free play for children ages 3–5. There are no timers or leaderboards.")) }
                    Section(language.text("Diergeluiden", "Animal sounds")) {
                        Text(language.text("Echte opnamen van koe, varken, schaap, kip, paard, konijn, geit, eend, gans, ezel, hond, kat en vogel. Het konijn hoor je knabbelen. Alle opnamen zijn lokaal opgeslagen onder CC0 1.0.", "Real recordings of a cow, pig, sheep, chicken, horse, rabbit, goat, duck, goose, donkey, dog, cat and bird. You can hear the rabbit nibble. All recordings are stored on this device under CC0 1.0."))
                        Text(language.text("Opnamen: calebmills99, JarredGibb, michaelperfect, D4XX, Salsero_classic, BeeProductive, TheKingOfGeeks360, gibarroule, swiftoid en jahjahjahjah (Freesound); Joseph SARDIN (BigSoundBank).", "Recordings: calebmills99, JarredGibb, michaelperfect, D4XX, Salsero_classic, BeeProductive, TheKingOfGeeks360, gibarroule, swiftoid and jahjahjahjah (Freesound); Joseph SARDIN (BigSoundBank)."))
                            .font(.footnote)
                    }
                    Section("Privacy") { Text(language.text("Deze app bewaart de taal- en geluidsvoorkeuren, de laatst gekozen activiteit en de voortgang van het tractorspel en de totaalscores van Eieren zoeken en Appels vangen op dit apparaat. Geen accounts, advertenties of tracking. De versiecontrole in het oudergedeelte vraagt alleen openbare appgegevens bij Apple op. Spraak en geluid worden lokaal afgespeeld.", "This app saves your language and sound settings, the last activity you chose, your tractor game progress and your egg and apple totals on this device. There are no accounts, ads or tracking. The update check in parent settings only requests public app information from Apple. Speech and sounds play on this device.")) }

                }
            }
                .navigationTitle(language.text("Voor ouders", "For parents"))
                .toolbar {
                    Button(language.text("Sluiten", "Close")) { dismiss() }
                        .disabled(purchasing)
                }
                .alert(language.text("Kan het aankoopscherm niet openen", "Could not open the purchase screen"),
                       isPresented: $purchaseOrientationFailed) {
                    Button("OK", role: .cancel) {}
                } message: {
                    Text(language.text("Houd de iPhone rechtop en probeer het opnieuw.", "Hold your iPhone upright and try again."))
                }
                .task(id: unlocked) {
                    if unlocked { await checkForUpdate() }
                }
        }
        .interactiveDismissDisabled(purchasing)
    }

    private var parentGate: some View {
        Section {
            Text(language.text("Voor ouders: hoeveel is zeven maal acht?", "For parents: what is seven times eight?"))
            HStack {
                Text(answer.isEmpty ? language.text("Antwoord", "Answer") : answer)
                    .monospacedDigit()
                    .accessibilityIdentifier("parentGateAnswer")
                Spacer()
                Button {
                    guard !answer.isEmpty else { return }
                    answer.removeLast()
                } label: {
                    Image(systemName: "delete.left")
                        .frame(minWidth: 44, minHeight: 44)
                }
                .buttonStyle(.borderless)
                .accessibilityLabel(language.text("Wis laatste cijfer", "Delete last digit"))
                .disabled(answer.isEmpty)
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5)) {
                ForEach([1, 2, 3, 4, 5, 6, 7, 8, 9, 0], id: \.self) { digit in
                    Button {
                        guard answer.count < 2 else { return }
                        incorrectAnswer = false
                        answer += String(digit)
                    } label: {
                        Text(String(digit))
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.bordered)
                    .accessibilityIdentifier("parentGateDigit-\(digit)")
                }
            }
            if incorrectAnswer {
                Text(language.text("Probeer het opnieuw.", "Try again."))
            }
            Button(language.text("Open oudergedeelte", "Open parent settings"), action: unlock)
                .accessibilityIdentifier("parentGateOpen")
                .disabled(answer.count != 2)
        }
    }

    private var purchaseSection: some View {
        Section(language.text("Spellen", "Games")) {
            if access.hasFullAccess {
                Text(language.text("Alle elf spellen zijn ontgrendeld.", "All eleven games are unlocked."))
            } else {
                Text(language.text("Appels vangen is gratis. Ontgrendel de andere tien spellen met één aankoop.",
                                   "Catch apples for free. Unlock the other ten games with a single purchase."))
                if let product = access.product {
                    Button(language.text("Ontgrendel alle spellen (\(product.displayPrice))",
                                         "Unlock all games (\(product.displayPrice))")) {
                        Task { await purchaseAllGames() }
                    }
                    .disabled(access.busy || purchasing)
                } else if !access.busy {
                    Button(language.text("Laad de prijs", "Load price")) { Task { await access.loadProduct() } }
                }
                Button(language.text("Herstel aankopen", "Restore purchases")) { Task { await access.restore() } }
                    .disabled(access.busy || purchasing)
            }
            if access.busy || purchasing { ProgressView() }
            switch access.status {
            case .pending:
                Text(language.text("De aankoop wacht op goedkeuring.", "The purchase is awaiting approval."))
            case .noPurchase:
                Text(language.text("Geen aankoop gevonden.", "No purchase found."))
            case .unavailable:
                Text(language.text("De prijs kon niet worden geladen.", "The price could not be loaded."))
            case .failed:
                Text(language.text("De actie is mislukt. Probeer het opnieuw.", "Something went wrong. Try again."))
            case nil:
                EmptyView()
            }
        }
        .task { await access.loadProduct() }
    }

    private func unlock() {
        guard answer == "56" else {
            answer = ""
            incorrectAnswer = true
            return
        }
        unlocked = true
    }

    private func purchaseAllGames() async {
        guard !purchasing else { return }
        purchasing = true
        defer { purchasing = false }

        guard UIDevice.current.userInterfaceIdiom == .phone else {
            await access.purchase()
            return
        }
        guard let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive && $0.windows.contains(where: \.isKeyWindow) }) else {
            purchaseOrientationFailed = true
            return
        }

        FarmAppDelegate.setPurchaseOrientation(true, in: scene)
        defer { FarmAppDelegate.setPurchaseOrientation(false, in: scene) }
        let deadline = ContinuousClock.now + .seconds(2)
        while scene.coordinateSpace.bounds.width >= scene.coordinateSpace.bounds.height {
            guard ContinuousClock.now < deadline else {
                purchaseOrientationFailed = true
                return
            }
            do { try await Task.sleep(for: .milliseconds(50)) } catch { return }
        }
        await access.purchase(in: scene)
    }

    private func checkForUpdate() async {
        guard !checkingForUpdate, let bundleID = Bundle.main.bundleIdentifier else { return }
        checkingForUpdate = true
        defer { checkingForUpdate = false }
        updateMessage = ("Zoeken naar updates…", "Checking for updates…")
        var endpoint = URLComponents()
        endpoint.scheme = "https"
        endpoint.host = "itunes.apple.com"
        endpoint.path = "/lookup"
        let country = Locale.current.region?.identifier.lowercased() ?? (language == .dutch ? "nl" : (language == .spanish ? "es" : "us"))
        endpoint.queryItems = [URLQueryItem(name: "bundleId", value: bundleID),
                               URLQueryItem(name: "country", value: country)]
        guard let url = endpoint.url else { return }

        do {
            let request = URLRequest(url: url, timeoutInterval: 8)
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
                throw URLError(.badServerResponse)
            }
            guard let release = try AppStoreRelease.lookup(in: data, bundleID: bundleID) else {
                latestRelease = nil
                updateMessage = ("Deze app is nog niet gevonden in de App Store.", "The app could not be found in the App Store yet.")
                return
            }
            let available = AppStoreRelease.isNewer(release.version, than: installedVersion)
            latestRelease = available ? release : nil
            updateMessage = available ? ("Er is een update beschikbaar.", "An update is available.") : ("Deze versie is actueel.", "This version is up to date.")
        } catch {
            if !Task.isCancelled { updateMessage = ("De App Store is nu niet bereikbaar.", "The App Store is currently unavailable.") }
        }
    }
}
