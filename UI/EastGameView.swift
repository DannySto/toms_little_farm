import SwiftUI

struct EastGameView: View {
    let game: EastGame
    let language: FarmLanguage
    let back: () -> Void
    @Environment(\.scenePhase) private var phase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var round = 0
    @State private var matchCount = 0
    @State private var rabbitFindCount = 0
    @State private var loadedFence = false
    @State private var sheepProfiles = (0..<3).map { _ in WanderProfile() }
    @State private var duckProfiles = (0..<3).map { _ in WanderProfile() }
    @State private var duckWalkStart: [Date?] = Array(repeating: nil, count: 3)
    @State private var families = AnimalFamilies()
    @State private var parents = Array(0..<3).shuffled()
    @State private var babies = Array(0..<3).shuffled()
    @State private var bunny = BunnyRound()
    @State private var hidingItems = Array(0..<BunnyRound.placeCount).shuffled()
    @State private var rabbitPosition: CGPoint?
    @State private var rabbitFacing: CGFloat = 1
    @State private var rabbitPose = RabbitPose.crouch
    @State private var bunnyWiggle: Double = 0
    @State private var idleStarted = Date()
    @State private var hammerSelected = false
    @State private var hammerDrag: CGPoint?
    private var hoveredNail: Int? { pendingNail == nil ? hammerDrag.flatMap(nearestNail(to:)) : nil }
    @State private var pendingNail: Int?
    private let hammerPoint = CGPoint(x: 910, y: 526)
    @State private var hammerAngle: Double = 0
    @State private var strikingNail = false
    @State private var drivenNails: Set<Int> = []
    @State private var bunnyHint: BunnyHint?
    @State private var gateClosed = false
    @State private var sheepStrides = Array<SheepStride?>(repeating: nil, count: 3)
    @State private var creekReady = false

    private struct SheepStride {
        let started: Date
        let direction: CGFloat
        let period: Double
    }
    @State private var duckPoses = Array(repeating: DuckPose.rest, count: 3)
    @State private var duckDirections = [1.0, 1.0, 1.0]
    @State private var starterStones = DuckCrossing.starterStones()
    @State private var familyExit: CGFloat = 0
    @State private var placements = FarmPlacements()
    @State private var selected: Int?
    @State private var drag: PieceDrag?
    @State private var complete = false
    @State private var celebrating = false
    @State private var hoppingPair: Int?
    @State private var ducks = [0, 1, 2].map { CGPoint(x: 156 - $0 * 47, y: 314 + $0 * 26) }
    @State private var sheep = Self.waitingSheep
    @State private var route: [Int]?
    @State private var feedback: Feedback?

    private struct WanderProfile {
        struct Leg {
            let from: CGFloat
            let to: CGFloat
            let duration: Double
            let pause: Double
        }

        let legs: [Leg]
        let duration: Double
        let travelled: CGFloat
        let startOffset = Double.random(in: 0...6)

        init(pause: ClosedRange<Double> = 0.3...2.6) {
            var points: [CGFloat] = [0]
            for _ in 0..<7 {
                let previous = points[points.count - 1]
                let candidates = [-1.0, -0.52, 0.24, 0.58, 1.0].map { CGFloat($0) }
                points.append(candidates.filter { abs($0 - previous) >= 0.4 }.randomElement() ?? 0)
            }
            points.append(0)
            legs = zip(points, points.dropFirst()).map { from, to in
                Leg(from: from, to: to, duration: Double.random(in: 1.0...2.2) * max(0.65, abs(to - from)),
                    pause: .random(in: pause))
            }
            duration = legs.reduce(0) { $0 + $1.duration + $1.pause }
            travelled = legs.reduce(0) { $0 + abs($1.to - $1.from) }
        }

        func gait(at clock: TimeInterval, distance: CGFloat)
            -> (offset: CGFloat, facing: CGFloat, travel: CGFloat, resting: Bool) {
            let elapsed = max(0, clock) + startOffset
            var time = elapsed.truncatingRemainder(dividingBy: duration)
            var travel = floor(elapsed / duration) * travelled
            for leg in legs {
                let stride = abs(leg.to - leg.from)
                if time < leg.duration + leg.pause {
                    let progress = min(1, time / leg.duration)
                    let eased = progress * progress * (3 - 2 * progress)
                    return ((leg.from + (leg.to - leg.from) * eased) * distance,
                            leg.to > leg.from ? 1 : -1, (travel + stride * eased) * distance,
                            progress >= 1)
                }
                travel += stride
                time -= leg.duration + leg.pause
            }
            return (0, 1, travel * distance, true)
        }
    }

    private enum RabbitPose: String {
        case crouch = "RabbitCrouch"
        case takeoff = "RabbitTakeoff"
        case glide = "RabbitGlide"
        case land = "RabbitLand"
    }

    private enum DuckPose: String {
        case rest = "Duckling"
        case plant = "DuckWalkPlant"
        case passA = "DuckWalkPassA"
        case push = "DuckWalkPush"
        case passB = "DuckWalkPassB"
        case jump = "DuckJump"
        case land = "DuckLand"

        static let walkCycle: [Self] = [.plant, .passA, .push, .passB]
    }

    private enum BunnyHint { case ears }

    private struct PieceDrag {
        let piece: Int
        let translation: CGSize
    }

    private enum Feedback: String {
        var spanishText: String {
            switch self {
            case .tryAgain: "¡Prueba en otro sitio!"
            case .found: "¡Has encontrado al conejito!"
            case .success: "¡Bien hecho!"
            }
        }
        case tryAgain = "try-again"
        case found, success

        func text(_ english: Bool) -> String {
            switch self {
            case .tryAgain: english ? "Try another spot!" : "Probeer een andere plek!"
            case .found: english ? "You found the bunny!" : "Je hebt het konijn gevonden!"
            case .success: english ? "Well done!" : "Goed gedaan!"
            }
        }
    }

    // Spanish feedback uses the same state transitions as the existing languages.

    private static let waitingSheep = [CGPoint(x: 74, y: 404), CGPoint(x: 92, y: 490), CGPoint(x: 73, y: 572)]
    private let animalSounds = ["chicken", "cow", "sheep", "pig", "goat", "dog", "cat", "horse", "donkey", "goose", "bird"]
    private let fencePlanks = FenceProgress.plankCount
    private let bankSlot = DuckCrossing.places.upperBound
    private var english: Bool { language == .english }
    private var animation: Animation { .easeInOut(duration: reduceMotion ? 0 : 0.24) }
    private var locked: Bool { complete || celebrating || (game == .families && families.isComplete) }

    var body: some View {
        FarmBoard(clipsContent: game == .families) { unit in
            FarmCritterView(game: game, unit: unit)
            switch game {
            case .families: familyBoard(unit).offset(x: familyExit * unit)
            case .bunny: bunnyBoard(unit)
            case .fence: fenceBoard(unit)
            case .ducklings: duckBoard(unit)
            }
            header(unit)
        }
        .opacity(game != .ducklings || creekReady ? 1 : 0)
        .allowsHitTesting(game != .ducklings || creekReady)
        .overlay {
            if (game == .ducklings && creekReady) || game == .fence {
                FarmGameBirdView(game: game, paused: reduceMotion || phase != .active)
            }
        }
        .coordinateSpace(name: "eastPlayBoard")
        .background {
            Group {
                if game == .ducklings {
                    FarmScenery(base: sceneryName)
                        .overlay {
                            if creekReady { FlowingCreekView(paused: reduceMotion || phase != .active) }
                        }
                } else {
                    FarmScenery(base: sceneryName, originalArtwork: game == .families ? "FamiliesMeadowTablet" : nil)
                }
            }
            .background(FarmColors.sky)
            .overlay {
                if game == .bunny { BunnySkyClouds() }
                if game == .families || game == .bunny { SceneryFlowerBee(game: game) }
            }
        }
        .ignoresSafeArea()
        .task {
            guard game == .ducklings else { return }
            do {
                try await Task.sleep(for: .milliseconds(120))
                creekReady = true
            } catch { return }
        }
        .onAppear {
            restoreFence()
            if game == .ducklings { AudioManager.shared.setStreamAmbience(true) }
        }
        .task(id: language) {
            do { try await Task.sleep(for: .seconds(1)) } catch { return }
            speakInstruction()
        }
        .task(id: game == .ducklings && phase == .active) {
            guard game == .ducklings, phase == .active else { return }
            do {
                while !Task.isCancelled {
                    try await Task.sleep(for: .seconds(Double.random(in: 8...16)))
                    if !celebrating { AudioManager.shared.playAmbientEffect("chick-peeps", volume: 0.35) }
                }
            } catch { return }
        }
        .task(id: pendingNail) {
            if let pendingNail { await strikeNail(pendingNail) }
        }
        .task(id: hoveredNail) {
            guard let nail = hoveredNail else { return }
            do {
                try await Task.sleep(for: .milliseconds(210))
                requestStrike(nail)
            } catch { return }
        }
        .onChange(of: feedback) { _, value in
            if let value, game == .families {
                AudioManager.shared.enqueue([narration("east-" + value.rawValue, language == .spanish ? value.spanishText : value.text(english))])
            }
        }
        .task(id: celebrating) {
            if celebrating { await celebrate() }
        }
        .task(id: hoppingPair) {
            if hoppingPair != nil {
                do { try await Task.sleep(for: .milliseconds(300)) } catch { return }
                withAnimation(animation) { hoppingPair = nil }
            }
        }
        .task(id: bunny.hidingPlace) {
            if game == .bunny { await runBunnyHints() }
        }
        .onChange(of: phase) { _, value in
            if value != .active {
                drag = nil
                hammerDrag = nil
            }
        }
        .onDisappear {
            if game == .ducklings { AudioManager.shared.setStreamAmbience(false) }
            AudioManager.shared.stopVoice()
            AudioManager.shared.stopEffect()
        }
    }

    private func header(_ unit: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            Button(action: back) {
                Image(systemName: "arrow.left").font(.system(size: 24, weight: .heavy))
                    .frame(width: 54, height: 48)
                    .background(.white, in: Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(language == .spanish ? "Volver al mapa de la granja" : (english ? "Back to farm map" : "Terug naar de boerderijkaart"))
            .accessibilityIdentifier("eastGameBack")
            .accessibilityHint(game.title(in: language) + ". " + game.instruction(in: language))
            .accessibilityValue(feedback.map { language == .spanish ? $0.spanishText : $0.text(english) } ?? "")
            .position(x: 950 * unit, y: 95 * unit)


        }
        .foregroundStyle(FarmColors.ink)
    }

    private var sceneryName: String {
        switch game {
        case .families: "FamiliesMeadow"
        case .bunny: "BunnyMeadow"
        case .fence: "FenceMeadow"
        case .ducklings: "DuckCreek"
        }
    }

    private func sprite(_ name: String, width: CGFloat, height: CGFloat, unit: CGFloat,
                        preserveAspect: Bool = true, alignment: Alignment = .center) -> some View {
        let image = Image("East-" + name).resizable()
        return Group {
            if preserveAspect { image.scaledToFit() } else { image }
        }
        .frame(width: width * unit, height: height * unit, alignment: alignment)
        .shadow(color: .black.opacity(0.24), radius: 3 * unit, y: 4 * unit)
        .accessibilityHidden(true)
    }

    @ViewBuilder private func familyBoard(_ unit: CGFloat) -> some View {
        ForEach(0..<3) { index in
            let parent = parents[index]
            target(index, name: parentName(parent), diameter: 175, unit: unit) {
                sprite(["Hen", "Cow", "Sheep", "Pig", "Goat", "Dog", "Cat", "Horse", "Donkey", "Goose", "Songbird"][parent], width: 158, height: 131, unit: unit)
                    .scaleEffect(hoppingPair == parent ? 1.12 : 1)
            }
        }
        ForEach(families.animals, id: \.self) { baby in
            let matched = families.matched.contains(baby)
            let home = trayPoint(babies.firstIndex(of: baby) ?? 0)
            let parent = targetPoint(parents.firstIndex(of: baby) ?? 0)
            let point = matched ? CGPoint(x: parent.x + 67, y: parent.y + (hoppingPair == baby ? 61 : 78)) : home
            piece(baby, name: babyName(baby), enabled: !matched && !locked, point: point, unit: unit) {
                sprite(["Chick", "Calf", "Lamb", "Piglet", "Kid", "Puppy", "Kitten", "Foal", "DonkeyFoal", "Gosling", "Nestling"][baby], width: 96, height: 80, unit: unit)
            }
        }
    }

    @ViewBuilder private func bunnyBoard(_ unit: CGFloat) -> some View {
        ForEach(0..<BunnyRound.placeCount, id: \.self) { index in
            let point = targetPoint(index)
            let hidingPlace = index == bunny.hidingPlace
            ZStack {
                if hidingPlace && !locked && bunnyHint == .ears {
                    sprite("RabbitEars", width: 59, height: 49, unit: unit)
                        .offset(y: -72 * unit)
                        .transition(.offset(y: 12 * unit).combined(with: .opacity))
                }
                Button { search(index) } label: {
                    hidingItem(hidingItems[index], unit: unit)
                        .rotationEffect(.degrees(hidingPlace && !locked ? bunnyWiggle : 0),
                                        anchor: .bottom)
                        .frame(width: 155 * unit, height: 140 * unit)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(locked)
                .accessibilityLabel(hidingName(hidingItems[index]))
                .accessibilityIdentifier("bunnyHide-\(index)")
            }
            .position(x: point.x * unit, y: 346 * unit)
        }
        if let point = rabbitPosition {
            sprite(rabbitPose.rawValue, width: 124, height: 111, unit: unit)
                .scaleEffect(x: rabbitFacing, y: 1)
                .position(x: point.x * unit, y: point.y * unit)
                .zIndex(3)
                .allowsHitTesting(false)
        }
    }

    private func hidingItem(_ index: Int, unit: CGFloat) -> some View {
        sprite(["Shrub", "HayBale", "Bucket", "Barrel", "SteppingStone"][index],
               width: 141, height: 125, unit: unit)
    }

    private func runBunnyHints() async {
        bunnyHint = nil
        do {
            while !Task.isCancelled {
                try await Task.sleep(for: .seconds(Double.random(in: 9...14)))
                guard !locked, phase == .active else { continue }
                if reduceMotion || Int.random(in: 0..<5) == 0 {
                    withAnimation(.easeOut(duration: reduceMotion ? 0 : 0.08)) { bunnyHint = .ears }
                    try await Task.sleep(for: .milliseconds(330))
                    withAnimation(.easeOut(duration: reduceMotion ? 0 : 0.1)) { bunnyHint = nil }
                } else {
                    for angle in [-7.0, 6.0, -4.0, 0.0] {
                        guard !locked else { break }
                        withAnimation(.easeInOut(duration: 0.085)) { bunnyWiggle = angle }
                        try await Task.sleep(for: .milliseconds(85))
                    }
                    bunnyWiggle = 0
                }
            }
        } catch { return }
    }

    @ViewBuilder private func fenceBoard(_ unit: CGFloat) -> some View {
        ForEach(FenceArtwork.postPositions, id: \.self) { x in
            sprite("Post", width: 27, height: FenceArtwork.postHeight, unit: unit, preserveAspect: false)
                .position(x: x * unit, y: FenceArtwork.postY * unit)
        }
        ForEach([-184, -57, 65, 813, 940, 1067, 1194], id: \.self) { x in
            fencePanel(unit, width: 128)
                .position(x: CGFloat(x) * unit, y: 354 * unit)
        }
        fencePanel(unit, width: 121)
            .rotation3DEffect(.degrees(gateClosed ? 0 : -71), axis: (x: 0, y: 1, z: 0), anchor: .leading, perspective: 0.32)
            .position(x: 182 * unit, y: 354 * unit)
            .allowsHitTesting(false)
        ForEach(0..<fencePlanks, id: \.self) { slot in
            if !placements.pieces.values.contains(slot) {
                target(slot, name: numbered(language == .spanish ? "Hueco para una tabla" : (english ? "Opening for a board" : "Plek voor een plank"), slot),
                       diameter: 119, unit: unit, hitHeight: 26) {
                    Capsule()
                        .strokeBorder(.white.opacity(0.9), style: StrokeStyle(lineWidth: 2 * unit, dash: [9 * unit]))
                        .frame(width: 112 * unit, height: 20 * unit)
                }
            }
            if placements.pieces.values.contains(slot) {
                ForEach(0..<2, id: \.self) { end in
                    nailButton(slot: slot, end: end, unit: unit)
                }
            }
        }
        ForEach(0..<3) { index in
            TimelineView(.animation(minimumInterval: 1 / 24,
                                    paused: reduceMotion || phase != .active)) { time in
                let wandering = !celebrating && !reduceMotion
                let gait = idleGait(at: time.date, index: index, distance: complete ? 32 : 12)
                let stride = sheepStrides[index]
                let walking = !reduceMotion && ((wandering && !gait.resting) || stride != nil)
                let step = wandering ? Int(gait.travel / 6) : stride.map {
                    Int(max(0, time.date.timeIntervalSince($0.started)) * 4 / $0.period)
                } ?? 0
                let pose = ["LambWalkPlant", "LambWalkPass", "LambWalkPush", "LambWalkPass"][step % 4]
                let point = sheep[index]
                let lyingDown = complete && index == 2 && (gait.resting || reduceMotion)
                let grazing = wandering && gait.resting && !lyingDown
                let rest = time.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 5) < 0.18
                    && !reduceMotion ? "LambRestBlink" : "LambRest"
                sprite(lyingDown ? rest : (grazing ? "LambGraze" : (walking ? pose : "Sheep")), width: 78, height: 72, unit: unit, alignment: .bottom)
                    .rotationEffect(.degrees(grazing ? 2 * sin(time.date.timeIntervalSinceReferenceDate * 9) : 0),
                                    anchor: .bottom)
                    .scaleEffect(x: wandering ? gait.facing : (stride?.direction ?? 1), y: 1)
                    .position(x: (point.x + (wandering ? gait.offset : 0)) * unit, y: (point.y - 26) * unit)
            }
            .zIndex(sheep[index].y > 400 ? 0.5 : 0)
            .allowsHitTesting(false)
        }
        ForEach(0..<fencePlanks, id: \.self) { index in
            let home = CGPoint(x: 287 + index % 4 * 157, y: 471 + index / 4 * 54)
            let slot = placements.pieces[index]
            let point = slot.map(targetPoint) ?? home
            let fixed = slot.map { drivenNails.contains($0 * 2) && drivenNails.contains($0 * 2 + 1) } ?? false
            piece(index, name: numbered(language == .spanish ? "Tabla" : (english ? "Board" : "Plank"), index),
                  enabled: placements.pieces[index] == nil && !locked, point: point, unit: unit) {
                sprite("Plank", width: 125, height: 21, unit: unit, preserveAspect: false)
                    .saturation(fixed ? 1 : 0.51)
                    .brightness(fixed ? 0 : 0.16)
                    .animation(animation, value: fixed)
            }
        }
        Button {
            selected = nil
            hammerSelected.toggle()
        } label: {
            sprite("Hammer", width: 72, height: 78, unit: unit)
                .rotationEffect(.degrees(hammerAngle), anchor: .bottomTrailing)
                .padding(4 * unit)
                .contentShape(Rectangle())
                .background {
                    if hammerSelected, pendingNail == nil {
                        Circle().fill(.yellow.opacity(0.45))
                    }
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(language == .spanish ? "Martillo" : (english ? "Hammer" : "Hamer"))
        .accessibilityAddTraits(hammerSelected ? .isSelected : [])
        .accessibilityIdentifier("fenceHammer")
        .disabled(locked && hammerDrag == nil)
        .opacity(hammerDrag == nil && pendingNail == nil ? 1 : 0.015)
        .highPriorityGesture(DragGesture(minimumDistance: 5, coordinateSpace: .named("eastPlayBoard"))
            .onChanged { value in
                guard !locked else { return }
                hammerSelected = true
                selected = nil
                let point = CGPoint(x: hammerPoint.x + value.translation.width / unit,
                                    y: hammerPoint.y + value.translation.height / unit)
                hammerDrag = point
            }
            .onEnded { value in
                guard hammerDrag != nil else { return }
                let drop = CGPoint(x: hammerPoint.x + value.translation.width / unit,
                                   y: hammerPoint.y + value.translation.height / unit)
                hammerDrag = nil
                if let nail = nearestNail(to: drop) { requestStrike(nail) }
            })
        .position(x: hammerPoint.x * unit, y: hammerPoint.y * unit)
        .zIndex(5)

        if let tip = pendingNail.map(nailPoint) ?? hammerDrag {
            sprite("Hammer", width: 72, height: 78, unit: unit)
                .rotationEffect(.degrees(pendingNail == nil ? -18 : hammerAngle), anchor: .bottomTrailing)
                .position(x: (tip.x + 30) * unit, y: (tip.y + 13) * unit)
                .allowsHitTesting(false)
                .zIndex(6)
        }
    }

    private func nailPoint(_ nail: Int) -> CGPoint {
        let board = targetPoint(nail / 2)
        return CGPoint(x: board.x + (nail.isMultiple(of: 2) ? -46 : 46), y: board.y)
    }

    private func nearestNail(to point: CGPoint) -> Int? {
        (0..<(fencePlanks * 2)).filter { nail in
            guard placements.pieces.values.contains(nail / 2), !drivenNails.contains(nail) else { return false }
            let nail = nailPoint(nail)
            return abs(nail.x - point.x) <= 33 && abs(nail.y - point.y) <= 17
        }.min {
            let a = nailPoint($0), b = nailPoint($1)
            return hypot(a.x - point.x, a.y - point.y) < hypot(b.x - point.x, b.y - point.y)
        }
    }

    private func requestStrike(_ nail: Int) {
        guard !locked, hammerSelected, pendingNail == nil,
              !drivenNails.contains(nail), placements.pieces.values.contains(nail / 2) else { return }
        pendingNail = nail
    }

    private func nailButton(slot: Int, end: Int, unit: CGFloat) -> some View {
        let nail = slot * 2 + end
        let driven = drivenNails.contains(nail)
        let point = nailPoint(nail)
        return Group {
            if driven {
                nailHead(driven: true, unit: unit)
                    .accessibilityHidden(true)
            } else {
                Button {} label: {
                    ZStack {
                        if hammerSelected {
                            Circle().fill(.yellow.opacity(0.75)).frame(width: 17 * unit)
                        }
                        let sinking = pendingNail == nail && strikingNail
                        Capsule().fill(.white)
                            .frame(width: 3 * unit, height: (sinking ? 2 : 9) * unit)
                            .offset(y: (sinking ? -1 : -5) * unit)
                        nailHead(driven: false, unit: unit)
                    }
                    .frame(width: 32 * unit, height: 24 * unit)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(numbered(language == .spanish ? "Clavo" : (english ? "Nail" : "Spijker"), nail))
                .accessibilityIdentifier("fenceNail-\(nail)")
                .accessibilityAction { requestStrike(nail) }
                .simultaneousGesture(LongPressGesture(minimumDuration: 0.42)
                    .onEnded { _ in requestStrike(nail) })
                .disabled(!hammerSelected || pendingNail != nil || locked)
            }
        }
        .position(x: point.x * unit, y: point.y * unit)
        .zIndex(3)
    }

    private func nailHead(driven: Bool, unit: CGFloat) -> some View {
        Circle().fill(Color(white: driven ? 0.24 : 0.65))
            .frame(width: 7 * unit, height: 7 * unit)
            .overlay(Circle().strokeBorder(.black.opacity(0.6), lineWidth: unit))
    }

    private func fencePanel(_ unit: CGFloat, width: CGFloat = 127) -> some View {
        VStack(spacing: 5 * unit) {
            ForEach(0..<2) { _ in
                sprite("Plank", width: width, height: 21, unit: unit, preserveAspect: false)
            }
        }
    }

    @ViewBuilder private func duckBoard(_ unit: CGFloat) -> some View {
        ForEach(DuckCrossing.places, id: \.self) { slot in
            if starterStones.contains(slot) {
                let point = targetPoint(slot)
                sprite("SteppingStone", width: 54, height: 37, unit: unit)
                    .position(x: point.x * unit, y: point.y * unit)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(language == .spanish ? "Piedra ya colocada" : (english ? "Stone already in place" : "Steen ligt al op zijn plek"))
                    .accessibilityIdentifier("eastStarter-\(slot)")
            } else {
                target(slot, name: numbered(language == .spanish ? "Lugar en el agua" : (english ? "Place in the water" : "Plek in het water"), slot),
                       diameter: 64, unit: unit, hitHeight: 42) {
                    Ellipse().strokeBorder(.white.opacity(0.93),
                                          style: StrokeStyle(lineWidth: 3 * unit, dash: [6 * unit]))
                        .frame(width: 54 * unit, height: 33 * unit)
                }
            }
        }
        target(bankSlot, name: language == .spanish ? "Volver a la orilla" : (english ? "Return to the bank" : "Terug naar de oever"), diameter: 312, unit: unit) {
            Capsule().fill(.white.opacity(locked ? 0 : 0.40)).frame(width: 312 * unit, height: 65 * unit)
        }
        .accessibilityHidden(locked)
        ForEach(0..<DuckCrossing.playerStones, id: \.self) { index in
            let bank = targetPoint(bankSlot)
            let home = CGPoint(x: bank.x + (CGFloat(index) - CGFloat(DuckCrossing.playerStones - 1) / 2) * 72, y: bank.y)
            let point = placements.pieces[index].map(targetPoint) ?? home
            piece(index, name: numbered(language == .spanish ? "Piedra para cruzar" : (english ? "Stepping stone" : "Stapsteen"), index),
                  enabled: !locked, point: point, unit: unit) {
                sprite("SteppingStone", width: 60, height: 43, unit: unit)
            }
        }
        ForEach(ducks.indices, id: \.self) { duck in
            TimelineView(.animation(minimumInterval: 1 / 24, paused: reduceMotion || phase != .active)) { time in
                let waiting = !celebrating && !reduceMotion
                let gait = idleGait(at: time.date, index: duck, distance: duckWanderDistance(duck))
                let moving = duckWalkStart[duck].map { max(0, time.date.timeIntervalSince($0)) }
                let step = moving.map { Int($0 * 12) } ?? Int(gait.travel / 4.5)
                let cycle = DuckPose.walkCycle
                let pose = (waiting && !gait.resting) || moving != nil ? cycle[step % cycle.count]
                    : (waiting ? .rest : duckPoses[duck])
                sprite(pose.rawValue, width: 67, height: 57, unit: unit, alignment: .bottom)
                    .scaleEffect(x: waiting ? gait.facing : duckDirections[duck], y: 1)
                    .position(x: (ducks[duck].x + (waiting ? gait.offset : 0)) * unit,
                              y: ducks[duck].y * unit)
            }
            .zIndex(2)
            .allowsHitTesting(false)
        }
    }

    private func target<Content: View>(_ slot: Int, name: String, diameter: CGFloat, unit: CGFloat,
                                       hitHeight: CGFloat? = nil, @ViewBuilder content: () -> Content) -> some View {
        let point = targetPoint(slot)
        return Button { if let selected { place(selected, at: slot) } } label: {
            content()
                .frame(width: diameter * unit, height: hitHeight.map { $0 * unit } ?? max(44, min(diameter, 152) * unit))
                .contentShape(Rectangle())
                .overlay {
                    if selected != nil && !locked {
                        RoundedRectangle(cornerRadius: 20 * unit)
                            .strokeBorder(.white.opacity(0.8), lineWidth: 2 * unit)
                    }
                }
        }
        .buttonStyle(.plain)
        .disabled(locked)
        .accessibilityLabel(name)
        .accessibilityIdentifier("eastTarget-\(slot)")
        .position(x: point.x * unit, y: point.y * unit)
    }

    private func piece<Content: View>(_ index: Int, name: String, enabled: Bool, point: CGPoint, unit: CGFloat,
                                      @ViewBuilder content: () -> Content) -> some View {
        let translation = drag?.piece == index ? drag?.translation ?? .zero : .zero
        return Button {
            guard drag == nil else { return }
            hammerSelected = false
            selected = selected == index ? nil : index
            feedback = nil
        } label: {
            content()
                .frame(minWidth: 64 * unit, minHeight: game == .fence ? 42 * unit : max(44, 69 * unit))
                .contentShape(Rectangle())
                .background {
                    if selected == index { Capsule().fill(.white.opacity(0.85)).padding(-4 * unit) }
                }
        }
        .buttonStyle(.plain)
        .highPriorityGesture(DragGesture(minimumDistance: 10, coordinateSpace: .named("eastPlayBoard"))
            .onChanged { value in
                guard enabled, drag == nil || drag?.piece == index else { return }
                selected = nil
                feedback = nil
                hammerSelected = false
                drag = PieceDrag(piece: index, translation: value.translation)
            }
            .onEnded { value in
                guard drag?.piece == index else { return }
                let drop = CGPoint(x: point.x + value.translation.width / unit,
                                   y: point.y + value.translation.height / unit)
                withAnimation(animation) {
                    if let slot = nearestTarget(to: drop) { place(index, at: slot) }
                    else {
                        feedback = .tryAgain
                        if game == .families || game == .ducklings { AudioManager.shared.playEffect("error") }
                    }
                    drag = nil
                }
            }, including: enabled ? .all : .none)
        .disabled(!enabled)
        .accessibilityLabel(name)
        .accessibilityHint(language == .spanish ? "Selecciona y luego elige un destino." : (english ? "Select, then choose a destination." : "Kies dit voorwerp en tik daarna op de bestemming."))
        .accessibilityAddTraits(selected == index ? .isSelected : [])
        .accessibilityIdentifier("eastPiece-\(index)")
        .position(x: point.x * unit + translation.width, y: point.y * unit + translation.height)
        .zIndex(drag?.piece == index ? 4 : 1)
    }

    private func targetPoint(_ slot: Int) -> CGPoint {
        switch game {
        case .families: return CGPoint(x: 248 + slot * 264, y: 309)
        case .bunny: return CGPoint(x: 125 + slot * 193, y: 346)
        case .fence: return CGPoint(x: 305 + slot % 4 * 127, y: 341 + slot / 4 * 26)
        case .ducklings:
            if slot == bankSlot { return CGPoint(x: 215, y: 511) }
            let row = slot / DuckCrossing.columns
            let spacing = [82, 99, 108, 86][row]
            let column = slot % DuckCrossing.columns
            return CGPoint(x: 512 + (column - 2) * spacing, y: 278 + row * 44)
        }
    }

    private func trayPoint(_ index: Int) -> CGPoint { CGPoint(x: 248 + index * 264, y: 490) }

    private func nearestTarget(to point: CGPoint) -> Int? {
        if game == .ducklings {
            let bank = targetPoint(bankSlot)
            if abs(point.x - bank.x) < 156 && abs(point.y - bank.y) < 42 { return bankSlot }
        }
        if game == .ducklings {
            let nearest = DuckCrossing.places.min {
                let a = targetPoint($0), b = targetPoint($1)
                return hypot(point.x - a.x, point.y - a.y) < hypot(point.x - b.x, point.y - b.y)
            }
            guard let nearest, !starterStones.contains(nearest) else { return nil }
            let target = targetPoint(nearest)
            return abs(point.x - target.x) < 33 && abs(point.y - target.y) < 22 ? nearest : nil
        }
        let slots = 0..<(game == .fence ? fencePlanks : 3)
        return slots.first { slot in
            let target = targetPoint(slot)
            return abs(point.x - target.x) < (game == .families ? 100 : 61)
                && abs(point.y - target.y) < (game == .families ? 87 : 13)
        }
    }

    private func place(_ index: Int, at slot: Int) {
        guard !locked else { return }
        selected = nil
        feedback = nil
        withAnimation(animation) {
            switch game {
            case .families:
                guard families.match(baby: index, parent: parents[slot]) else {
                    feedback = .tryAgain
                    AudioManager.shared.playEffect("error")
                    return
                }
                hoppingPair = index
                matchCount += 1
                let cues: [AudioCue] = [.recording(animalSounds[index])]
                    + (matchCount.isMultiple(of: 5) ? [praise] : [])
                if families.isComplete {
                    if Preferences().sound || (matchCount.isMultiple(of: 5) && Preferences().spokenInstructions) {
                        AudioManager.shared.play(cues) { celebrating = true }
                    } else {
                        celebrating = true
                    }
                } else {
                    AudioManager.shared.play(cues)
                }
            case .fence:
                guard placements.place(index, at: slot) else { feedback = .tryAgain; return }
                AudioManager.shared.playEffect("success")
                saveFence()
                if placements.pieces.count == fencePlanks {
                    AudioManager.shared.enqueue([praise, narration(
                        language == .spanish ? "clava-el-clavo" : (english ? "hammer-the-nail-in-with-the-hammer" : "sla-de-spijker-met-de-hamer-vast"),
                        language == .spanish ? "Clava el clavo con el martillo." : (english ? "Hammer the nail in with the hammer." : "Sla de spijker met de hamer vast."))])
                }
            case .ducklings:
                if slot == bankSlot { placements.returnToTray(index); return }
                guard placements.place(index, at: slot) else {
                    AudioManager.shared.playEffect("error")
                    return
                }
                AudioManager.shared.playEffect("apple-pop")
                if let found = DuckCrossing.route(occupied: starterStones.union(placements.pieces.values)) {
                    route = found
                    if !reduceMotion {
                        let now = Date()
                        for duck in ducks.indices { ducks[duck].x += idleGait(at: now, index: duck, distance: duckWanderDistance(duck)).offset }
                    }
                    celebrating = true
                    AudioManager.shared.playEffect("success")
                }
            case .bunny:
                break
            }
        }
    }

    private func search(_ index: Int) {
        guard !locked else { return }
        withAnimation(animation) {
            if bunny.findsBunny(at: index) {
                feedback = .found
                rabbitPosition = CGPoint(x: targetPoint(index).x, y: 327)
                celebrating = true
            } else {
                feedback = .tryAgain
                AudioManager.shared.playEffect("error")
            }
        }
    }

    private func duckWanderDistance(_ index: Int) -> CGFloat { 14 + CGFloat(index) * 4 }

    private func idleGait(at date: Date, index: Int, distance: CGFloat)
        -> (offset: CGFloat, facing: CGFloat, travel: CGFloat, resting: Bool) {
        let profile = game == .fence ? sheepProfiles[index] : duckProfiles[index]
        return profile.gait(at: date.timeIntervalSince(idleStarted), distance: distance)
    }

    private func restoreFence() {
        guard game == .fence, !loadedFence else { return }
        loadedFence = true
        let progress = Preferences().fenceProgress
        if progress.isComplete {
            Preferences().fenceProgress = FenceProgress()
        } else {
            placements = progress.placements
            drivenNails = progress.drivenNails
        }
    }

    private func saveFence() {
        let progress = FenceProgress(placements: placements, drivenNails: drivenNails)
        Preferences().fenceProgress = progress.isComplete ? FenceProgress() : progress
    }

    private func strikeNail(_ nail: Int) async {
        do {
            // Transients measured against the trimmed recording from hamer.mp3.
            let contacts = [Duration.milliseconds(100), .milliseconds(391), .milliseconds(659)]
            let clock = ContinuousClock()
            let start = clock.now
            AudioManager.shared.playEffect("fence-hammer")
            for contact in contacts {
                withAnimation(.easeOut(duration: reduceMotion ? 0 : 0.07)) {
                    hammerAngle = -36
                    strikingNail = false
                }
                try await clock.sleep(until: start.advanced(by: contact - .milliseconds(65)))
                withAnimation(.easeIn(duration: reduceMotion ? 0 : 0.065)) { hammerAngle = 5 }
                try await clock.sleep(until: start.advanced(by: contact))
                strikingNail = true
                try await clock.sleep(until: start.advanced(by: contact + .milliseconds(55)))
            }
            drivenNails.insert(nail)
            saveFence()
            hammerAngle = 0
            strikingNail = false
            pendingNail = nil
            guard drivenNails.count == fencePlanks * 2 else { return }
            hammerSelected = false
            if !reduceMotion {
                let now = Date()
                for index in sheep.indices { sheep[index].x += idleGait(at: now, index: index, distance: 12).offset }
            }
            celebrating = true
        } catch { return }
    }

    private func celebrate() async {
        do {
            switch game {
            case .ducklings:
                guard let route else { return }
                AudioManager.shared.playAmbientEffect("chick-peeps", volume: 0.42)
                async let front: Void = crossDuck(0, route: route)
                async let middle: Void = crossDuck(1, route: route)
                async let last: Void = crossDuck(2, route: route)
                _ = try await (front, middle, last)
                async let exitFront: Void = walkDuckOut(0)
                async let exitMiddle: Void = walkDuckOut(1)
                async let exitLast: Void = walkDuckOut(2)
                _ = try await (exitFront, exitMiddle, exitLast)
                advanceRound()
                let destinations = ducks
                for index in ducks.indices { ducks[index].x = -215 - CGFloat(index * 17) }
                async let enterFront: Void = walkDuck(0, to: destinations[0])
                async let enterMiddle: Void = walkDuck(1, to: destinations[1])
                async let enterLast: Void = walkDuck(2, to: destinations[2])
                _ = try await (enterFront, enterMiddle, enterLast)
            case .families:
                AudioManager.shared.playEffect("swipe")
                let direction: CGFloat = Bool.random() ? 1 : -1
                withAnimation(reduceMotion ? nil : .easeIn(duration: 0.28)) {
                    familyExit = direction * 1150
                }
                try await Task.sleep(for: .milliseconds(reduceMotion ? 0 : 300))
                advanceRound()
                if !reduceMotion {
                    familyExit = -direction * 1150
                    try await Task.sleep(for: .milliseconds(20))
                    withAnimation(.easeOut(duration: 0.3)) { familyExit = 0 }
                    try await Task.sleep(for: .milliseconds(300))
                }
            case .bunny:
                AudioManager.shared.playEffect("success")
                try await hopRabbitOut()
                rabbitFindCount += 1
                if rabbitFindCount.isMultiple(of: 5) { AudioManager.shared.enqueue([.voice(.wellDone)]) }
                advanceRound()
            case .fence:
                AudioManager.shared.play([.recording("sheep")])
                async let first: Void = leadSheepThroughGate(0)
                async let second: Void = leadSheepThroughGate(1)
                async let third: Void = leadSheepThroughGate(2)
                _ = try await (first, second, third)
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.47)) { gateClosed = true }
                try await Task.sleep(for: .milliseconds(reduceMotion ? 0 : 470))
                sheepProfiles = [WanderProfile(pause: 6...9), WanderProfile(pause: 2...4),
                                 WanderProfile(pause: 12...17)]
                complete = true
                feedback = .success
                AudioManager.shared.playEffect("success")
                AudioManager.shared.enqueue([.voice(.wellDone), .voice(.excellent)])
            }
            try Task.checkCancellation()
            idleStarted = .now
            celebrating = false
        } catch { /* Returning to the map cancels the animation. */ }
    }

    private func hopRabbitOut() async throws {
        guard var point = rabbitPosition else { return }
        rabbitFacing = point.x < 512 ? -1 : 1
        if reduceMotion {
            try await Task.sleep(for: .milliseconds(650))
            return
        }
        let edge: CGFloat = rabbitFacing > 0 ? 1320 : -296
        // Pause in the opening before the hind legs push off.
        try await Task.sleep(for: .milliseconds(220))
        while abs(edge - point.x) > 1 {
            let distance = min(118, abs(edge - point.x)) * rabbitFacing
            rabbitPose = .takeoff
            withAnimation(.easeOut(duration: 0.14)) {
                rabbitPosition = CGPoint(x: point.x + distance * 0.44, y: point.y - 39)
            }
            try await Task.sleep(for: .milliseconds(140))
            rabbitPose = .glide
            withAnimation(.easeIn(duration: 0.15)) {
                rabbitPosition = CGPoint(x: point.x + distance * 0.93, y: 365)
            }
            try await Task.sleep(for: .milliseconds(150))
            rabbitPose = .land
            point.x += distance
            point.y = 375
            withAnimation(.easeOut(duration: 0.09)) { rabbitPosition = point }
            try await Task.sleep(for: .milliseconds(90))
            rabbitPose = .crouch
            try await Task.sleep(for: .milliseconds(45))
        }
    }

    private func crossDuck(_ index: Int, route: [Int]) async throws {
        try await Task.sleep(for: .milliseconds(index * 390))
        let first = targetPoint(route[0])
        let entryX = [241, 199, 196, 228][route[0] / DuckCrossing.columns]
        try await walkDuck(index, to: CGPoint(x: CGFloat(entryX), y: first.y + 3))
        for slot in route {
            let stone = targetPoint(slot)
            try await stepDuck(index, to: CGPoint(x: stone.x, y: stone.y - 29), height: 15)
        }
        let end = targetPoint(route[route.count - 1])
        try await stepDuck(index, to: CGPoint(x: 880, y: end.y - 7), height: 10)
        let bankX = CGFloat(921 - index * 31)
        let bankY = end.y + CGFloat(index * 21)
        try await walkDuck(index, to: CGPoint(x: bankX, y: bankY))
        duckPoses[index] = .rest
    }

    private func walkDuckOut(_ index: Int) async throws {
        try await Task.sleep(for: .milliseconds(index * 180))
        try await walkDuck(index, to: CGPoint(x: 1330, y: ducks[index].y + 23))
    }

    private func walkDuck(_ index: Int, to destination: CGPoint) async throws {
        try Task.checkCancellation()
        let start = ducks[index]
        let dx = destination.x - start.x
        if abs(dx) > 2 { duckDirections[index] = dx > 0 ? 1 : -1 }
        let duration = reduceMotion ? 0 : max(0.14, hypot(dx, destination.y - start.y) / 200)
        if !reduceMotion { duckWalkStart[index] = .now }
        withAnimation(.linear(duration: duration)) { ducks[index] = destination }
        try await Task.sleep(for: .seconds(duration))
        duckWalkStart[index] = nil
        duckPoses[index] = .rest
    }

    private func stepDuck(_ duck: Int, to destination: CGPoint, height: CGFloat) async throws {
        try Task.checkCancellation()
        let current = ducks[duck]
        let dx = destination.x - current.x
        if abs(dx) > 2 { duckDirections[duck] = dx > 0 ? 1 : -1 }
        let halfStep = reduceMotion ? 0.0 : 0.12
        duckPoses[duck] = .jump
        withAnimation(.easeOut(duration: halfStep)) {
            ducks[duck] = CGPoint(x: (current.x + destination.x) / 2,
                                  y: (current.y + destination.y) / 2 - height)
        }
        try await Task.sleep(for: .seconds(halfStep))
        duckPoses[duck] = .land
        withAnimation(.easeIn(duration: halfStep)) { ducks[duck] = destination }
        try await Task.sleep(for: .seconds(halfStep + 0.06))
    }

    private func leadSheepThroughGate(_ index: Int) async throws {
        if !reduceMotion { try await Task.sleep(for: .milliseconds(index * 690)) }
        try await walkSheep(index, to: CGPoint(x: 177, y: sheep[index].y))
        try await walkSheep(index, to: CGPoint(x: 177, y: 300))
        try await walkSheep(index, to: CGPoint(x: 628 - index * 155, y: 245 + index * 23))
        sheepStrides[index] = nil
    }

    private func walkSheep(_ index: Int, to destination: CGPoint) async throws {
        try Task.checkCancellation()
        let start = sheep[index]
        let distance = hypot(destination.x - start.x, destination.y - start.y)
        let duration = reduceMotion ? 0 : max(0.25, distance / 220)
        let facing = abs(destination.x - start.x) > 2
            ? (destination.x >= start.x ? CGFloat(1) : -1)
            : (sheepStrides[index]?.direction ?? 1)
        sheepStrides[index] = SheepStride(started: .now, direction: facing,
                                         period: distance > 0 && duration > 0 ? 112 * duration / distance : 1.1)
        withAnimation(.linear(duration: duration)) { sheep[index] = destination }
        try await Task.sleep(for: .seconds(duration))
    }

    private func advanceRound() {
        selected = nil
        drag = nil
        feedback = nil
        switch game {
        case .families:
            round += 1
            families = AnimalFamilies(round: round)
            parents = families.animals.shuffled()
            babies = families.animals.shuffled()
        case .bunny:
            bunny = BunnyRound(previous: bunny.hidingPlace)
            let shuffled = hidingItems.shuffled()
            hidingItems = shuffled == hidingItems ? Array(shuffled.dropFirst()) + [shuffled[0]] : shuffled
            bunnyHint = nil
            bunnyWiggle = 0
            rabbitPosition = nil
            rabbitPose = .crouch
        case .ducklings:
            let previousStones = starterStones
            repeat { starterStones = DuckCrossing.starterStones() } while previousStones == starterStones
            placements = FarmPlacements()
            route = nil
            ducks = (0..<3).map { CGPoint(x: 156 - $0 * 47, y: 314 + $0 * 26) }
            duckDirections = [1, 1, 1]
            duckPoses = Array(repeating: .rest, count: 3)
        case .fence:
            break
        }
    }

    private var instructionCue: AudioCue {
        game == .bunny ? .optionalVoice(game.voiceFile(in: language)) : narration(game.voiceFile(in: language), game.instruction(in: language))
    }
    private var praise: AudioCue { .voice(.wellDone) }

    private func speakInstruction() {
        let opening: [AudioCue]
        switch game {
        case .ducklings:
            opening = [.optionalVoice(EastGame.ducklingsOpeningVoiceFile(in: language)), .pause(0.25)]
        case .fence:
            opening = [narration(language == .spanish ? "puedes-arreglar-la-valla" : (english ? "can-you-fix-the-fence" : "kan-je-het-hek-maken"),
                                 language == .spanish ? "¿Puedes arreglar la valla?" : (english ? "Can you fix the fence?" : "Kan je het hek maken?")), .pause(0.25)]
        default:
            opening = []
        }
        AudioManager.shared.enqueue(opening + [instructionCue])
    }

    private func narration(_ file: String, _ text: String) -> AudioCue {
        .narration(file: file, text: text, language: language.speechCode)
    }

    private func parentName(_ id: Int) -> String {
        if language == .spanish { return ["Gallina", "Vaca", "Oveja", "Cerdo", "Cabra", "Perro", "Gato", "Caballo", "Burro", "Ganso", "Pájaro"][id] }
        return (english ? ["Hen", "Cow", "Sheep", "Pig", "Goat", "Dog", "Cat", "Horse", "Donkey", "Goose", "Bird"] : ["Kip", "Koe", "Schaap", "Varken", "Geit", "Hond", "Kat", "Paard", "Ezel", "Gans", "Vogel"])[id]
    }

    private func babyName(_ id: Int) -> String {
        if language == .spanish { return ["Pollito", "Ternero", "Cordero", "Lechón", "Cabrito", "Cachorro", "Gatito", "Potro", "Burrito", "Ansarino", "Pajarito"][id] }
        return (english ? ["Chick", "Calf", "Lamb", "Piglet", "Kid", "Puppy", "Kitten", "Foal", "Donkey foal", "Gosling", "Nestling"] : ["Kuiken", "Kalf", "Lam", "Biggetje", "Geitje", "Puppy", "Kitten", "Veulen", "Ezelveulen", "Ganzenkuiken", "Jong vogeltje"])[id]
    }

    private func hidingName(_ id: Int) -> String {
        if language == .spanish { return ["Arbusto", "Bala de heno", "Cubo boca abajo", "Barril", "Roca"][id] }
        return (english ? ["Bush", "Hay bale", "Upside-down bucket", "Barrel", "Rock"] : ["Struik", "Hooibaal", "Omgekeerde emmer", "Ton", "Rots"])[id]
    }

    private func numbered(_ name: String, _ index: Int) -> String { "\(name) \(index + 1)" }
}
