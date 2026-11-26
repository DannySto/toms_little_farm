import SpriteKit

@MainActor final class FarmWorldScene: SKScene {
    var canStartActivity: ((Activity) -> Bool)?
    var onBackdropChanged: ((Backdrop) -> Void)?
    var barnGamesLocked = true {
        didSet {
            for item in barnGames {
                childNode(withName: "\(item.rawValue)/barnGameLock")?.isHidden = !barnGamesLocked
            }
        }
    }
    private let barnGames: [Activity] = [.feed, .care, .sounds]
    private var mapFingerOrigin: CGPoint?
    private var mapFingerMoved = false
    private var mapViewport = CGSize.zero
    private let gameplayCamera = SKCameraNode()
    private var mapTouchOrigin: CGPoint?
    private var language = Preferences().language
    private var currentBackdrop: Backdrop = .map
    private var mouseWalk: MouseWalk?
    private var mouseWait = Double.random(in: 3...6)
    private var gardenPlots: [CGPoint] {
        if FarmMapFormat(viewport: mapViewport) == .wide {
            let points = [0.233, 0.415, 0.594, 0.775].compactMap { artworkPoint(x: $0, y: 0.45) }
            if points.count == 4 { return points }
        }
        return [184, 403, 622, 840].map { CGPoint(x: $0, y: 300) }
    }
    private let barnAnimalPoint = CGPoint(x: 512, y: 298)
    private let gardenTrayOffset: CGFloat = -32
    private var animals: [Animal] = []
    private var activity: Activity?
    private var phase: Phase = .exploring
    private var lastBirdCall = -Double.infinity
    private var animalIndex = 0
    private var careSoundRemaining: TimeInterval = 0
    private var feedingIdleRemaining = Double.random(in: 10...18)
    private var quiz = Quiz()
    private var choices: [Animal] = []
    private var garden = Garden()
    private enum GardenRabbitPhase { case arriving, waiting, eating, leaving }
    private var rabbitPhase: GardenRabbitPhase?
    private var basketCarrots = 0
    private let rabbitPlace = CGPoint(x: 895, y: 135)
    private var gardenVoicePrompts = GardenVoicePrompts()
    private var gardenSeeds: Set<Int> = Set(0..<4)
    private var appleVisit: AppleVisit?
    private var appleScore = AppleCatchScore()
    private var appleHarvest = AppleHarvest()
    private var steeringAppleBasket = false
    private var appleBasketMinX: CGFloat = 0
    private var nextAppleVisitor = AppleVisit.Species.pig
    private var appleWait: TimeInterval = 5
    private var appleVisitorWait: TimeInterval = 12
    private var eggs = EggBasket()
    private var eggRoundNumber = 0
    private enum EggFeedback { case wrongColor, collected(Int), finished }
    private var eggFeedback: EggFeedback?
    private var care = CareMask()
    private var careTool = CareTool.sponge
    private var careSequence = CareSequence()
    private var feedingProgress = FeedingProgress()
    private var feedingChoices: [Food] = []
    private var requestIdleRemaining: TimeInterval = 180
    private var careEffectElapsed: TimeInterval = 0
    private var tractor = Preferences().tractorProgress
    private let tractorRoadY: CGFloat = 190
    private var activeTouch: UITouch?
    private var dragging: SKNode?
    private var origin = CGPoint.zero
    private var previous = CGPoint.zero
    private var tractorBusy = false
    private var driving = false
    private var driveDirection: Double = 1
    private var lastTime: TimeInterval = 0
    private var dirt: [CGPoint] = []
    private var animal: Animal { animals[animalIndex % animals.count] }

    func setMapViewport(_ viewport: CGSize) {
        mapViewport = viewport
        if currentBackdrop == .map { updateMapArtwork() }
        updateGameplayBackdrop()
        if activity == .garden {
            for (index, point) in gardenPlots.enumerated() {
                childNode(withName: "plot_\(index)")?.position = point
            }
        }
        if activity == .tractor {
            for slot in 0..<tractor.deliveredCount {
                childNode(withName: "storedHay_\(slot)")?.position = storedHayPosition(slot)
            }
        }
    }

    func setLanguage(_ language: FarmLanguage) {
        guard self.language != language else { return }
        self.language = language
        guard let view else { return }
        view.accessibilityLanguage = language.rawValue
        guard !animals.isEmpty else {
            (childNode(withName: "loadError") as? SKLabelNode)?.text = loadErrorText
            return
        }
        let title = activity?.title(in: language) ?? (currentBackdrop == .map ? mapTitle : barnTitle)
        view.accessibilityValue = title
        (childNode(withName: "screenTitle") as? SKLabelNode)?.text = title
        switch activity {
        case .feed:
            for food in feedingChoices {
                childNode(withName: "food_" + food.rawValue)?.accessibilityLabel = food.title(in: language)
            }
            updateFeedCounter()
        case .care: updateCareAccessibility()
        case .sounds: view.accessibilityLabel = quizAccessibilityLabel
        case .eggs: updateEggBasket()
        case .garden: updateGardenPrompt()
        case .tractor: updateTractorAccessibility()
        case .apples: updateAppleScore()
        case nil: view.accessibilityLabel = title
        }
    }

    private func updateGameplayBackdrop() {
        guard currentBackdrop != .map else {
            camera = nil
            return
        }
        let format = FarmMapFormat(viewport: mapViewport)
        let panorama = childNode(withName: "gameLandscapeBackdrop") as? SKSpriteNode
        for child in children where child.name == "gameOriginalBackdrop" || child.name == "gameOriginalCloud" {
            child.isHidden = format != .original
        }
        guard format != .original else {
            camera = nil
            scaleMode = .aspectFit
            panorama?.isHidden = true
            return
        }

        let unit = min(mapViewport.width / size.width, mapViewport.height / size.height)
        let visible = CGSize(width: mapViewport.width / unit, height: mapViewport.height / unit)
        // Fill the SKView without letterboxing, then counter the non-uniform scale
        // with the camera. All game coordinates still use one proportional scale.
        scaleMode = .fill
        if gameplayCamera.parent == nil { addChild(gameplayCamera) }
        gameplayCamera.position = CGPoint(x: size.width / 2, y: size.height / 2)
        gameplayCamera.xScale = visible.width / size.width
        gameplayCamera.yScale = visible.height / size.height
        camera = gameplayCamera

        let background = panorama ?? SKSpriteNode()
        if panorama == nil {
            background.name = "gameLandscapeBackdrop"
            background.zPosition = -11
            addChild(background)
        }
        let texture = SKTexture(imageNamed: format.scenery(named: currentBackdrop.rawValue))
        let pixels = texture.size()
        let scale = max(visible.width / pixels.width, visible.height / pixels.height)
        background.texture = texture
        background.size = CGSize(width: pixels.width * scale, height: pixels.height * scale)
        background.position = gameplayCamera.position
        background.isHidden = false
        if currentBackdrop == .coop { addCoopWindowViews(to: background, format: format) }
    }

    private func addCoopWindowViews(to background: SKSpriteNode, format: FarmMapFormat) {
        background.removeChildren(in: background.children)
        // Both panes show the distant hills at the same height as the exterior.
        let exterior = SKTexture(imageNamed: "CoopBackgroundWide")
        let panes: [CGRect]
        let artworkHeight: CGFloat
        switch format {
        case .wide:
            panes = [CGRect(x: 176, y: 61, width: 68, height: 33), CGRect(x: 395, y: 61, width: 68, height: 33)]
            artworkHeight = 294
        case .tablet:
            panes = [CGRect(x: 124, y: 125, width: 98, height: 50), CGRect(x: 416, y: 125, width: 99, height: 50)]
            artworkHeight = 480
        case .original:
            panes = [CGRect(x: 123, y: 86, width: 92, height: 46), CGRect(x: 426, y: 86, width: 91, height: 46)]
            artworkHeight = 480
        }
        let width = background.size.width / 640
        let height = background.size.height / artworkHeight
        for (index, frame) in panes.enumerated() {
            let source = CGRect(x: (index == 0 ? 5.0 : 12.0) / 640, y: 1 - 94.0 / 294,
                                width: 68.0 / 640, height: 33.0 / 294)
            let windowSize = CGSize(width: frame.width * width, height: frame.height * height)
            let view = SKSpriteNode(texture: SKTexture(rect: source, in: exterior), size: windowSize)
            view.xScale = index == 0 ? 1 : -1
            let crop = SKCropNode()
            let mask = SKShapeNode(rectOf: windowSize, cornerRadius: 3 * min(width, height))
            mask.fillColor = .white
            mask.strokeColor = .clear
            crop.maskNode = mask
            crop.addChild(view)
            crop.position = CGPoint(x: (frame.midX - 320) * width, y: (artworkHeight / 2 - frame.midY) * height)
            crop.zPosition = 1
            background.addChild(crop)
        }
    }

    private func updateMapArtwork() {
        let format = FarmMapFormat(viewport: mapViewport)
        scaleMode = format == .original ? .aspectFit : .fill
        backgroundColor = .clear
        childNode(withName: "mapBackdrop")?.isHidden = true
        for child in children where child.name == "mapOriginalDetail" {
            child.isHidden = format != .original || !(child is SKSpriteNode)
        }
    }

    private var loadErrorText: String {
        language.text("De boerderij kan niet worden geladen.", "The farm could not load.")
    }

    override func didMove(to view: SKView) {
        setMapViewport(view.bounds.size)
        view.accessibilityLanguage = language.rawValue
        #if DEBUG
        if ProcessInfo.processInfo.environment["FARM_TEST_RESET_FENCE"] == "1" {
            Preferences().fenceProgress = FenceProgress()
        }
        if ProcessInfo.processInfo.environment["FARM_TEST_RESET_SCORES"] == "1" {
            Preferences().appleTotal = 0
            Preferences().eggTotal = 0
        }
        if ProcessInfo.processInfo.environment["FARM_TEST_RESET_TRACTOR"] == "1" {
            tractor = TractorState()
            Preferences().tractorProgress = tractor
        }
        #endif
        backgroundColor = SKColor(red: 0.83, green: 0.94, blue: 0.91, alpha: 1)
        do {
            guard let url = Bundle.main.url(forResource: "animals", withExtension: "json") else { throw CocoaError(.fileNoSuchFile) }
            animals = try ContentLoader.animals(data: Data(contentsOf: url))
            showMap()
        } catch { label(loadErrorText, at: CGPoint(x: 512, y: 320), size: 30, name: "loadError") }
    }
    @discardableResult private func label(_ text: String, at point: CGPoint, size: CGFloat = 36, name: String? = nil) -> SKLabelNode {
        let node = SKLabelNode(fontNamed: "AvenirNext-Bold")
        node.text = text; node.fontSize = size; node.fontColor = SKColor(red: 0.18, green: 0.33, blue: 0.25, alpha: 1)
        node.verticalAlignmentMode = .center; node.position = point; node.name = name; node.zPosition = 2; addChild(node); return node
    }
    @discardableResult private func button(_ text: String, name: String, at point: CGPoint, width: CGFloat = 110) -> SKNode {
        let node = SKShapeNode(rectOf: CGSize(width: width, height: 78), cornerRadius: 26)
        node.fillColor = .white; node.strokeColor = SKColor(red: 0.72, green: 0.83, blue: 0.64, alpha: 1); node.lineWidth = 3
        node.position = point; node.name = name; node.zPosition = 4; addChild(node)
        let textNode = SKLabelNode(fontNamed: "AvenirNext-Bold"); textNode.text = text; textNode.fontSize = 36; textNode.fontColor = .darkGray; textNode.verticalAlignmentMode = .center; textNode.name = name; node.addChild(textNode)
        return node
    }
    private func base(_ title: String, backdrop: Backdrop = .barn, showsTitle: Bool = true) {
        // Activity/animal changes in the same barn must not restart a crossing.
        let continuingBarn = currentBackdrop == .barn && backdrop == .barn
        let residentMouse = continuingBarn ? childNode(withName: "ambientMouse") : nil
        let residentSnack = continuingBarn ? childNode(withName: "ambientMouseSnack") : nil
        if currentBackdrop == .field {
            Preferences().tractorProgress = tractor
            if tractor.isComplete { tractor = TractorState() }
        }
        residentMouse?.removeFromParent()
        residentSnack?.removeFromParent()
        removeAllActions(); removeAllChildren(); dragging = nil; driving = false; tractorBusy = false; rabbitPhase = nil
        if let residentMouse { addChild(residentMouse) }
        if let residentSnack { addChild(residentSnack) }
        if !continuingBarn {
            mouseWalk = nil
            mouseWait = Double.random(in: 3...6)
        }
        appleVisit = nil
        AudioManager.shared.stopVoice()
        AudioManager.shared.stopEffect()
        AudioManager.shared.setRabbitEating(false)
        AudioManager.shared.setAmbience(indoors: backdrop == .barn, coop: backdrop == .coop)
        currentBackdrop = backdrop
        scaleMode = .aspectFit
        onBackdropChanged?(backdrop)
        AudioManager.shared.setTractorSound(nil)
        AudioManager.shared.setShowerRunning(false)
        let background = SKSpriteNode(imageNamed: backdrop.rawValue)
        let sourceSize = background.size
        let scale = max(size.width / sourceSize.width, size.height / sourceSize.height)
        background.setScale(scale)
        background.position = CGPoint(x: size.width / 2, y: size.height / 2)
        background.zPosition = -10
        // Window views have their own shader so only the glass area moves.
        let cloudRegions: String
        switch backdrop {
        case .map, .field, .garden, .orchard:
            cloudRegions = ""
        case .barn:
            cloudRegions = """
                if (uv.y > 0.724 && uv.y < 0.789) {
                    if (uv.x > 0.436 && uv.x < 0.493) uv.x = clamp(uv.x + sin(u_time * 0.16) * 0.007, 0.437, 0.492);
                    if (uv.x > 0.508 && uv.x < 0.563) uv.x = clamp(uv.x + sin(u_time * 0.16 + 1.0) * 0.007, 0.509, 0.562);
                }
                """
        case .coop:
            cloudRegions = ""
        }
        let interiorFinish: String
        switch backdrop {
        case .barn:
            interiorFinish = """
                color.rgb *= 1.0 - 0.17 * smoothstep(0.30, 0.52, abs(uv.x - 0.5));
                color.rgb += pool(uv, vec2(0.43, 0.25), vec2(0.25, 0.12)) * vec3(0.08, 0.045, 0.008);
                vec2 point = v_tex_coord;
                float wall = surface(point, vec4(0.21, 0.79, 0.405, 0.808));
                wall *= 1.0 - surface(point, vec4(0.414, 0.586, 0.59, 0.823));
                float beam = surface(point, vec4(0.168, 0.832, 0.810, 0.860));
                color.rgb *= 1.0 + wall * woodGrain(point.yx) + beam * woodGrain(point);
                float corner = pool(point, vec2(0.20, 0.39), vec2(0.19, 0.08))
                             + pool(point, vec2(0.80, 0.39), vec2(0.19, 0.08));
                color.rgb *= 1.0 - 0.18 * corner;
                """
        case .coop:
            interiorFinish = """
                color.rgb *= 1.0 - 0.14 * smoothstep(0.28, 0.52, abs(uv.x - 0.5));
                color.rgb += (pool(uv, vec2(0.31, 0.25), vec2(0.15, 0.12))
                           + pool(uv, vec2(0.69, 0.25), vec2(0.15, 0.12))) * vec3(0.07, 0.04, 0.01);
                vec2 point = v_tex_coord;
                float windows = surface(point, vec4(0.16, 0.365, 0.62, 0.83))
                              + surface(point, vec4(0.63, 0.84, 0.62, 0.83));
                float wall = surface(point, vec4(0.11, 0.89, 0.575, 0.885)) * (1.0 - windows);
                float shelf = surface(point, vec4(0.08, 0.92, 0.374, 0.431));
                color.rgb *= 1.0 + (wall + shelf) * woodGrain(point);
                float straw = 1.0 - smoothstep(0.205, 0.255, point.y);
                color.rgb *= 1.0 + straw * strawGrain(point);
                color.rgb *= 1.0 - 0.17 * pool(point, vec2(0.50, 0.357), vec2(0.48, 0.065));
                """
        default:
            interiorFinish = ""
        }
        if backdrop == .barn || backdrop == .coop {
            background.shader = SKShader(source: """
                float pool(vec2 uv, vec2 center, vec2 radius) {
                    return 1.0 - smoothstep(0.0, 1.0, length((uv - center) / radius));
                }
                float surface(vec2 point, vec4 bounds) {
                    vec2 inside = smoothstep(bounds.xz, bounds.xz + 0.012, point)
                        * (1.0 - smoothstep(bounds.yw - 0.012, bounds.yw, point));
                    return inside.x * inside.y;
                }
                float woodGrain(vec2 point) {
                    float bend = 1.9 * sin(point.x * 18.0 + point.y * 57.0)
                               + 0.55 * sin(point.x * 61.0 - point.y * 19.0);
                    float grain = sin(point.y * 530.0 + bend);
                    float streak = smoothstep(0.70, 0.98, sin(point.y * 278.0 + 1.4 * bend));
                    float variation = 0.55 + 0.45 * sin(point.x * 31.0 + point.y * 195.0);
                    return grain * 0.037 - streak * (0.058 + 0.057 * variation);
                }
                float strawGrain(vec2 point) {
                    vec2 cell = vec2(point.x * 89.0 + point.y * 19.0, point.y * 62.0);
                    vec2 index = floor(cell);
                    vec2 reed = fract(cell) - vec2(0.5, 0.26 + 0.48 * fract(sin(dot(index, vec2(9.17, 13.41))) * 753.39));
                    float strand = (1.0 - smoothstep(0.045, 0.13, abs(reed.y - reed.x * 0.42)))
                                 * (1.0 - smoothstep(0.20, 0.45, abs(reed.x)));
                    return strand * (0.14 * sin(dot(index, vec2(2.31, 3.79))) - 0.035);
                }
                void main() {
                    vec2 uv = v_tex_coord;
                    \(cloudRegions)
                    vec4 color = texture2D(u_texture, clamp(uv, 0.0, 1.0));
                    \(interiorFinish)
                    gl_FragColor = color;
                }
                """)
        }
        backgroundColor = backdrop == .map ? .clear : SKColor(red: 0.83, green: 0.94, blue: 0.91, alpha: 1)
        background.name = backdrop == .map ? "mapBackdrop" : "gameOriginalBackdrop"
        addChild(background)
        if backdrop == .coop { addCoopWindowViews(to: background, format: .original) }
        if let texture = background.texture {
            let backgroundSize = CGSize(width: sourceSize.width * scale, height: sourceSize.height * scale)
            addOutdoorClouds(backdrop.outdoorCloudWindows, texture: texture, backgroundSize: backgroundSize)
        }
        updateGameplayBackdrop()
        if showsTitle {
            let titlePlate = SKShapeNode(rectOf: CGSize(width: 680, height: 62), cornerRadius: 24)
            titlePlate.fillColor = SKColor.white.withAlphaComponent(0.92)
            titlePlate.strokeColor = SKColor(red: 0.72, green: 0.83, blue: 0.64, alpha: 1)
            titlePlate.position = CGPoint(x: 512, y: 575)
            titlePlate.name = "titlePlate"
            titlePlate.zPosition = 1
            addChild(titlePlate)
            label(title, at: CGPoint(x: 512, y: 575), size: 34, name: "screenTitle")
        }
        if backdrop == .garden { addFlutteringBird() }
        if backdrop == .barn { addBarnWeb() }
        view?.isAccessibilityElement = true
        view?.accessibilityLabel = title
        view?.accessibilityValue = title
        if backdrop != .map { button("←", name: "home", at: CGPoint(x: 948, y: 575)) }
    }

    private func addOutdoorClouds(_ windows: [CGRect], texture: SKTexture, backgroundSize: CGSize) {
        let travel: CGFloat = 0.006
        for (index, window) in windows.enumerated() {
            let crop = SKCropNode()
            crop.name = currentBackdrop == .map ? "mapOriginalDetail" : "gameOriginalCloud"
            let viewport = CGSize(width: window.width * backgroundSize.width,
                                  height: window.height * backgroundSize.height)
            let mask = SKSpriteNode(color: .white, size: viewport)
            crop.maskNode = mask
            crop.position = CGPoint(x: size.width / 2 + (window.midX - 0.5) * backgroundSize.width,
                                    y: size.height / 2 + (window.midY - 0.5) * backgroundSize.height)
            crop.zPosition = -9
            let source = window.insetBy(dx: -travel, dy: 0)
            let cloud = SKSpriteNode(texture: SKTexture(rect: source, in: texture),
                                     size: CGSize(width: source.width * backgroundSize.width,
                                                  height: viewport.height))
            crop.addChild(cloud)
            addChild(crop)

            let direction: CGFloat = index.isMultiple(of: 2) ? 1 : -1
            let distance = travel * backgroundSize.width * direction
            let outward = SKAction.moveTo(x: distance, duration: 11 + Double(index))
            let inward = SKAction.moveTo(x: -distance, duration: 11 + Double(index))
            outward.timingMode = .easeInEaseOut
            inward.timingMode = .easeInEaseOut
            cloud.run(.repeatForever(.sequence([outward, inward])))
        }
    }

    private func addFlutteringBird() {
        let bird = FarmBirdArtwork.make()
        bird.name = "bird"; bird.position = CGPoint(x: 930, y: 450); bird.zPosition = 3
        addChild(bird)
        if currentBackdrop == .orchard {
            bird.zPosition = -1
            let perches = [CGPoint(x: 460, y: 452), CGPoint(x: 566, y: 469),
                           CGPoint(x: 668, y: 409)]
            bird.position = perches[0]
            scheduleAmbientFlight(bird, destinations: perches, isBird: true, initialPause: 9)
            return
        }
        if currentBackdrop == .garden {
            // The bird's feet sit 28 points below its center, on the hedge tops.
            let perches = [CGPoint(x: 85, y: 506), CGPoint(x: 315, y: 474),
                           CGPoint(x: 560, y: 497), CGPoint(x: 490, y: 426)]
            bird.position = perches[0]
            scheduleAmbientFlight(bird, destinations: perches, isBird: true)
            return
        }
    }
    private func chooseAnimal() {
        animalIndex = animals.indices.filter { $0 != animalIndex }.randomElement() ?? animalIndex
    }
    private func nextAnimal() {
        guard let activity, activity == .feed || activity == .care, phase == .playing else { return }
        phase = .celebrating
        let outgoing = childNode(withName: "animal")
        outgoing?.run(.moveBy(x: -850, y: 0, duration: 0.22))
        run(.sequence([.wait(forDuration: 0.22), .run { [weak self] in
            guard let self else { return }
            self.chooseAnimal()
            self.feedingProgress = FeedingProgress()
            if activity == .care {
                self.careSequence.completeTool()
                if self.careSequence.isComplete { self.careSequence = CareSequence() }
            }
            self.start(activity, greeting: false)
            AudioManager.shared.play([.recording("swipe")])
            if let incoming = self.childNode(withName: "animal") {
                incoming.position.x += 850
                incoming.run(.moveBy(x: -850, y: 0, duration: 0.22))
            }

        }]), withKey: "animalTransition")
    }

    private func addOutdoorDepth() {
        for index in 0..<24 {
            let x = CGFloat((index * 173 + 27) % 1024)
            let y = CGFloat(12 + (index * 31) % 65)
            let path = CGMutablePath()
            for offset in [-8, 0, 8] {
                path.move(to: CGPoint(x: x, y: y))
                path.addQuadCurve(to: CGPoint(x: x + CGFloat(offset), y: y + 18),
                                  control: CGPoint(x: x + CGFloat(offset), y: y + 6))
            }
            let tuft = SKShapeNode(path: path)
            tuft.strokeColor = SKColor(red: 0.24, green: 0.46, blue: 0.15, alpha: 0.65)
            tuft.lineWidth = 2; tuft.zPosition = -3
            addChild(tuft)
        }
        let centers: [CGPoint] = currentBackdrop == .field
            ? [CGPoint(x: 450, y: 185), CGPoint(x: 850, y: 185)]
            : gardenPlots.map { CGPoint(x: $0.x + 12, y: $0.y - 28) }
        for center in centers {
            let shadow = SKShapeNode(ellipseOf: CGSize(width: 190, height: 34))
            shadow.position = center
            shadow.fillColor = SKColor(red: 0.20, green: 0.31, blue: 0.12, alpha: 0.20)
            shadow.strokeColor = .clear; shadow.zPosition = -4
            addChild(shadow)
        }
    }

    private func addOrchardDepth() {
        for index in 0..<26 {
            let x = CGFloat((index * 193 + 37) % 1024)
            let y = CGFloat(18 + (index * 47) % 125)
            let scale = 1.3 - y / 180
            let path = CGMutablePath()
            for offset in [-8, 0, 8] {
                path.move(to: CGPoint(x: x, y: y))
                path.addQuadCurve(to: CGPoint(x: x + CGFloat(offset) * scale, y: y + 14 * scale),
                                  control: CGPoint(x: x + CGFloat(offset) * scale, y: y + 5))
            }
            let grass = SKShapeNode(path: path)
            grass.strokeColor = SKColor(red: 0.24, green: 0.48, blue: 0.13, alpha: 1)
            grass.lineWidth = 3 * scale; grass.zPosition = -2
            addChild(grass)
        }
        let shadow = SKShapeNode(ellipseOf: CGSize(width: 430, height: 54))
        shadow.position = CGPoint(x: 590, y: 115)
        shadow.fillColor = SKColor(red: 0.22, green: 0.39, blue: 0.12, alpha: 0.18)
        shadow.strokeColor = .clear; shadow.zPosition = -4
        addChild(shadow)
    }

    private var mapTitle: String {
        language.text("Kom je spelen op de boerderij?", "Come play on the farm!")
    }

    private var barnTitle: String {
        language.text("Welkom in de stal", "Welcome to the barn")
    }

    private func showMap() {
        activity = nil; phase = .exploring
        base(mapTitle, backdrop: .map, showsTitle: false)
        for landmark in FarmMapLandmark.western {
            let rect = landmark.rect
            let target = SKShapeNode(rectOf: rect.size, cornerRadius: 22)
            target.position = CGPoint(x: rect.midX, y: size.height - rect.midY)
            target.fillColor = SKColor.white.withAlphaComponent(0.001)
            target.lineWidth = 0
            target.name = landmark.id
            target.zPosition = 3
            addChild(target)
        }
        updateMapArtwork()
    }

    private func barn() {
        activity = nil; phase = .playing; base(barnTitle, showsTitle: false)
        for (i, item) in barnGames.enumerated() {
            let icon = BarnMenuArtwork.icon(for: item)
            icon.name = item.rawValue
            icon.position = CGPoint(x: CGFloat(260 + i * 250), y: 200)
            icon.zPosition = 4
            let lock = SKLabelNode(text: "🔒")
            lock.name = "barnGameLock"
            lock.fontSize = 43
            lock.verticalAlignmentMode = .center
            lock.position = CGPoint(x: 75, y: 63)
            lock.zPosition = 1
            lock.isHidden = !barnGamesLocked
            icon.addChild(lock)
            addChild(icon)
        }
        addBarnFly(onRight: true)
        playOpeningCue([.voice(.barnWelcome)])
    }
    private var quizAccessibilityLabel: String {
        language == .spanish ? "¿Qué animal oyes? Animales: " : language.text("Wie hoor je? Dieren: ", "What animal do you hear? Animals: ")
            + choices.map { $0.name(in: language) }.joined(separator: ", ")
    }

    private func drawAnimal(_ item: Animal, at point: CGPoint, name: String, size: CGFloat = 260) {
        let node = AnimalRenderer.make(item, size: size, language: language)
        node.position = point; node.name = name; node.zPosition = 2; addChild(node)
        node.run(.repeatForever(.sequence([.moveBy(x: 0, y: 4, duration: item.idleDuration), .moveBy(x: 0, y: -4, duration: item.idleDuration)])))
    }
    private func start(_ item: Activity, greeting: Bool = true, quizDirection: QuizSlideDirection = .right) {
        guard canStartActivity?(item) ?? false else { return }
        let previousQuizLabel = view?.accessibilityLabel
        if greeting && (item == .feed || item == .care) {
            chooseAnimal()
            feedingProgress = FeedingProgress()
            careSequence = CareSequence()
        }
        activity = item; phase = .playing; Preferences().lastActivity = item.rawValue
        let backdrop: Backdrop
        switch item {
        case .feed, .care, .sounds: backdrop = .barn
        case .tractor: backdrop = .field
        case .apples: backdrop = .orchard
        case .garden: backdrop = .garden
        case .eggs: backdrop = .coop
        }
        base(item.title(in: language), backdrop: backdrop, showsTitle: false)
        requestIdleRemaining = 180
        if [.tractor, .garden].contains(item) { addOutdoorDepth() }
        addGameCritter(for: item)
        switch item {
        case .apples:
            setupAppleGame()
            playOpeningCue([.voice(.catchApples)])
        case .feed:
            drawAnimal(animal, at: barnAnimalPoint, name: "animal", size: 300)
            feedingChoices = FeedingChoices.make(for: animal, previous: feedingChoices)
            for (i, food) in feedingChoices.enumerated() {
                let icon = SKShapeNode(rectOf: CGSize(width: 110, height: 78), cornerRadius: 20)
                icon.fillColor = .white.withAlphaComponent(0.001); icon.strokeColor = .clear
                icon.name = "food_" + food.rawValue
                icon.accessibilityLabel = food.title(in: language)
                icon.position = CGPoint(x: CGFloat(192 + i * 160), y: 140); icon.zPosition = 4
                if food == .catFood {
                    icon.addChild(BarnMenuArtwork.milkBowl())
                } else {
                    let art = SKLabelNode(text: food.symbol)
                    art.fontSize = 64
                    art.verticalAlignmentMode = .center
                    icon.addChild(art)
                }
                addChild(icon)
            }
            AudioManager.shared.stopVoice()
            feedingIdleRemaining = 5
            addScoreBadge(name: "feedCounter", scale: 0.5)
            updateFeedCounter()
            if greeting { playOpeningCue([.voice(.feed)]) }
            addBarnFly()
        case .care:
            careTool = careSequence.tool
            care = CareMask(); drawAnimal(animal, at: barnAnimalPoint, name: "animal", size: 300)
            dirt = (0..<CareMask.spotCount).map { (index: Int) -> CGPoint in
                let column = CGFloat(index % 6)
                let row = CGFloat(index / 6)
                return CGPoint(x: 412 + column * 40, y: barnAnimalPoint.y - 75 + row * 38)
            }
            for (i, point) in dirt.enumerated() {
                let spot = SKShapeNode(circleOfRadius: 17); spot.fillColor = .brown; spot.strokeColor = .clear; spot.alpha = 0.7; spot.position = point; spot.name = "dirt_\(i)"; spot.zPosition = 3; addChild(spot)
            }
            for (index, tool) in CareTool.allCases.enumerated() {
                careToolButton(tool, at: CGPoint(x: 280 + index * 232, y: 130))
            }
            updateCareAccessibility()
            playOpeningCue([.voice(careTool.voiceLine)])
            feedingIdleRemaining = 5
        case .sounds:
            addBarnFly(onRight: true)
            choices = quiz.next(animals: animals)
            let quizLabel = quizAccessibilityLabel
            view?.accessibilityLabel = greeting ? quizLabel : previousQuizLabel
            for (i, animal) in choices.enumerated() {
                let name = "answer_" + animal.id
                drawAnimal(animal, at: CGPoint(x: CGFloat(260 + i * 250), y: 210), name: name, size: 210)
                if !greeting, let incoming = childNode(withName: name) {
                    let offset = quizDirection.entranceOffset(sceneWidth: size.width)
                    incoming.position.x += offset
                    let slide = SKAction.moveBy(x: -offset, y: 0, duration: 0.52)
                    slide.timingMode = .easeOut
                    incoming.run(slide)
                }
            }
            if let answer = choices.first(where: { $0.id == quiz.answer }) {
                let cues: [AudioCue] = greeting
                    ? [.voice(.animalQuiz), .pause(1), .recording(answer.sound)]
                    : [.recording(answer.sound)]
                if greeting { playOpeningCue(cues) }
                else {
                    phase = .celebrating
                    run(.sequence([.wait(forDuration: 0.52), .run { [weak self] in
                        self?.phase = .playing
                        self?.view?.accessibilityLabel = self?.quizAccessibilityLabel
                        AudioManager.shared.play(cues)
                    }]))
                }
            }
        case .eggs:
            eggs = EggBasket(resumingTotal: Preferences().eggTotal)
            eggRoundNumber = 0
            let basket = EggGameArtwork.basket()
            basket.name = "basket"
            basket.position = CGPoint(x: 512, y: 125)
            basket.zPosition = 4
            addChild(basket)
            let counter = button("", name: "eggCounter", at: CGPoint(x: 695, y: 115), width: 156)
            if let count = counter.children.first as? SKLabelNode {
                count.name = "eggCount"
                count.position.x = 20
                count.fontSize = 34
            }
            let total = addScoreBadge(name: "eggTotal", numberX: 23)
            for (index, color) in [EggColor.white, .brown].enumerated() {
                let egg = EggGameArtwork.egg(color: color, height: 33)
                egg.position.x = CGFloat(-43 + index * 23)
                egg.zPosition = 1
                total.addChild(egg)
            }
            beginEggRound()
            scheduleCoopChicken(after: Double.random(in: 4...7))
        case .garden:
            gardenVoicePrompts = GardenVoicePrompts()
            for i in garden.plots.indices {
                drawGardenPlot(i)
                if garden.plots[i] == .watered || garden.plots[i] == .growing { growPlant(i) }
            }
            let dish = GardenArtwork.seedDish()
            dish.position = CGPoint(x: 192 + gardenTrayOffset, y: 100); dish.zPosition = 4
            addChild(dish)
            if gardenSeeds.isEmpty { gardenSeeds = Set(0..<4) }
            drawGardenSeeds()
            let can = GardenArtwork.wateringCan()
            can.name = "watering"; can.position = CGPoint(x: 385 + gardenTrayOffset, y: 100); can.zPosition = 4
            addChild(can)
            let basket = EggGameArtwork.basket()
            basket.name = "harvest"; basket.position = CGPoint(x: 710, y: 125)
            basket.setScale(0.8); basket.zPosition = 4; addChild(basket)
            drawBasketCarrot()
            addGardenRabbitIfNeeded()
            addFlowerBee(at: [CGPoint(x: 813, y: 66), CGPoint(x: 920, y: 46), CGPoint(x: 984, y: 77)])
            updateGardenPrompt()
            playOpeningCue([.voice(.plantSeeds)])
        case .tractor:
            let perches = [CGPoint(x: 110, y: 472), CGPoint(x: 310, y: 501),
                           CGPoint(x: 584, y: 476), CGPoint(x: 910, y: 446)]
            let bird = FarmBirdArtwork.wander(west: perches, atScale: 0.86, perchPause: 9...17)
            bird.name = "bird"
            bird.zPosition = 3
            addChild(bird)
            tractor.beginReturn()
            tractorBusy = tractor.returning
            addFieldButterfly()
            addFlowerBee(at: [CGPoint(x: 805, y: 53), CGPoint(x: 900, y: 39), CGPoint(x: 982, y: 67)])
            if !tractor.loaded && !tractor.delivered { addTractorHay() }
            for slot in 0..<tractor.deliveredCount {
                let hay = TractorArtwork.hayBale()
                hay.position = storedHayPosition(slot)
                storeHay(hay, slot: slot)
                addChild(hay)
            }
            let vehicle = TractorArtwork.vehicle()
            let trailer = TractorArtwork.trailer()
            trailer.name = "trailer"; trailer.position.x = -145
            if tractor.loaded {
                let hay = TractorArtwork.hayBale()
                hay.name = "hay"
                hay.position.y = 35
                hay.zPosition = 5
                trailer.addChild(hay)
            }
            vehicle.addChild(trailer)
            vehicle.name = "vehicle"; vehicle.position = CGPoint(x: tractor.position, y: tractorRoadY + 48); vehicle.zPosition = 3
            addChild(vehicle)
            button("◀︎", name: "reverse", at: CGPoint(x: 200, y: 65), width: 140)
            button("▶︎", name: "drive", at: CGPoint(x: 390, y: 65), width: 160)
            let horn = TractorArtwork.horn()
            horn.name = "horn"; horn.position = CGPoint(x: 650, y: 65); horn.zPosition = 4
            addChild(horn)
            let parking = SKShapeNode(rectOf: CGSize(width: 80, height: 12), cornerRadius: 6)
            parking.fillColor = .white.withAlphaComponent(0.8); parking.strokeColor = .clear
            parking.position = CGPoint(x: TractorState.barnPosition, y: tractorRoadY - 5)
            addChild(parking)
            updateTractorAccessibility()
            playOpeningCue([.voice(.takeHayToBarn)])
        }
    }

    private func playOpeningCue(_ cues: [AudioCue]) {
        run(.sequence([.wait(forDuration: 1), .run {
            AudioManager.shared.enqueue(cues)
        }]), withKey: "openingCue")
    }

    @discardableResult private func addScoreBadge(name: String, scale: CGFloat = 1, numberX: CGFloat = 0) -> SKShapeNode {
        let badge = SKShapeNode(rectOf: CGSize(width: 122, height: 54), cornerRadius: 19)
        badge.fillColor = .white
        badge.strokeColor = SKColor(red: 0.72, green: 0.83, blue: 0.64, alpha: 1)
        badge.position = CGPoint(x: 942, y: 507)
        badge.zPosition = 6
        badge.name = name
        badge.setScale(scale)
        let count = SKLabelNode(fontNamed: "AvenirNext-Bold")
        count.name = "scoreNumber"
        count.position.x = numberX
        count.verticalAlignmentMode = .center
        count.fontColor = .darkGray
        count.fontSize = scale == 1 ? 26 : 38
        badge.addChild(count)
        addChild(badge)
        return badge
    }

    private func updateFeedCounter() {
        let remaining = feedingProgress.remaining(for: animal)
        (childNode(withName: "feedCounter/scoreNumber") as? SKLabelNode)?.text = String(remaining)
        let name = animal.name(in: language)
        view?.accessibilityLabel = (language == .spanish ? "Dar de comer a los animales. \(name). Quedan \(remaining). Comida: " : language.text(
            "Dieren voeren. \(name). Nog \(remaining). Voeding: ",
            "Feed the animals. \(name). \(remaining) left. Food: "
        )) + feedingChoices.map { $0.title(in: language) }.joined(separator: ",")
    }

    private func celebrateGameCompletion(confetti: Bool = false) {
        removeAction(forKey: "celebrationReset")
        phase = .celebrating
        if confetti { addFallingConfetti() }
        AudioManager.shared.play([.voice(.excellent)])
        run(.sequence([.wait(forDuration: 2.2), .run { [weak self] in
            self?.showMap()
        }]), withKey: "gameComplete")
    }
    private func addFallingConfetti() {
        let colors: [SKColor] = [.systemYellow, .systemPink, .systemMint, .systemOrange, .systemBlue]
        for index in 0..<72 {
            let piece = SKShapeNode(rectOf: CGSize(width: 8, height: 13), cornerRadius: 2)
            piece.fillColor = colors[index % colors.count]
            piece.strokeColor = .clear
            piece.position = CGPoint(x: CGFloat.random(in: 12...(size.width - 12)), y: size.height + 16)
            piece.zPosition = 30
            piece.zRotation = CGFloat.random(in: 0...(.pi * 2))
            let duration = Double.random(in: 1.2...1.75)
            let fall = SKAction.moveBy(x: CGFloat.random(in: -65...65), y: -(size.height + 32), duration: duration)
            let spin = SKAction.rotate(byAngle: CGFloat.random(in: -8...8), duration: duration)
            addChild(piece)
            piece.run(.sequence([
                .wait(forDuration: Double.random(in: 0...0.35)),
                .group([fall, spin]),
                .removeFromParent()
            ]))
        }
    }

    private func setupAppleGame() {
        appleScore = AppleCatchScore(resumingTotal: Preferences().appleTotal)
        appleHarvest = AppleHarvest()
        steeringAppleBasket = false
        let score = addScoreBadge(name: "appleScore", numberX: 15)
        let apple = OrchardApple()
        apple.setScale(0.74)
        apple.position.x = -31
        score.addChild(apple)
        updateAppleScore()
        appleWait = 5
        appleVisitorWait = 12
        nextAppleVisitor = .pig
        addFlutteringBird()
        addOrchardDepth()
        addOrchardFlowersAndBee()
        populateAppleCanopy()
        let can = GardenArtwork.wateringCan()
        can.name = "orchardWateringCan"
        can.position = CGPoint(x: 147, y: 109)
        can.zPosition = 7
        addChild(can)
        let basket = SKSpriteNode(imageNamed: "WickerBasket")
        basket.size = CGSize(width: 150, height: 105)
        basket.position = CGPoint(x: 512, y: 105); basket.name = "appleBasket"; basket.zPosition = 14
        addChild(basket)
        // Reserve the can's resting space even while it is watering or being dragged.
        appleBasketMinX = ceil(can.calculateAccumulatedFrame().maxX) + basket.size.width / 2 + 8
    }

    private func populateAppleCanopy(adding count: Int = AppleHarvest.capacity, animated: Bool = false) {
        let positions: [CGPoint] = [
            CGPoint(x: 337, y: 378), CGPoint(x: 400, y: 455), CGPoint(x: 483, y: 487),
            CGPoint(x: 573, y: 513), CGPoint(x: 666, y: 482), CGPoint(x: 761, y: 446),
            CGPoint(x: 823, y: 367), CGPoint(x: 735, y: 330), CGPoint(x: 648, y: 383),
            CGPoint(x: 540, y: 416), CGPoint(x: 445, y: 351), CGPoint(x: 369, y: 305)
        ]
        let occupied = children.filter { $0.name == "canopyApple" }.map(\.position)
        for point in positions.filter({ !occupied.contains($0) }).prefix(count) {
            let apple = OrchardApple()
            apple.name = "canopyApple"
            apple.position = point
            apple.setScale(animated ? 0.2 : 0.85)
            addChild(apple)
            if animated {
                apple.run(.sequence([.scale(to: 0.96, duration: 0.11), .scale(to: 0.85, duration: 0.08)]))
            }
        }
    }

    private func updateAppleScore() {
        (childNode(withName: "appleScore/scoreNumber") as? SKLabelNode)?.text = String(appleScore.caught)
        var description = language == .spanish ? "Atrapa manzanas. Manzanas atrapadas: \(appleScore.caught). Manzanas en el árbol: \(appleHarvest.remaining)." : language.text("Appels vangen. Gevangen appels: \(appleScore.caught). Appels aan de boom: \(appleHarvest.remaining).", "Catch apples. Apples caught: \(appleScore.caught). Apples on the tree: \(appleHarvest.remaining).")
        if appleHarvest.isWatering { description += language.text(" De boom krijgt water.", " The tree is being watered.") }
        else if appleHarvest.needsWater { description += language.text(" Geef de boomstam water met de gieter.", " Use the watering can to water the tree trunk.") }
        view?.accessibilityLabel = description
    }

    private func waterAppleTree(with can: SKNode, droppedAt point: CGPoint) -> Bool {
        guard !appleScore.isComplete, appleHarvest.beginWatering(at: point) else { return false }
        can.position = CGPoint(x: 487, y: 188)
        can.xScale = -1
        can.zRotation = -0.35
        can.zPosition = 8
        let drops = makeWaterDrops(at: CGPoint(x: 568, y: 185), duration: AppleHarvest.wateringDuration, fallDistance: 82)
        drops.name = "orchardWaterDrops"
        AudioManager.shared.play([.recording("orchard-watering")])
        updateAppleScore()
        return true
    }

    private func moveAppleBasket(to x: CGFloat) {
        childNode(withName: "appleBasket")?.position.x = min(934, max(appleBasketMinX, x))
    }

    private func updateApples(delta: TimeInterval) {
        guard !appleScore.isComplete, let basket = childNode(withName: "appleBasket") else { return }
        let beforeWatering = appleHarvest.remaining
        let filled = appleHarvest.advanceWatering(by: delta)
        if appleHarvest.remaining > beforeWatering {
            populateAppleCanopy(adding: appleHarvest.remaining - beforeWatering, animated: true)
            AudioManager.shared.playEffect("apple-pop")
            updateAppleScore()
        }
        if filled {
            childNode(withName: "orchardWaterDrops")?.removeFromParent()
            if let can = childNode(withName: "orchardWateringCan") {
                can.position = CGPoint(x: 147, y: 109)
                can.zRotation = 0
                can.xScale = 1
                can.zPosition = 7
            }
            appleWait = 2.5
            updateAppleScore()
        }
        updateAppleVisitor(delta: delta)
        appleVisitorWait -= delta
        if appleVisitorWait <= 0, childNode(withName: "appleVisitor") == nil {
            inviteAppleVisitor()
        }
        guard let apple = childNode(withName: "fallingApple") else {
            guard !appleHarvest.isWatering, appleHarvest.remaining > 0 else { return }
            appleWait -= delta
            if appleWait <= 0 {
                // Keep every fallen apple available to the visitor, with bounded scene size.
                guard children.filter({ $0.name == "fallenApple" || $0.name == "reservedApple" }).count < 8 else { return }
                let ripe = children.filter { $0.name == "canopyApple" && !$0.hasActions() }
                guard let next = ripe.randomElement(), appleHarvest.dropApple() else { return }
                updateAppleScore()
                next.name = "fallingApple"; next.zPosition = 5
                next.run(.scale(to: 1, duration: 0.2))
            }
            return
        }
        let oldY = apple.position.y
        apple.position.y -= CGFloat(delta) * 65
        // Test the crossing of the basket rim, so a miss cannot be caught near the ground.
        if appleScore.catchAtRim(from: oldY, to: apple.position.y, horizontalDistance: apple.position.x - basket.position.x) {
            Preferences().appleTotal = appleScore.caught
            updateAppleScore()
            apple.removeFromParent()
            if appleScore.isComplete {
                celebrateGameCompletion(confetti: true)
            } else {
                appleResult(caught: true)
            }
            basket.run(.sequence([.scale(to: 1.08, duration: 0.15), .scale(to: 1, duration: 0.2)]))
        } else if apple.position.y <= 65 {
            apple.position.y = 65
            apple.name = "fallenApple"
            apple.zPosition = 3
            apple.run(.sequence([.moveBy(x: 0, y: 8, duration: 0.12), .moveBy(x: 0, y: -8, duration: 0.15)]))
            appleResult(caught: false)
        }
    }

    private func appleResult(caught: Bool) {
        appleWait = 2.5
        var cues: [AudioCue] = [.recording(caught ? "success" : "error")]
        if appleHarvest.needsWater { cues.append(.voice(.waterTree)) }
        AudioManager.shared.enqueue(cues)
    }

    private func inviteAppleVisitor() {
        guard let snack = children.first(where: { $0.name == "fallenApple" && !$0.hasActions() }) else {
            appleVisitorWait = 2
            return
        }
        snack.name = "reservedApple"
        // Keep the shrinking fruit in front of the head's nested artwork layers.
        snack.zPosition = 11
        let fromLeft = nextAppleVisitor == .pig
        let visitor = AppleEatingAnimal(species: nextAppleVisitor, facingRight: fromLeft)
        visitor.name = "appleVisitor"
        visitor.zPosition = 7
        let mouth = visitor.loweredMouth
        let destination = snack.position.x - (fromLeft ? mouth.x : -mouth.x)
        let visit = AppleVisit(species: nextAppleVisitor, facingRight: fromLeft, destination: Double(destination))
        visitor.position = CGPoint(x: visit.x, y: Double(snack.position.y - mouth.y))
        addChild(visitor)
        appleVisit = visit
        nextAppleVisitor = nextAppleVisitor == .pig ? .horse : .pig
        appleVisitorWait = Double.random(in: 12...20)
    }

    private func updateAppleVisitor(delta: TimeInterval) {
        guard var visit = appleVisit,
              let visitor = childNode(withName: "appleVisitor") as? AppleEatingAnimal else { return }
        let wasLifting = visit.stage == .lifting
        let wasEating = visit.stage == .eating
        visit.advance(delta: delta)
        if !wasEating, visit.stage == .eating { AudioManager.shared.playEffect("rabbit-eat") }
        if wasLifting, visit.stage == .leaving,
           let snack = children.filter({ $0.name == "fallenApple" && !$0.hasActions() })
                .min(by: { abs($0.position.x - CGFloat(visit.x)) < abs($1.position.x - CGFloat(visit.x)) }) {
            snack.name = "reservedApple"
            snack.zPosition = 11
            let right = snack.position.x >= CGFloat(visit.x)
            let mouth = visitor.loweredMouth
            visit.retarget(destination: Double(snack.position.x - (right ? mouth.x : -mouth.x)), facingRight: right)
            visitor.face(right: right)
        }
        visitor.position.x = CGFloat(visit.x)
        visitor.pose(walkDistance: visit.distance, walking: visit.isWalking,
                     lowering: visit.headLowering, chewingTime: visit.stage == .eating ? visit.elapsed : nil)
        if let snack = childNode(withName: "reservedApple") as? OrchardApple,
           visit.bites > snack.bites {
            // Only the jaw moves while chewing; the mouth remains exactly at the fruit.
            snack.takeBites(visit.bites, fromRight: !visit.facingRight)
            showAppleCrumbs(at: visitor.mouthInScene, facingRight: visit.facingRight)
            if visit.bites == 4 { snack.removeFromParent() }
        }
        if visit.isComplete {
            visitor.removeFromParent()
            appleVisit = nil
            appleVisitorWait = Double.random(in: 6...12)
        } else {
            appleVisit = visit
        }
    }

    private func showAppleCrumbs(at point: CGPoint, facingRight: Bool) {
        for index in 0..<3 {
            let crumb = SKShapeNode(circleOfRadius: index == 0 ? 2.5 : 1.5)
            crumb.fillColor = SKColor(red: 1, green: 0.88, blue: 0.59, alpha: 1)
            crumb.strokeColor = .clear
            crumb.position = point
            crumb.zPosition = 12
            addChild(crumb)
            let direction: CGFloat = facingRight ? 1 : -1
            crumb.run(.sequence([
                .group([.moveBy(x: direction * CGFloat(8 + index * 4), y: -12, duration: 0.35),
                        .fadeOut(withDuration: 0.35)]),
                .removeFromParent()
            ]))
        }
    }

    private func drawGardenSeeds() {
        children.filter { $0.name?.hasPrefix("seed_") == true }.forEach { $0.removeFromParent() }
        for slot in gardenSeeds.sorted() {
            let seed = GardenArtwork.seed()
            seed.name = "seed_\(slot)"
            seed.position = CGPoint(x: CGFloat(158 + (slot % 2) * 68) + gardenTrayOffset, y: CGFloat(80 + (slot / 2) * 40))
            seed.zPosition = 5
            addChild(seed)
        }
    }
    private func drawGardenPlot(_ index: Int) {
        childNode(withName: "plot_\(index)")?.removeFromParent()
        let plot = SKShapeNode(rectOf: CGSize(width: 190, height: 90), cornerRadius: 18)
        plot.fillColor = .white.withAlphaComponent(0.001); plot.strokeColor = .clear
        plot.position = gardenPlots[index]
        plot.name = "plot_\(index)"; plot.zPosition = 3
        addChild(plot)
        switch garden.plots[index] {
        case .planted, .watered:
            let seed = SKShapeNode(ellipseOf: CGSize(width: 16, height: 10))
            seed.fillColor = .brown; seed.strokeColor = .orange; plot.addChild(seed)
        case .growing:
            let plant = GardenArtwork.plant()
            plant.name = "sprout"; plant.position.y = -20
            plot.addChild(plant)
        case .ready:
            let crop = SKLabelNode(text: ["🥕", "🎃", "🍅", "🥔"][index])
            crop.fontSize = 74; crop.verticalAlignmentMode = .center
            plot.addChild(crop)
            plot.run(.repeatForever(.sequence([.scale(to: 1.04, duration: 1), .scale(to: 1, duration: 1)])))
        case .empty, .harvested: break
        }
    }
    private func updateGardenPrompt() {
        let text: String
        if garden.plots.contains(.planted) { text = language.text("Geef het zaadje water met de gieter.", "Water the seed with the watering can.") }
        else if garden.plots.contains(.watered) || garden.plots.contains(.growing) { text = language.text("Kijk, het plantje groeit langzaam!", "Look, the little plant is growing!") }
        else if garden.plots.contains(.ready) { text = language.text("Sleep de groente naar de mand. Het konijntje lust een wortel.", "Drag the vegetables to the basket. The bunny likes carrots.") }
        else { text = language.text("Sleep een zaadje naar de grond.", "Drag a seed to the soil.") }
        let plots = garden.plots.enumerated().map { index, growth in
            let number = index + 1
            let state: String
            switch growth {
            case .empty: state = language.text("leeg", "empty")
            case .planted: state = language.text("gezaaid", "planted")
            case .watered: state = language.text("water gegeven", "watered")
            case .growing: state = language.text("groeit", "growing")
            case .ready: state = language.text("klaar om te oogsten", "ready to pick")
            case .harvested: state = language.text("geoogst", "harvested")
            }
            return language == .spanish ? "Parcela \(number): \(state)." : language.text("Vak \(number): \(state).", "Plot \(number): \(state).")
        }.joined(separator: " ")
        let seedCount = gardenSeeds.count
        let seeds = language == .spanish ? "\(seedCount) semillas en la bandeja." : language.text("\(seedCount) zaadjes op het schaaltje.", "\(seedCount) seeds on the tray.")
        let bunny: String
        switch rabbitPhase {
        case .arriving: bunny = language.text("Het konijntje komt eraan.", "The bunny is coming.")
        case .waiting: bunny = language.text("Het konijntje zit naast de mand.", "The bunny is sitting by the basket.")
        case .eating: bunny = language.text("Het konijntje smikkelt van de wortel.", "The bunny is munching on the carrot.")
        case .leaving: bunny = language.text("Het konijntje huppelt weg.", "The bunny is hopping away.")
        case nil: bunny = ""
        }
        view?.accessibilityLabel = "\(Activity.garden.title(in: language)). \(text) \(seeds) \(plots) \(bunny)"
    }
    private var rabbitExitX: CGFloat {
        let unit = min(mapViewport.width / size.width, mapViewport.height / size.height)
        let visibleWidth = unit > 0 ? mapViewport.width / unit : size.width
        return size.width / 2 + max(size.width, visibleWidth) / 2 + 80
    }

    private func drawBasketCarrot() {
        childNode(withName: "gardenCarrot")?.removeFromParent()
        guard basketCarrots > 0 else { return }
        let carrot = SKLabelNode(text: "🥕")
        carrot.fontSize = 36
        carrot.name = "gardenCarrot"; carrot.verticalAlignmentMode = .center
        carrot.position = CGPoint(x: 710, y: 135); carrot.zPosition = 6
        addChild(carrot)
    }

    private func addGardenRabbitIfNeeded() {
        guard rabbitPhase == nil, basketCarrots > 0 || garden.plots[0] == .growing || garden.plots[0] == .ready else { return }
        let rabbit = SKSpriteNode(imageNamed: "East-RabbitCrouch")
        rabbit.name = "gardenRabbit"
        rabbit.size = CGSize(width: 112, height: 109)
        rabbit.position = CGPoint(x: rabbitExitX, y: rabbitPlace.y)
        rabbit.zPosition = 4
        rabbit.xScale = -1
        rabbitPhase = .arriving
        addChild(rabbit)
        rabbit.run(.sequence([gardenRabbitHops(from: rabbit.position.x, to: rabbitPlace.x),
                              .run { [weak self] in
            self?.rabbitPhase = .waiting
            self?.updateGardenPrompt()
        }]))
    }

    private func gardenRabbitHops(from start: CGFloat, to destination: CGFloat) -> SKAction {
        let ground = rabbitPlace.y
        if UIAccessibility.isReduceMotionEnabled {
            return .move(to: CGPoint(x: destination, y: ground), duration: 0)
        }
        let steps = max(1, Int(ceil(abs(destination - start) / 104)))
        let stride = (destination - start) / CGFloat(steps)
        let frames = ["Takeoff", "Glide", "Land", "Crouch"].map { SKTexture(imageNamed: "East-Rabbit" + $0) }
        return .sequence((0..<steps).map { index in
            let x = start + CGFloat(index) * stride
            let rise = SKAction.move(to: CGPoint(x: x + stride * 0.5, y: ground + 21), duration: 0.13)
            let fall = SKAction.move(to: CGPoint(x: x + stride, y: ground), duration: 0.13)
            rise.timingMode = .easeOut
            fall.timingMode = .easeIn
            return .group([.sequence([rise, fall, .wait(forDuration: 0.10)]),
                           .animate(with: frames, timePerFrame: 0.09)])
        })
    }

    private func feedGardenRabbit() {
        guard let rabbit = childNode(withName: "gardenRabbit") as? SKSpriteNode else { return }
        rabbitPhase = .eating
        AudioManager.shared.setRabbitEating(true)
        let face = rabbit
        let meal = SKNode()
        meal.position = CGPoint(x: 45, y: 14); meal.zPosition = 8
        face.addChild(meal)
        let carrot = SKNode()
        let outline = CGMutablePath()
        outline.move(to: .zero)
        outline.addLine(to: CGPoint(x: 32, y: -8))
        outline.addQuadCurve(to: CGPoint(x: 32, y: 8), control: CGPoint(x: 39, y: 0))
        outline.closeSubpath()
        let vegetable = SKShapeNode(path: outline)
        vegetable.fillColor = .systemOrange; vegetable.strokeColor = .brown; vegetable.lineWidth = 1
        carrot.addChild(vegetable)
        for angle: CGFloat in [-0.5, 0, 0.5] {
            let leaf = SKShapeNode(ellipseOf: CGSize(width: 15, height: 4))
            leaf.position = CGPoint(x: 40, y: 0); leaf.zRotation = angle
            leaf.fillColor = .systemGreen; leaf.strokeColor = .clear
            carrot.addChild(leaf)
        }
        carrot.zRotation = -0.65
        meal.addChild(carrot)
        let mouth = SKShapeNode(ellipseOf: CGSize(width: 10, height: 5))
        mouth.fillColor = SKColor(red: 0.28, green: 0.12, blue: 0.08, alpha: 1)
        mouth.strokeColor = .clear; mouth.zPosition = 2
        meal.addChild(mouth)
        for x: CGFloat in [12, 22] {
            let paw = SKShapeNode(ellipseOf: CGSize(width: 10, height: 8))
            paw.position = CGPoint(x: x, y: -13); paw.zPosition = 3
            paw.fillColor = SKColor(red: 0.91, green: 0.78, blue: 0.65, alpha: 1)
            paw.strokeColor = .brown; paw.lineWidth = 1
            meal.addChild(paw)
        }
        mouth.run(.repeat(.sequence([.scaleY(to: 0.3, duration: 0.12),
                                     .scaleY(to: 1, duration: 0.14), .wait(forDuration: 0.18)]), count: 6))
        face.run(.repeat(.sequence([.scaleY(to: 0.98, duration: 0.12),
                                    .scaleY(to: 1, duration: 0.14), .wait(forDuration: 0.18)]), count: 6))
        var bites: [SKAction] = []
        for bite in 1...6 {
            bites.append(.wait(forDuration: 0.26))
            bites.append(.scale(to: CGFloat(6 - bite) / 6, duration: 0.18))
        }
        carrot.run(.sequence(bites))
        rabbit.run(.sequence([.wait(forDuration: 3.05), .run { [weak self, weak rabbit, weak meal, weak face] in
            meal?.removeFromParent()
            face?.yScale = 1
            guard let self, let rabbit else { return }
            self.rabbitPhase = .leaving
            AudioManager.shared.setRabbitEating(false)
            self.updateGardenPrompt()
            rabbit.run(.sequence([.wait(forDuration: 1), .run { [weak rabbit] in rabbit?.xScale = 1 },
                                  self.gardenRabbitHops(from: self.rabbitPlace.x, to: self.rabbitExitX),
                                  .run { [weak self, weak rabbit] in
                rabbit?.removeFromParent()
                guard let self else { return }
                self.rabbitPhase = nil
                self.addGardenRabbitIfNeeded()
                self.updateGardenPrompt()
            }]))
        }]), withKey: "nibble")
        updateGardenPrompt()
    }

    private func addOrchardFlowersAndBee() {
        let flowers = [CGPoint(x: 130, y: 170), CGPoint(x: 250, y: 148),
                       CGPoint(x: 790, y: 155), CGPoint(x: 935, y: 175)]
        let outline = SKColor(red: 0.30, green: 0.24, blue: 0.12, alpha: 1)
        for (index, point) in flowers.enumerated() {
            let flower = SKNode()
            flower.name = "ambientOrchardFlower"
            flower.position = point
            flower.zPosition = -1
            let stem = SKShapeNode(rectOf: CGSize(width: 3, height: 29), cornerRadius: 1)
            stem.position.y = -20
            stem.fillColor = SKColor(red: 0.25, green: 0.48, blue: 0.16, alpha: 1)
            stem.strokeColor = outline
            flower.addChild(stem)
            for side: CGFloat in [-1, 1] {
                let leaf = SKShapeNode(ellipseOf: CGSize(width: 15, height: 6))
                leaf.position = CGPoint(x: side * 7, y: -22)
                leaf.zRotation = side * 0.45
                leaf.fillColor = stem.fillColor
                leaf.strokeColor = outline
                flower.addChild(leaf)
            }
            for petalIndex in 0..<6 {
                let angle = CGFloat(petalIndex) * .pi / 3
                let petal = SKShapeNode(ellipseOf: CGSize(width: 11, height: 15))
                petal.position = CGPoint(x: cos(angle) * 9, y: sin(angle) * 9)
                petal.zRotation = angle - .pi / 2
                petal.fillColor = index.isMultiple(of: 2)
                    ? SKColor(red: 1, green: 0.80, blue: 0.27, alpha: 1)
                    : SKColor(red: 1, green: 0.68, blue: 0.76, alpha: 1)
                petal.strokeColor = outline
                petal.lineWidth = 1.2
                flower.addChild(petal)
            }
            let center = SKShapeNode(circleOfRadius: 5)
            center.fillColor = .systemOrange
            center.strokeColor = outline
            flower.addChild(center)
            addChild(flower)
            flower.run(.repeatForever(.sequence([
                .rotate(toAngle: 0.06, duration: 1.4 + Double(index) * 0.2),
                .rotate(toAngle: -0.06, duration: 1.4 + Double(index) * 0.2)
            ])))
        }
        addFlowerVisitorBee(perches: flowers.map { CGPoint(x: $0.x, y: $0.y + 11) }, lift: 42)
    }

    private func addFlowerBee(at flowers: [CGPoint]) {
        for (index, point) in flowers.enumerated() {
            let flower = SKSpriteNode(imageNamed: "East-LandingFlower")
            flower.position = point
            flower.size = CGSize(width: 44, height: 49)
            flower.zPosition = 1
            flower.zRotation = (index == 1 ? -0.12 : 0.08)
            addChild(flower)
        }
        addFlowerVisitorBee(perches: flowers.map { CGPoint(x: $0.x, y: $0.y + 36) }, lift: 36)
    }

    private func addFlowerVisitorBee(perches: [CGPoint], lift: CGFloat) {
        let bee = SKNode()
        bee.zPosition = 3
        let body = SKSpriteNode(imageNamed: "East-BeeResting")
        body.size = CGSize(width: 39, height: 35)
        bee.addChild(body)
        addWingedInsect(bee, perches: perches, lift: lift, wingTexture: SKTexture(imageNamed: "East-BeeWing"))
    }

    private func addFieldButterfly() {
        let butterfly = SKNode()
        butterfly.name = "ambientButterfly"
        butterfly.position = CGPoint(x: 220, y: 380); butterfly.zPosition = 5
        let wings = SKNode()
        butterfly.addChild(wings)
        for side: CGFloat in [-1, 1] {
            for (y, width, height): (CGFloat, CGFloat, CGFloat) in [(7, 20, 26), (-9, 15, 18)] {
                let wing = SKShapeNode(ellipseOf: CGSize(width: width, height: height))
                wing.position = CGPoint(x: side * 10, y: y)
                wing.zRotation = side * -0.3
                wing.fillColor = y > 0 ? .systemPurple : .systemPink
                wing.strokeColor = .darkGray; wing.lineWidth = 1.5
                wings.addChild(wing)
                let spot = SKShapeNode(circleOfRadius: 3)
                spot.fillColor = .systemYellow; spot.strokeColor = .clear
                wing.addChild(spot)
            }
        }
        let body = SKShapeNode(ellipseOf: CGSize(width: 5, height: 25))
        body.fillColor = .darkGray; body.strokeColor = .clear
        butterfly.addChild(body)
        wings.run(.repeatForever(.sequence([.scaleX(to: 0.3, duration: 0.14),
                                            .scaleX(to: 1, duration: 0.18)])))
        addChild(butterfly)
        scheduleAmbientFlight(butterfly, destinations: [CGPoint(x: 140, y: 370),
            CGPoint(x: 330, y: 450), CGPoint(x: 530, y: 350),
            CGPoint(x: 720, y: 420), CGPoint(x: 940, y: 480)], isBird: false)
    }

    private func scheduleAmbientFlight(_ flyer: SKNode, destinations: [CGPoint], isBird: Bool, initialPause: TimeInterval? = nil) {
        guard flyer.parent === self, activity == .garden || activity == .tractor || activity == .apples else { return }
        let start = flyer.position
        let outside = start.x < 0 || start.x > size.width
        let leave = activity != .apples && !outside && Int.random(in: 0..<(isBird ? 5 : 9)) == 0
        let candidates = destinations.filter { hypot($0.x - start.x, $0.y - start.y) > 55 }
        let target: CGPoint
        if leave {
            target = CGPoint(x: Bool.random() ? -90 : size.width + 90,
                             y: CGFloat.random(in: 380...530))
        } else {
            target = candidates.randomElement() ?? destinations[0]
        }
        let path = CGMutablePath()
        path.move(to: start)
        path.addCurve(to: target,
            control1: CGPoint(x: start.x + (target.x - start.x) * 0.3,
                              y: min(540, start.y + CGFloat.random(in: 30...100))),
            control2: CGPoint(x: start.x + (target.x - start.x) * 0.7,
                              y: min(540, target.y + CGFloat.random(in: 15...90))))
        let duration = max(1.2, hypot(target.x - start.x, target.y - start.y)
                           / CGFloat.random(in: isBird ? 120...190 : 45...75))
        let pause: Double
        if outside { pause = Double.random(in: 6...10) }
        else if activity == .apples { pause = Double.random(in: isBird ? 8...15 : 0.5...1.5) }
        else if isBird { pause = Double.random(in: 7...12) }
        else { pause = Double.random(in: 3...6) }
        flyer.run(.sequence([
            .wait(forDuration: initialPause ?? pause),
            .run { [weak flyer] in
                guard let flyer else { return }
                flyer.xScale = target.x < start.x ? 1 : -1
                flyer.childNode(withName: "flightWing")?.run(.repeatForever(.sequence([
                    .rotate(toAngle: 0.9, duration: 0.12), .rotate(toAngle: -0.6, duration: 0.12)
                ])), withKey: "flap")
            },
            .follow(path, asOffset: false, orientToPath: false, duration: duration),
            .run { [weak self, weak flyer] in
                guard let self, let flyer else { return }
                let wing = flyer.childNode(withName: "flightWing")
                wing?.removeAction(forKey: "flap")
                wing?.zRotation = 0
                // Choose a fresh destination and timing after every landing.
                self.scheduleAmbientFlight(flyer, destinations: destinations, isBird: isBird)
            }
        ]), withKey: "gardenFlight")
    }

    private func waterPlot(_ index: Int) {
        _ = garden.advance(index)
        AudioManager.shared.play([.recording("watering")])
        updateGardenPrompt()
        childNode(withName: "watering")?.isHidden = true
        let can = GardenArtwork.wateringCan()
        can.position = CGPoint(x: gardenPlots[index].x + 65, y: gardenPlots[index].y + 125)
        can.zRotation = 0.35; can.zPosition = 8
        addChild(can)
        let drops = makeWaterDrops(at: CGPoint(x: gardenPlots[index].x - 10, y: gardenPlots[index].y + 125),
                                   duration: 2.2)
        run(.sequence([.wait(forDuration: 2.2), .run { [weak self, weak can, weak drops] in
            can?.removeFromParent(); drops?.removeFromParent()
            guard let self else { return }
            self.childNode(withName: "watering")?.isHidden = false
            self.growPlant(index)
        }]), withKey: "waterPlot_\(index)")
    }
    @discardableResult private func makeWaterDrops(at position: CGPoint, duration: TimeInterval, fallDistance: CGFloat = 125) -> SKNode {
        let drops = SKNode()
        drops.position = position
        drops.zPosition = 7
        addChild(drops)
        for i in 0..<Int((duration - 0.6) / 0.055) {
            let drop = SKShapeNode(ellipseOf: CGSize(width: 5, height: 12))
            drop.fillColor = .cyan; drop.strokeColor = .systemBlue
            drop.position.x = CGFloat(i % 5) * 9 - 18
            drop.alpha = 0
            drops.addChild(drop)
            drop.run(.sequence([.wait(forDuration: Double(i) * 0.055), .fadeIn(withDuration: 0.05),
                .group([.moveBy(x: -8, y: -fallDistance, duration: 0.55), .fadeOut(withDuration: 0.55)]),
                .removeFromParent()]))
        }
        return drops
    }

    private func growPlant(_ index: Int) {
        guard garden.plots[index] == .watered || garden.plots[index] == .growing else { return }
        AudioManager.shared.play([.recording("growth")])
        if garden.plots[index] == .watered { _ = garden.advance(index) }
        if index == 0 { addGardenRabbitIfNeeded() }
        drawGardenPlot(index)
        let plant = childNode(withName: "plot_\(index)/sprout")
        plant?.setScale(0.12)
        let growth = SKAction.scale(to: 1.15, duration: 7)
        growth.timingMode = .easeInEaseOut
        plant?.run(growth)
        updateGardenPrompt()
        run(.sequence([.wait(forDuration: 7), .run { [weak self] in
            guard let self, self.activity == .garden, self.garden.plots[index] == .growing else { return }
            _ = self.garden.advance(index)
            self.drawGardenPlot(index)
            self.updateGardenPrompt()
            self.scheduleGardenHarvestPrompt()
        }]), withKey: "growPlot_\(index)")
    }
    private func scheduleGardenHarvestPrompt() {
        guard action(forKey: "gardenHarvestPrompt") == nil else { return }
        run(.sequence([.wait(forDuration: 1), .run { [weak self] in
            guard let self, self.activity == .garden,
                  let line = self.gardenVoicePrompts.afterGrowth(hasRipeCrop: self.garden.plots.contains(.ready)) else { return }
            AudioManager.shared.enqueue([.voice(line)])
        }]), withKey: "gardenHarvestPrompt")
    }

    private func careToolButton(_ tool: CareTool, at point: CGPoint) {
        let root = SKShapeNode(rectOf: CGSize(width: 150, height: 78), cornerRadius: 26)
        root.fillColor = .white.withAlphaComponent(0.001)
        root.strokeColor = .clear
        root.position = point; root.name = tool.rawValue; root.zPosition = 4
        addChild(root)
        let art = SKNode()
        root.addChild(art)
        func polygon(_ points: [CGPoint], color: SKColor, outline: SKColor = .clear) {
            let path = CGMutablePath()
            path.addLines(between: points); path.closeSubpath()
            let node = SKShapeNode(path: path)
            node.fillColor = color; node.strokeColor = outline; node.lineWidth = 2
            art.addChild(node)
        }
        func ellipse(_ size: CGSize, at point: CGPoint, color: SKColor, outline: SKColor = .clear) -> SKShapeNode {
            let node = SKShapeNode(ellipseOf: size)
            node.position = point; node.fillColor = color; node.strokeColor = outline; node.lineWidth = 2
            art.addChild(node)
            return node
        }
        switch tool {
        case .sponge:
            // Three faces give the thick, porous yellow sponge its illustrated depth.
            polygon([CGPoint(x: -50, y: 12), CGPoint(x: -7, y: -10), CGPoint(x: 56, y: 24),
                     CGPoint(x: 14, y: 44)], color: SKColor(red: 1, green: 0.89, blue: 0.25, alpha: 1))
            polygon([CGPoint(x: -50, y: 12), CGPoint(x: -7, y: -10), CGPoint(x: -7, y: -39),
                     CGPoint(x: -50, y: -17)], color: .systemYellow)
            polygon([CGPoint(x: -7, y: -10), CGPoint(x: 56, y: 24), CGPoint(x: 56, y: -7),
                     CGPoint(x: -7, y: -39)], color: SKColor(red: 0.96, green: 0.78, blue: 0.07, alpha: 1))
            for (x, y, radius): (CGFloat, CGFloat, CGFloat) in [(-27, 12, 4), (-5, 18, 5),
                (18, 26, 3), (32, 17, 4), (-35, -13, 4), (-17, -24, 3),
                (8, -19, 4), (28, -9, 3), (43, 2, 4)] {
                _ = ellipse(CGSize(width: radius * 2, height: radius * 2), at: CGPoint(x: x, y: y),
                            color: SKColor(red: 0.91, green: 0.66, blue: 0.06, alpha: 0.65))
            }
            for (x, y, radius): (CGFloat, CGFloat, CGFloat) in [(-53, -19, 12), (-62, -5, 8),
                (-49, 32, 6), (49, -18, 12), (61, 0, 8), (60, 37, 5)] {
                let bubble = ellipse(CGSize(width: radius * 2, height: radius * 2),
                                     at: CGPoint(x: x, y: y), color: .systemCyan.withAlphaComponent(0.65))
                let shine = SKShapeNode(circleOfRadius: radius * 0.25)
                shine.position = CGPoint(x: -radius * 0.3, y: radius * 0.3)
                shine.fillColor = .white.withAlphaComponent(0.8); shine.strokeColor = .clear
                bubble.addChild(shine)
            }
        case .brush:
            let handle = SKShapeNode(rectOf: CGSize(width: 58, height: 24), cornerRadius: 12)
            handle.position = CGPoint(x: 39, y: 9)
            handle.fillColor = SKColor(red: 0.72, green: 0.43, blue: 0.20, alpha: 1)
            handle.strokeColor = .black; handle.lineWidth = 2; art.addChild(handle)
            for x in stride(from: -49, through: 7, by: 7) {
                let bristle = SKShapeNode(rectOf: CGSize(width: 5, height: 21), cornerRadius: 2)
                bristle.position = CGPoint(x: x, y: -14)
                bristle.fillColor = .darkGray; bristle.strokeColor = .black
                art.addChild(bristle)
            }
            let head = SKShapeNode(rectOf: CGSize(width: 85, height: 34), cornerRadius: 17)
            head.position = CGPoint(x: -20, y: 11)
            head.fillColor = SKColor(red: 0.05, green: 0.65, blue: 0.85, alpha: 1)
            head.strokeColor = .black; head.lineWidth = 2; art.addChild(head)
            let highlight = SKShapeNode(rectOf: CGSize(width: 54, height: 4), cornerRadius: 2)
            highlight.position = CGPoint(x: -20, y: 20)
            highlight.fillColor = .white.withAlphaComponent(0.65); highlight.strokeColor = .clear
            art.addChild(highlight)
            art.zRotation = -0.3
        case .shower:
            let gray = SKColor(red: 0.53, green: 0.59, blue: 0.61, alpha: 1)
            polygon([CGPoint(x: -17, y: 36), CGPoint(x: 4, y: 39), CGPoint(x: 23, y: 17),
                     CGPoint(x: 50, y: -24), CGPoint(x: 36, y: -32), CGPoint(x: 6, y: 8),
                     CGPoint(x: -12, y: 12)], color: gray, outline: .black)
            polygon([CGPoint(x: 39, y: -29), CGPoint(x: 47, y: -25), CGPoint(x: 57, y: -42),
                     CGPoint(x: 50, y: -46)], color: .gray, outline: .black)
            let head = ellipse(CGSize(width: 38, height: 63), at: CGPoint(x: -21, y: 18),
                               color: .lightGray, outline: .black)
            head.zRotation = 0.65
            for (x, y) in [(-8, 14), (7, 14), (-8, 0), (7, 0), (-8, -14), (7, -14)] {
                let hole = SKShapeNode(circleOfRadius: 2)
                hole.position = CGPoint(x: x, y: y); hole.fillColor = .black; hole.strokeColor = .clear
                head.addChild(hole)
            }
            for (x, y) in [(-46, 3), (-53, -14), (-38, -25), (-23, -34), (-61, -32)] {
                let drop = ellipse(CGSize(width: 4, height: 13), at: CGPoint(x: x, y: y), color: .systemCyan)
                drop.zRotation = -0.6
            }
        }
        // Name every child so dragging always selects the complete tool button.
        func identify(_ node: SKNode) {
            node.name = tool.rawValue
            node.children.forEach(identify)
        }
        identify(root)
    }
    private func showCareEffect(at point: CGPoint) {
        guard CGRect(x: 375, y: 220, width: 280, height: 230).contains(point) else { return }
        let layer: SKNode
        if let existing = childNode(withName: "ambientCareEffects") { layer = existing }
        else {
            layer = SKNode(); layer.name = "ambientCareEffects"; layer.zPosition = 5
            addChild(layer)
        }
        guard layer.children.count < 160 else { return }
        switch careTool {
        case .sponge:
            for _ in 0..<3 {
                let bubble = SKShapeNode(circleOfRadius: CGFloat.random(in: 5...12))
                bubble.position = CGPoint(x: point.x + CGFloat.random(in: -18...18), y: point.y + CGFloat.random(in: -12...12))
                bubble.fillColor = .white.withAlphaComponent(0.88)
                bubble.strokeColor = SKColor(red: 0.66, green: 0.87, blue: 0.95, alpha: 1)
                bubble.lineWidth = 1.5
                layer.addChild(bubble)
                bubble.run(.sequence([.scale(to: 1.2, duration: 0.2), .wait(forDuration: 0.8),
                                      .group([.fadeOut(withDuration: 0.6), .moveBy(x: 0, y: 8, duration: 0.6)]), .removeFromParent()]))
            }
        case .shower:
            for offset in [-18, -6, 6] {
                let path = CGMutablePath()
                path.move(to: .zero); path.addLine(to: CGPoint(x: -4, y: -42))
                let stream = SKShapeNode(path: path)
                stream.position = CGPoint(x: point.x + CGFloat(offset), y: point.y + 16)
                stream.strokeColor = .systemCyan.withAlphaComponent(0.85); stream.lineWidth = 3
                layer.addChild(stream)
                stream.run(.sequence([.group([.moveBy(x: -5, y: -30, duration: 0.35),
                                              .fadeOut(withDuration: 0.35)]), .removeFromParent()]))
            }
        case .brush:
            let path = CGMutablePath()
            let points: [CGPoint] = [CGPoint(x: 0, y: 14), CGPoint(x: 3, y: 3), CGPoint(x: 11, y: 0),
                CGPoint(x: 3, y: -3), CGPoint(x: 0, y: -14), CGPoint(x: -3, y: -3),
                CGPoint(x: -11, y: 0), CGPoint(x: -3, y: 3)]
            path.addLines(between: points); path.closeSubpath()
            let sparkle = SKShapeNode(path: path)
            sparkle.position = CGPoint(x: point.x + CGFloat.random(in: -20...20), y: point.y + CGFloat.random(in: -15...20))
            sparkle.fillColor = .white; sparkle.strokeColor = .systemYellow; sparkle.lineWidth = 2
            sparkle.setScale(0.35)
            layer.addChild(sparkle)
            sparkle.run(.sequence([.scale(to: 1, duration: 0.15),
                .group([.fadeOut(withDuration: 0.5), .rotate(byAngle: 0.6, duration: 0.5)]), .removeFromParent()]))
        }
    }
    private func updateCareAccessibility() {
        let dirtCount = care.dirty.count
        view?.accessibilityLabel = "\(Activity.care.title(in: language)). \(animal.name(in: language)). "
            + careTool.instruction(in: language)
            + (language == .spanish ? " Quedan \(dirtCount) manchas." : language.text(" Nog \(dirtCount) vuile plekjes.", " \(dirtCount) dirty spots left."))
    }
    private func playCareSound(at point: CGPoint) {
        guard careTool != .shower, careSoundRemaining <= 0, hypot(point.x - barnAnimalPoint.x, point.y - barnAnimalPoint.y) < 180 else { return }
        AudioManager.shared.play([.recording("care-" + careTool.rawValue)])
        careSoundRemaining = 0.65
    }
    private func cleanAnimal(with name: String?, from start: CGPoint, to end: CGPoint) {
        guard phase == .playing, name == careTool.rawValue else { return }
        playCareSound(at: end)
        let steps = max(1, min(16, Int(hypot(end.x - start.x, end.y - start.y) / 18)))
        for step in 1...steps {
            let progress = CGFloat(step) / CGFloat(steps)
            showCareEffect(at: CGPoint(x: start.x + (end.x - start.x) * progress,
                                      y: start.y + (end.y - start.y) * progress))
        }
        care.clean(from: start, to: end, spots: dirt)
        for i in dirt.indices where !care.dirty.contains(i) {
            childNode(withName: "dirt_\(i)")?.removeFromParent()
        }
        updateCareAccessibility()
        if care.dirty.isEmpty {
            celebrate(at: CGPoint(x: 512, y: 390))
            // Keep the completed task locked while the next care request arrives.
            removeAction(forKey: "celebrationReset")
            run(.sequence([.wait(forDuration: 1.8), .run { [weak self] in
                guard let self else { return }
                self.phase = .playing
                self.nextAnimal()
            }]), withKey: "nextCareRequest")
        }
    }
    private func beginEggRound() {
        guard activity == .eggs else { return }
        eggs.reset()
        eggRoundNumber += 1
        eggFeedback = nil
        phase = .playing
        children.filter { $0.name?.hasPrefix("egg_") == true }.forEach { $0.removeFromParent() }
        for (index, color) in eggs.colors.enumerated() {
            let egg = EggGameArtwork.egg(color: color)
            egg.name = "egg_\(index)"
            egg.position = CGPoint(x: CGFloat(190 + index * 160), y: 345)
            egg.zPosition = 4
            addChild(egg)
        }
        if let counter = childNode(withName: "eggCounter") {
            counter.childNode(withName: "eggSample")?.removeFromParent()
            let sample = EggGameArtwork.egg(color: eggs.targetColor, height: 44)
            sample.name = "eggSample"
            sample.position.x = -44
            sample.zPosition = 1
            counter.addChild(sample)
        }
        updateEggBasket()
        guard let voice = VoiceLine.eggRequest(color: eggs.targetColor, count: eggs.goal) else { return }
        run(.sequence([.wait(forDuration: 1), .run { [weak self] in
            guard let self, self.phase == .playing else { return }
            AudioManager.shared.enqueue([.voice(voice)])
        }]), withKey: "eggPrompt")
    }
    private func updateEggBasket() {
        (childNode(withName: "eggCounter/eggCount") as? SKLabelNode)?.text = "\(eggs.count) / \(eggs.goal)"
        (childNode(withName: "eggTotal/scoreNumber") as? SKLabelNode)?.text = String(eggs.totalCollected)
        if let basket = childNode(withName: "basket") {
            EggGameArtwork.fill(basket, color: eggs.targetColor, count: eggs.count)
        }
        let colors = eggs.colors.map { color in
            language == .spanish ? (color == .white ? "blanco" : "marrón") : language.text(color == .white ? "wit" : "bruin", color.rawValue)
        }.joined(separator: ",")
        let instruction = eggs.instruction(in: language)
        let feedback: String
        switch eggFeedback {
        case .wrongColor:
            feedback = language.text("Oeps, verkeerde kleur ei", "Oops, that egg is the wrong color")
        case .collected(let count):
            let numbers = language.text("één twee drie vier vijf", "one two three four five").split(separator: " ")
            let word = numbers[count - 1].capitalized
            feedback = language == .spanish
                ? "\(word) \(count == 1 ? "huevo" : "huevos") en la cesta"
                : (count == 1
                    ? language.text("\(word) ei in het mandje", "\(word) egg in the basket")
                    : language.text("\(word) eieren in het mandje", "\(word) eggs in the basket"))
        case .finished:
            feedback = language == .spanish ? "¡Has encontrado todos los huevos!" : language.text("Alle \(eggs.targetColor.plural) eieren gevonden!", "You found all the \(eggs.targetColor.rawValue) eggs!")
        case nil:
            feedback = ""
        }
        view?.accessibilityLabel = language == .spanish ? "Ronda \(eggRoundNumber). Nidos: \(colors). \(instruction) \(eggs.count) de \(eggs.goal) huevos en la cesta. Total: \(eggs.totalCollected). \(feedback)" : language.text(
            "Ronde \(eggRoundNumber). Nesten: \(colors). \(instruction) \(eggs.count) van \(eggs.goal) eieren in het mandje. Totaal: \(eggs.totalCollected). \(feedback)",
            "Round \(eggRoundNumber). Nests: \(colors). \(instruction). \(eggs.count) of \(eggs.goal) eggs in the basket. Total: \(eggs.totalCollected). \(feedback)"
        )
    }
    private func collectEgg(_ index: Int, node: SKNode) {
        guard phase == .playing else { return }
        switch eggs.collect(index) {
        case .wrongColor:
            eggFeedback = .wrongColor
            AudioManager.shared.play([.recording("error")])
        case .collected(let count):
            Preferences().eggTotal = eggs.savedTotal
            node.removeFromParent()
            eggFeedback = .collected(count)
            var cues: [AudioCue] = [.recording("success")]
            if let voice = VoiceLine.eggCount(count) { cues.append(.voice(voice)) }
            if !eggs.isSessionComplete { AudioManager.shared.enqueue(cues) }
            childNode(withName: "basket")?.run(.sequence([
                .scale(to: 1.06, duration: 0.12), .scale(to: 1, duration: 0.16)
            ]), withKey: "basketBounce")
            if eggs.isSessionComplete {
                phase = .celebrating
                AudioManager.shared.play([.recording("success"), .voice(.wellDone), .voice(.excellent)]) { [weak self] in
                    guard let self, self.activity == .eggs, self.eggs.isSessionComplete else { return }
                    self.addFallingConfetti()
                    self.run(.sequence([.wait(forDuration: 2.2), .run { [weak self] in self?.showMap() }]),
                             withKey: "gameComplete")
                }
            } else if eggs.isComplete {
                phase = .celebrating
                if eggRoundNumber == 1 || Int.random(in: 0..<4) == 0 {
                    AudioManager.shared.enqueue([.voice(.wellDone)])
                }
                eggFeedback = .finished
                run(.sequence([.wait(forDuration: 2), .run { [weak self] in
                    self?.beginEggRound()
                }]), withKey: "nextEggRound")
            }
        case .ignored: return
        }
        updateEggBasket()
    }
    private func updateMouse(delta: TimeInterval) {
        guard currentBackdrop == .barn else { return }
        if mouseWalk == nil {
            mouseWait -= delta
            guard mouseWait <= 0 else { return }
            let returnLeft = Int.random(in: 0..<100) < 60
            let goingRight = returnLeft || Bool.random()
            let snackX = Bool.random() ? Double.random(in: 220...760) : nil
            let walk = MouseWalk(goingRight: goingRight, returnsToEntry: returnLeft, snackX: snackX)
            mouseWalk = walk
            let walker = SKNode()
            walker.name = "ambientMouse"
            walker.position = CGPoint(x: walk.x, y: 12)
            walker.zPosition = 1.5
            let art = BarnMenuArtwork.mouse()
            art.name = "ambientMouseArt"
            art.xScale = walk.goingRight ? 1 : -1
            walker.addChild(art)
            addChild(walker)
            if let snackX = walk.snackX {
                let snack = SKNode()
                snack.name = "ambientMouseSnack"
                snack.position = CGPoint(x: snackX + (goingRight ? 35 : -35), y: walker.position.y + 4)
                snack.zPosition = 1.4
                for i in 0..<5 {
                    let grain = SKShapeNode(ellipseOf: CGSize(width: 7, height: 4))
                    grain.position = CGPoint(x: i * 4 - 8, y: i % 2 * 3)
                    grain.fillColor = .systemYellow; grain.strokeColor = .brown; grain.lineWidth = 0.8
                    snack.addChild(grain)
                }
                addChild(snack)
            }
        }
        guard var walk = mouseWalk, let walker = childNode(withName: "ambientMouse") else { return }
        walk.advance(delta: delta)
        mouseWalk = walk
        walker.position.x = walk.x
        if let art = walker.childNode(withName: "ambientMouseArt") {
            // Drive the gait by distance travelled, so paws follow the speed.
            let stride = CGFloat(walk.distance / 22 * .pi * 2)
            art.xScale = walk.goingRight ? 1 : -1
            art.position.y = walk.isEating ? -3 + sin(walk.eatingElapsed * 18) * 0.6 : 0.8 * (1 - cos(stride * 2))
            art.zRotation = walk.isEating ? (walk.goingRight ? -0.09 : 0.09) : 0
            if walk.isEating, let snack = childNode(withName: "ambientMouseSnack") {
                let remaining = max(0, 5 - Int(walk.eatingElapsed / 0.5))
                while snack.children.count > remaining { snack.children.last?.removeFromParent() }
            }
            if walk.hasEaten { childNode(withName: "ambientMouseSnack")?.removeFromParent() }
            for (name, x, offset): (String, CGFloat, CGFloat) in [
                ("ambientMouseBackFoot", -12, 0), ("ambientMouseFrontFoot", 13, .pi)
            ] {
                let step = stride + offset
                art.childNode(withName: name)?.position = walk.isEating ? CGPoint(x: x, y: 0)
                    : CGPoint(x: x + sin(step) * 4, y: max(0, cos(step)) * 3)
            }
            art.childNode(withName: "ambientMouseTail")?.zRotation = sin(stride * 0.4) * 0.04
        }
        if walk.isComplete {
            walker.removeFromParent()
            childNode(withName: "ambientMouseSnack")?.removeFromParent()
            mouseWalk = nil
            mouseWait = Double.random(in: 10...20)
        }
    }

    private func scheduleCoopChicken(after delay: TimeInterval) {
        run(.sequence([.wait(forDuration: delay), .run { [weak self] in
            self?.walkCoopChicken()
        }]), withKey: "coopChickenVisit")
    }
    private func walkCoopChicken() {
        guard activity == .eggs, !UIAccessibility.isReduceMotionEnabled else { return }
        let goingRight = Bool.random()
        let chicken = SKNode()
        chicken.name = "coopChicken"
        chicken.position = CGPoint(x: goingRight ? -258 : 1282, y: 94)
        chicken.zPosition = 2
        let frames = ["HenStepA", "HenStepB", "HenLook", "HenPeck"].map { SKTexture(imageNamed: "East-" + $0) }
        let first = frames[0].size()
        let sprite = SKSpriteNode(texture: frames[0], size: CGSize(width: first.width * 0.22, height: first.height * 0.22))
        sprite.anchorPoint = CGPoint(x: 0.5, y: 0)
        sprite.xScale = goingRight ? 1 : -1
        chicken.addChild(sprite)
        addChild(chicken)

        func pose(_ index: Int) -> SKAction {
            let frame = frames[index]
            return .run { [weak sprite] in
                sprite?.texture = frame
                sprite?.size = CGSize(width: frame.size().width * 0.22, height: frame.size().height * 0.22)
            }
        }

        func walk(from start: CGPoint, to destination: CGPoint) -> SKAction {
            let duration = max(0.35, hypot(destination.x - start.x, destination.y - start.y) / 105)
            let count = max(1, Int((duration / 0.20).rounded()))
            let stride = duration / Double(count)
            let steps: [SKAction] = (0..<count).flatMap { index in
                [pose(index % 2), .wait(forDuration: stride)]
            }
            return .sequence([
                .run { [weak sprite] in sprite?.xScale = destination.x > start.x ? 1 : -1 },
                .group([.move(to: destination, duration: duration), .sequence(steps)])
            ])
        }

        let sections: [ClosedRange<CGFloat>] = [168...310, 439...605, 752...875]
        var stops = sections.map { CGPoint(x: .random(in: $0), y: .random(in: 68...113)) }
        if !goingRight { stops.reverse() }
        let returnStop = CGPoint(x: stops[0].x + (goingRight ? 30 : -30), y: 118)
        stops.insert(returnStop, at: 2)
        var actions: [SKAction] = []
        var position = chicken.position
        for stop in stops {
            actions.append(walk(from: position, to: stop))
            actions.append(.sequence([pose(2), .wait(forDuration: .random(in: 0.45...1.1)),
                                      .repeat(.sequence([pose(3), .wait(forDuration: 0.13),
                                                         pose(2), .wait(forDuration: 0.22)]), count: Int.random(in: 2...4))]))
            position = stop
        }
        let exit = CGPoint(x: goingRight ? 1282 : -258, y: 103)
        actions.append(walk(from: position, to: exit))
        actions.append(.removeFromParent())
        chicken.run(.sequence(actions))
        // Revisit after this bird has had enough time to leave the straw.
        scheduleCoopChicken(after: Double.random(in: 31...43))
    }
    private func addGameCritter(for game: Activity) {
        guard !UIAccessibility.isReduceMotionEnabled else { return }
        if game == .feed {
            addBarnLadybug()
            return
        }
        guard game == .garden else { return }
        let frames = ["Reach", "Pull", "Arch", "Extend"].map { SKTexture(imageNamed: "East-BunnyCaterpillar" + $0) }
        let caterpillar = SKSpriteNode(texture: frames[0], size: CGSize(width: 43, height: 25))
        let start = CGPoint(x: 54, y: 190)
        caterpillar.position = start
        caterpillar.zPosition = 1
        addChild(caterpillar)
        let pace: TimeInterval = 7
        let steps = SKAction.repeat(.animate(with: frames, timePerFrame: 0.25), count: 7)
        caterpillar.run(.repeatForever(.sequence([
            .group([.moveBy(x: 126, y: 1, duration: pace), steps]),
            .wait(forDuration: 0.9),
            .scaleX(to: -1, duration: 0),
            .group([.move(to: start, duration: pace), steps]),
            .wait(forDuration: 0.9),
            .scaleX(to: 1, duration: 0)
        ])))
    }

    private func addBarnWeb() {
        let corner = SKNode()
        corner.name = "ambientBarnWeb"
        corner.position = CGPoint(x: 875, y: 593)
        corner.zPosition = 1
        addChild(corner)

        let ribs = [CGPoint(x: -101, y: 0), CGPoint(x: -83, y: -27),
                    CGPoint(x: -61, y: -49), CGPoint(x: -33, y: -61), CGPoint(x: 0, y: -73)]
        let webPath = CGMutablePath()
        for tip in ribs {
            webPath.move(to: .zero)
            webPath.addLine(to: tip)
        }
        for distance in [0.30, 0.55, 0.80] {
            let ring = ribs.map { CGPoint(x: $0.x * distance, y: $0.y * distance) }
            webPath.move(to: ring[0])
            for (start, end) in zip(ring, ring.dropFirst()) {
                webPath.addQuadCurve(to: end,
                    control: CGPoint(x: (start.x + end.x) * 0.43, y: (start.y + end.y) * 0.43))
            }
        }
        let silk = SKColor(red: 1, green: 0.95, blue: 0.79, alpha: 0.83)
        let web = SKShapeNode(path: webPath)
        web.strokeColor = silk
        web.lineWidth = 1.6
        corner.addChild(web)

        let thread = SKShapeNode()
        thread.strokeColor = silk
        thread.lineWidth = 1.4
        corner.addChild(thread)
        let spider = SKSpriteNode(imageNamed: "East-Spider")
        spider.size = CGSize(width: 35, height: 27)
        spider.position = CGPoint(x: -1, y: -25)
        corner.addChild(spider)
        guard !UIAccessibility.isReduceMotionEnabled else { return }

        let hang = SKAction.customAction(withDuration: 5.8) { [weak spider, weak thread] _, elapsed in
            let drop = sin(.pi * elapsed / 5.8)
            let sway = sin(elapsed * 4.2) * 14 * drop
            let end = CGPoint(x: sway - 1, y: -25 - 112 * drop)
            spider?.position = end
            spider?.zRotation = -sway / 82
            let path = CGMutablePath()
            path.move(to: .zero)
            path.addLine(to: CGPoint(x: end.x, y: end.y + 6))
            thread?.path = path
        }
        corner.run(.repeatForever(.sequence([.wait(forDuration: 4.8), hang, .wait(forDuration: 6.1)])))
    }

    private func addBarnFly(onRight: Bool = false) {
        let fly = SKNode()
        fly.name = "ambientBarnFly"
        fly.zPosition = 5
        let body = SKShapeNode(ellipseOf: CGSize(width: 9, height: 14))
        body.fillColor = .darkGray
        body.strokeColor = .black
        fly.addChild(body)
        let head = SKShapeNode(ellipseOf: CGSize(width: 8, height: 6))
        head.fillColor = SKColor(red: 0.27, green: 0.17, blue: 0.13, alpha: 1)
        head.strokeColor = .black
        head.position.y = 6
        fly.addChild(head)
        let x = onRight ? size.width - 95 : 95
        addWingedInsect(fly, perches: [
            CGPoint(x: x, y: 380), CGPoint(x: x + (onRight ? -105 : 105), y: 468),
            CGPoint(x: x + (onRight ? 37 : -37), y: 320)
        ], lift: 52)
    }

    private func addBarnLadybug() {
        let bug = SKNode()
        bug.zPosition = 1
        let body = SKSpriteNode(imageNamed: "East-GardenLadybug")
        body.size = CGSize(width: 36, height: 30)
        bug.addChild(body)
        let perches = [CGPoint(x: 54, y: 183), CGPoint(x: 133, y: 237), CGPoint(x: 91, y: 358)]
        addWingedInsect(bug, perches: perches, lift: 37)
    }

    private func addWingedInsect(_ insect: SKNode, perches: [CGPoint], lift: CGFloat,
                                  wingTexture: SKTexture? = nil) {
        insect.position = perches[0]
        addChild(insect)
        guard !UIAccessibility.isReduceMotionEnabled else { return }
        let wings = SKNode()
        wings.zPosition = -1
        wings.position = CGPoint(x: wingTexture == nil ? 0 : -4, y: 3)
        wings.isHidden = true
        insect.addChild(wings)
        for side: CGFloat in [-1, 1] {
            let hinge = SKNode()
            hinge.xScale = side
            wings.addChild(hinge)
            if let wingTexture {
                let wing = SKSpriteNode(texture: wingTexture)
                wing.size = CGSize(width: 21, height: 17)
                wing.anchorPoint = CGPoint(x: 0.83, y: 0.17)
                hinge.addChild(wing)
            } else {
                let wing = SKShapeNode(ellipseOf: CGSize(width: 8, height: 16))
                wing.fillColor = .white.withAlphaComponent(0.72)
                wing.strokeColor = SKColor(white: 0.52, alpha: 0.8)
                wing.lineWidth = 0.8
                wing.position = CGPoint(x: -5, y: 6)
                wing.zRotation = 0.61
                hinge.addChild(wing)
            }
        }

        var route: [SKAction] = []
        for (index, start) in perches.enumerated() {
            let end = perches[(index + 1) % perches.count]
            let dx = end.x - start.x
            let path = CGMutablePath()
            path.move(to: start)
            path.addCurve(to: end, control1: CGPoint(x: start.x + dx * 0.18, y: start.y + lift),
                          control2: CGPoint(x: end.x - dx * 0.22, y: end.y + lift))
            let flight = SKAction.follow(path, asOffset: false, orientToPath: false,
                                         duration: max(0.85, hypot(dx, end.y - start.y) / 96))
            flight.timingMode = .easeInEaseOut
            route += [
                .wait(forDuration: 4, withRange: 0.8),
                .run { [weak insect, weak wings] in
                    insect?.xScale = dx < 0 ? -1 : 1
                    wings?.isHidden = false
                    for hinge in wings?.children ?? [] {
                        hinge.run(.repeatForever(.sequence([
                            .rotate(toAngle: 0.56, duration: 0.052),
                            .rotate(toAngle: -0.62, duration: 0.052)
                        ])), withKey: "flap")
                    }
                },
                flight,
                .run { [weak wings] in
                    wings?.isHidden = true
                    wings?.children.forEach { $0.removeAction(forKey: "flap") }
                }
            ]
        }
        insect.run(.repeatForever(.sequence(route)))
    }

    private func advanceQuiz(at point: CGPoint) {
        let direction: QuizSlideDirection = Bool.random() ? .left : .right
        celebrate(at: point)
        removeAction(forKey: "celebrationReset")
        run(.sequence([.wait(forDuration: 0.60), .run { [weak self] in
            guard let self else { return }
            AudioManager.shared.play([.recording("swipe")])
            let slide = SKAction.moveBy(x: direction.exitOffset(sceneWidth: self.size.width), y: 0, duration: 0.52)
            slide.timingMode = .easeIn
            for animal in self.children where animal.name?.hasPrefix("answer_") == true {
                animal.run(slide)
            }
        }, .wait(forDuration: 0.52), .run { [weak self] in
            self?.start(.sounds, greeting: false, quizDirection: direction)
        }]), withKey: "advanceQuiz")
    }

    private func celebrate(at point: CGPoint) {
        phase = .celebrating
        AudioManager.shared.play([.recording(activity == .feed ? "munch" : "success")])
        let star = label("✨", at: point, size: 90)
        star.run(.sequence([.group([.moveBy(x: 0, y: 70, duration: 0.8), .fadeOut(withDuration: 0.8)]), .removeFromParent()]))
        run(.sequence([.wait(forDuration: 0.9), .run { [weak self] in self?.phase = .playing }]), withKey: "celebrationReset")
    }
    private func hit(_ point: CGPoint) -> SKNode? {
        for node in nodes(at: point) {
            var current: SKNode? = node
            while let candidate = current, candidate !== self {
                if candidate.name == "ambientMouse" { return candidate }
                if let name = candidate.name, name != "head", name != "wheel", name != "barnGameLock",
                   !name.hasPrefix("ambient") { return candidate }
                current = candidate.parent
            }
        }
        return nil
    }
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard activeTouch == nil, let touch = touches.first else { return }
        activeTouch = touch
        requestIdleRemaining = 180
        let point = touch.location(in: self); previous = point
        if currentBackdrop == .map {
            mapTouchOrigin = point
            mapFingerOrigin = touch.location(in: nil)
            mapFingerMoved = false
            return
        }
        activateTouch(at: point)
    }

    private func activateTouch(at point: CGPoint) {
        if activity == .apples, point.y < 530 {
            guard !appleScore.isComplete else { return }
            if let can = childNode(withName: "orchardWateringCan"),
               can.calculateAccumulatedFrame().contains(point) {
                guard !appleHarvest.isWatering else { return }
                can.removeAction(forKey: "returnToOrigin")
                dragging = can
                origin = CGPoint(x: 147, y: 109)
                can.zPosition = 10
            } else if let visitor = childNode(withName: "appleVisitor") as? AppleEatingAnimal,
                      visitor.calculateAccumulatedFrame().contains(point) {
                let cue = AudioCue.recording(visitor.species.rawValue)
                if appleHarvest.isWatering { AudioManager.shared.enqueue([cue]) }
                else { AudioManager.shared.play([cue]) }
            } else {
                steeringAppleBasket = true
                moveAppleBasket(to: point.x)
            }
            return
        }
        if activity == .sounds, let fly = childNode(withName: "ambientBarnFly"),
           hypot(fly.position.x - point.x, fly.position.y - point.y) <= 30 {
            AudioManager.shared.playEffect("fly-buzz")
            return
        }
        guard let node = hit(point), let name = node.name else {

            return
        }
        switch name {
        case "home":
            AudioManager.shared.stopVoice()
            if currentBackdrop == .barn && activity != nil { barn() }
            else { showMap() }
        case "bird":
            let now = ProcessInfo.processInfo.systemUptime
            guard now - lastBirdCall >= 8 else { return }
            lastBirdCall = now
            AudioManager.shared.play([.recording("bird")])
        case "coopChicken":
            AudioManager.shared.enqueue([.recording("chicken")])
        case "ambientMouse": AudioManager.shared.play([.recording("mouse-squeak")])
        case "barn": barn()
        case "nextAnimal": nextAnimal()
        case "drive", "reverse":
            driveDirection = name == "reverse" ? -1 : 1
            driving = !tractor.delivered && !tractorBusy
        case "horn":
            AudioManager.shared.play([.recording("tractor-horn")])
            node.run(.sequence([.scale(to: 0.9, duration: 0.1), .scale(to: 1, duration: 0.15)]))
        default:
            if let item = Activity(rawValue: name) { start(item); return }
            if name.hasPrefix("answer_") {
                guard phase == .playing else { return }
                if quiz.accepts(String(name.dropFirst(7))) { advanceQuiz(at: point) }
                else { AudioManager.shared.play([.recording("error")]) }
            } else if name.hasPrefix("food_") || name.hasPrefix("egg_") || ["sponge", "brush", "shower", "watering", "gardenCarrot"].contains(name) || name.hasPrefix("seed_") || (name.hasPrefix("plot_") && garden.plots[Int(name.dropFirst(5))!] == .ready) {
                if name.hasPrefix("egg_"), phase != .playing { return }
                if activity == .care, let tool = CareTool(rawValue: name) {
                    guard phase == .playing else { return }
                    if tool != careTool {
                        AudioManager.shared.play([.recording("error")])
                        node.run(.sequence([.rotate(byAngle: 0.1, duration: 0.1),
                                            .rotate(toAngle: 0, duration: 0.1)]))
                        return
                    }
                }
                var target = node.parent is SKShapeNode ? node.parent! : node
                if activity == .care || activity == .garden {
                    while let parent = target.parent, parent !== self { target = parent }
                }
                target.removeAction(forKey: "returnToOrigin")
                dragging = target; origin = target.position; target.zPosition = 10
                if name.hasPrefix("egg_"), let index = Int(name.dropFirst(4)) {
                    origin = CGPoint(x: CGFloat(190 + index * 160), y: 345)
                }
            }
        }
    }
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        if let touch = activeTouch, touches.contains(touch), let start = mapFingerOrigin {
            let end = touch.location(in: nil)
            let distance = CGSize(width: end.x - start.x, height: end.y - start.y)
            if hypot(distance.width, distance.height) >= 16 { mapFingerMoved = true }
            return
        }
        if steeringAppleBasket, let touch = activeTouch, touches.contains(touch) {
            moveAppleBasket(to: touch.location(in: self).x)
            return
        }
        guard let touch = activeTouch, touches.contains(touch), let dragging else { return }
        requestIdleRemaining = 180
        let point = touch.location(in: self)
        dragging.position = point
        if activity == .care { cleanAnimal(with: dragging.name, from: previous, to: point) }
        previous = point
    }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = activeTouch, touches.contains(touch) else { return }
        if let start = mapTouchOrigin, let finger = mapFingerOrigin {
            mapTouchOrigin = nil
            mapFingerOrigin = nil
            activeTouch = nil
            let end = touch.location(in: nil)
            let delta = CGSize(width: end.x - finger.x, height: end.y - finger.y)
            if !mapFingerMoved && hypot(delta.width, delta.height) < 16 { activateTouch(at: start) }
            return
        }
        let wasDriving = driving
        requestIdleRemaining = 180
        activeTouch = nil; driving = false; steeringAppleBasket = false
        AudioManager.shared.setTractorSound(nil)
        AudioManager.shared.setShowerRunning(false)
        if activity == .tractor, wasDriving, !tractorBusy {
            handleTractorStop()
            Preferences().tractorProgress = tractor
        }
        guard let node = dragging else { return }
        let point = touch.location(in: self), name = node.name ?? ""
        dragging = nil
        if name == "orchardWateringCan" {
            if !waterAppleTree(with: node, droppedAt: point) {
                node.zPosition = 7
                node.run(.move(to: origin, duration: 0.2), withKey: "returnToOrigin")
            }
            return
        }
        node.zPosition = name == "gardenCarrot" ? 6 : 4
        defer { if node.parent != nil { node.run(.move(to: origin, duration: 0.2), withKey: "returnToOrigin") } }
        if activity == .care { cleanAnimal(with: name, from: previous, to: point) }
        if activity == .feed && name.hasPrefix("food_") && hypot(point.x - barnAnimalPoint.x, point.y - barnAnimalPoint.y) < 145 {
            if let food = Food(rawValue: String(name.dropFirst(5))), FeedingRule.accepts(food, animal: animal) {
                guard phase == .playing, !feedingProgress.isComplete(for: animal) else { return }
                guard feedingProgress.give(food, to: animal) else { return }
                updateFeedCounter()
                if feedingProgress.isComplete(for: animal) {
                    run(.sequence([.wait(forDuration: 1.1), .run { [weak self] in self?.nextAnimal() }]), withKey: "fedAnimal")
                }
                celebrate(at: CGPoint(x: 512, y: 330)); childNode(withName: "animal")?.run(.sequence([.rotate(byAngle: 0.12, duration: 0.15), .rotate(byAngle: -0.24, duration: 0.2), .rotate(toAngle: 0, duration: 0.15)]))
            } else { AudioManager.shared.play([.recording("error")]) }
        }
        if activity == .eggs && name.hasPrefix("egg_") && abs(point.x - 512) < 125 && abs(point.y - 125) < 110,
           let index = Int(name.dropFirst(4)) {
            collectEgg(index, node: node)
        }
        if activity == .garden {
            if (name == "gardenCarrot" || (name == "plot_0" && garden.plots[0] == .ready)),
               hypot(point.x - rabbitPlace.x, point.y - rabbitPlace.y) < 75, rabbitPhase == .waiting {
                if name == "plot_0" {
                    _ = garden.advance(0); _ = garden.advance(0)
                    drawGardenPlot(0)
                } else {
                    basketCarrots -= 1
                }
                node.removeFromParent()
                drawBasketCarrot()
                feedGardenRabbit()
            } else if name.hasPrefix("plot_"), hypot(point.x - 710, point.y - 125) < 120,
               let index = Int(name.dropFirst(5)), garden.plots[index] == .ready {
                _ = garden.advance(index); _ = garden.advance(index)
                node.removeFromParent()
                drawGardenPlot(index)
                AudioManager.shared.play([.recording("success")])
                if index == 0 {
                    basketCarrots += 1
                    drawBasketCarrot()
                } else {
                    let crop = SKLabelNode(text: ["🥕", "🎃", "🍅", "🥔"][index])
                    crop.fontSize = 36
                    crop.position = CGPoint(x: CGFloat.random(in: -35...35), y: -8)
                    childNode(withName: "harvest")?.addChild(crop)
                }
                updateGardenPrompt()
            } else if let index = gardenPlots.firstIndex(where: { abs(point.x - $0.x) < 100 && abs(point.y - $0.y) < 65 }) {
                if name.hasPrefix("seed_"), let slot = Int(name.dropFirst(5)),
                   gardenSeeds.contains(slot), garden.plots[index] == .empty {
                    AudioManager.shared.playEffect("success")
                    gardenSeeds.remove(slot)
                    node.removeFromParent()
                    _ = garden.advance(index)
                    if let line = gardenVoicePrompts.afterPlanting(seedsRemaining: gardenSeeds.count) {
                        AudioManager.shared.enqueue([.voice(line)])
                    }
                    if gardenSeeds.isEmpty {
                        run(.sequence([.wait(forDuration: 0.45), .run { [weak self] in
                            guard let self, self.activity == .garden else { return }
                            self.gardenSeeds = Set(0..<4)
                            self.drawGardenSeeds()
                            self.updateGardenPrompt()
                        }]), withKey: "refillSeeds")
                    }
                    drawGardenPlot(index)
                    updateGardenPrompt()
                } else if name == "watering" && garden.plots[index] == .planted {
                    waterPlot(index)
                }
            }
        }
    }

    func cancelInput() {
        mapFingerOrigin = nil
        mapTouchOrigin = nil
        if activity == .tractor { Preferences().tractorProgress = tractor }
        steeringAppleBasket = false
        if dragging?.name == "orchardWateringCan" { dragging?.zPosition = 7 }
        AudioManager.shared.setTractorSound(nil)
        AudioManager.shared.setShowerRunning(false)
        driving = false; dragging?.position = origin; dragging = nil; activeTouch = nil; lastTime = 0
    }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        if let touch = activeTouch, touches.contains(touch) { cancelInput() }
    }
    override func update(_ currentTime: TimeInterval) {
        let delta = lastTime == 0 ? 0 : min(0.05, currentTime-lastTime); lastTime = currentTime
        updateMouse(delta: delta)
        if activity == .apples { updateApples(delta: delta) }
        if activity == .feed || activity == .care {
            if activeTouch != nil { requestIdleRemaining = 180 }
            else { requestIdleRemaining -= delta }
            if requestIdleRemaining <= 0, phase == .playing {
                AudioManager.shared.play([.voice(activity == .feed ? .feed : careTool.voiceLine)])
                requestIdleRemaining = 180
            }
        }
        let showering = activity == .care && phase == .playing && careTool == .shower && dragging?.name == careTool.rawValue
        AudioManager.shared.setShowerRunning(showering)
        careSoundRemaining = max(0, careSoundRemaining - delta)
        if (activity == .feed || activity == .care), phase == .playing {
            feedingIdleRemaining -= delta
            if feedingIdleRemaining <= 0 {
                AudioManager.shared.playAmbientEffect(animal.sound, volume: 0.55)
                feedingIdleRemaining = 90
            }
        }
        if activity == .care, phase == .playing, let dragging, dragging.name == careTool.rawValue {
            careEffectElapsed += delta
            if careEffectElapsed >= 0.07 {
                careEffectElapsed = 0
                showCareEffect(at: dragging.position)
                playCareSound(at: dragging.position)
            }
        } else { careEffectElapsed = 0 }
        guard activity == .tractor else { return }
        AudioManager.shared.setTractorSound(tractor.returning || (driving && !tractorBusy) ? .driving : .idle)
        if tractor.returning {
            let finished = tractor.advanceReturn(delta: delta * 210)
            updateTractorArtwork(distance: delta * 210)
            if finished {
                tractorBusy = false
                addTractorHay()
                Preferences().tractorProgress = tractor
                updateTractorAccessibility()
            }
        } else if driving && !tractorBusy {
            let distance = delta * 150 * driveDirection
            tractor.move(delta: distance)
            updateTractorArtwork(distance: distance)
        }
    }

    private func addTractorHay() {
        childNode(withName: "hay")?.removeFromParent()
        let hay = TractorArtwork.hayBale()
        hay.name = "hay"; hay.position = CGPoint(x: TractorState.hayPosition, y: tractorRoadY + 22)
        hay.zPosition = 5
        addChild(hay)
    }

    private func updateTractorArtwork(distance: Double) {
        guard let vehicle = childNode(withName: "vehicle") else { return }
        vehicle.position.x = tractor.position
        vehicle.enumerateChildNodes(withName: "//wheel") { wheel, _ in
            let radius = (wheel as? SKShapeNode)?.frame.width ?? 38
            wheel.zRotation -= distance / (radius / 2)
        }
    }

    private func artworkPoint(x: CGFloat, y: CGFloat) -> CGPoint? {
        guard let artwork = childNode(withName: "gameLandscapeBackdrop") as? SKSpriteNode else { return nil }
        return CGPoint(x: artwork.position.x + (x - 0.5) * artwork.size.width,
                       y: artwork.position.y + (y - 0.5) * artwork.size.height)
    }

    private func storedHayPosition(_ slot: Int) -> CGPoint {
        let format = FarmMapFormat(viewport: mapViewport)
        let center = artworkPoint(x: format == .wide ? 0.769 : 0.823,
                                  y: format == .wide ? 0.385 : 0.405) ?? CGPoint(x: 850, y: 250)
        return CGPoint(x: center.x + CGFloat(slot % 5 - 2) * 15,
                       y: center.y + CGFloat(slot / 5) * 13)
    }

    private let storedHayScale: CGFloat = 0.31

    private func storeHay(_ hay: SKNode, slot: Int) {
        hay.name = "storedHay_\(slot)"
        hay.setScale(storedHayScale)
        hay.zPosition = -1
    }

    private func updateTractorAccessibility() {
        view?.accessibilityLabel = language == .spanish ? "Conduce el tractor. Balas de heno en el granero: \(tractor.deliveredCount)." : language.text("Met de tractor. Hooibalen in de schuur: \(tractor.deliveredCount).", "Drive the tractor. Bales in the barn: \(tractor.deliveredCount).")
            + (tractor.loaded ? language.text(" Hooibaal op de aanhanger.", " There is a bale on the trailer.") : "")
    }

    private func handleTractorStop() {
        switch tractor.stop() {
        case .none: break
        case .pickedUp:
            guard let hay = childNode(withName: "hay"),
                  let trailer = childNode(withName: "vehicle/trailer") else { return }
            tractorBusy = true
            let target = trailer.convert(CGPoint(x: 0, y: 35), to: self)
            let path = CGMutablePath()
            path.move(to: hay.position)
            path.addQuadCurve(to: target, control: CGPoint(x: hay.position.x - 60, y: 390))
            hay.run(.sequence([.follow(path, asOffset: false, orientToPath: false, duration: 0.65),
                .run { [weak self, weak hay, weak trailer] in
                    guard let self, let hay, let trailer else { return }
                    hay.removeFromParent(); trailer.addChild(hay)
                    hay.position = CGPoint(x: 0, y: 35)
                    AudioManager.shared.play([.recording("success")])
                    self.tractorBusy = false
                    self.updateTractorAccessibility()
                }]))
        case .delivered:
            guard let hay = childNode(withName: "vehicle/trailer/hay") else { return }
            tractorBusy = true
            let start = hay.convert(CGPoint.zero, to: self)
            hay.removeFromParent(); addChild(hay); hay.position = start
            let slot = tractor.deliveredCount - 1
            let target = storedHayPosition(slot)
            let path = CGMutablePath()
            path.move(to: start)
            path.addQuadCurve(to: target, control: CGPoint(x: 780, y: 470))
            hay.name = "unloadingHay"
            hay.run(.sequence([
                .group([.follow(path, asOffset: false, orientToPath: false, duration: 0.8),
                        .scale(to: storedHayScale, duration: 0.8)]),
                .run { [weak self, weak hay] in
                    guard let self, let hay else { return }
                    self.storeHay(hay, slot: slot)
                    self.updateTractorAccessibility()
                    if self.tractor.isComplete { self.celebrateGameCompletion(confetti: true) }
                    else if slot == 0 { AudioManager.shared.enqueue([.voice(.wellDone)]) }
                }
            ]))
            if !tractor.isComplete { celebrate(at: CGPoint(x: 850, y: 400)) }
            run(.sequence([.wait(forDuration: 1), .run { [weak self] in
                guard let self else { return }
                self.tractor.beginReturn()
                Preferences().tractorProgress = self.tractor
            }]), withKey: "tractorReturn")
        }
    }
}
