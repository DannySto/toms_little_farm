import SwiftUI
import SpriteKit

/// The games retain their fixed logical play area.
struct FarmBoard<Content: View>: View {
    var clipsContent = true
    @ViewBuilder let content: (CGFloat) -> Content

    var body: some View {
        GeometryReader { geometry in
            let unit = min(geometry.size.width / 1024, geometry.size.height / 640)
            let board = ZStack(alignment: .topLeading) { content(unit) }
                .frame(width: 1024 * unit, height: 640 * unit)
            Group {
                if clipsContent { board.clipped() } else { board }
            }
            .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
        }
    }
}

enum FarmMapFormat {
    case original, wide, tablet

    init(viewport: CGSize) {
        if viewport.width < viewport.height || viewport.height <= 0 {
            self = .original
        } else {
            self = viewport.width / viewport.height >= 1.7 ? .wide : .tablet
        }
    }

    func scenery(named base: String) -> String {
        switch self {
        case .original: base
        case .wide: base + "Wide"
        case .tablet: base + "Tablet"
        }
    }

    func artwork(east: Bool) -> String {
        switch self {
        case .original: east ? "FarmMapEast" : "FarmMapBackground"
        case .wide: east ? "FarmMapEastWide" : "FarmMapWestWide"
        case .tablet: east ? "FarmMapEastTablet" : "FarmMapWestTablet"
        }
    }
}

/// The landscape illustration fills the display, while the play board and
/// touch coordinates above it keep a single proportional scale.
struct FarmScenery: View {
    let base: String
    var originalArtwork: String? = nil

    var body: some View {
        GeometryReader { geometry in
            let format = FarmMapFormat(viewport: geometry.size)
            Image(format == .original ? (originalArtwork ?? base) : format.scenery(named: base))
                .resizable()
                .aspectRatio(contentMode: format == .original ? .fit : .fill)
                .frame(width: geometry.size.width, height: geometry.size.height)
                .clipped()
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

struct FlowingCreekView: View {
    let paused: Bool
    @State private var scene = SKScene()

    var body: some View {
        GeometryReader { geometry in
            let format = FarmMapFormat(viewport: geometry.size)
            SpriteView(scene: scene, isPaused: paused, options: [.allowsTransparency])
                .onChange(of: format, initial: true) { _, format in
                    setCreek(format)
                }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func setCreek(_ format: FarmMapFormat) {
        let texture = SKTexture(imageNamed: format.scenery(named: "DuckCreek"))
        scene.removeAllChildren()
        scene.size = texture.size()
        scene.scaleMode = format == .original ? .aspectFit : .aspectFill
        scene.backgroundColor = .clear
        let creek = SKSpriteNode(texture: texture)
        creek.position = CGPoint(x: scene.size.width / 2, y: scene.size.height / 2)
        creek.shader = SKShader(source: """
            float blueWater(vec2 uv) {
                vec3 rgb = texture2D(u_texture, uv).rgb;
                return smoothstep(0.06, 0.20, rgb.b - rgb.r)
                    * smoothstep(0.015, 0.10, rgb.b - rgb.g);
            }
            void main() {
                vec2 uv = v_tex_coord;
                float t = u_time;
                float y = uv.y;
                float bend = mix(0.60, 0.495, smoothstep(0.06, 0.44, y));
                float width = mix(0.08, 0.16, smoothstep(0.04, 0.37, y));
                width = mix(width, 0.018, smoothstep(0.48, 0.66, y));
                float water = (1.0 - smoothstep(width * 0.4, width, abs(uv.x - bend)))
                    * (1.0 - smoothstep(0.63, 0.69, y));
                vec2 flow = vec2(sin(y * 57.0 + t * 4.0) * 0.004,
                                 sin(y * 41.0 + t * 5.0 + uv.x * 10.0) * 0.007);
                vec2 next = clamp(uv + flow, 0.0, 1.0);
                // Both samples must be water, with a stationary margin along the bank.
                float interior = min(blueWater(uv + vec2(0.013, 0.0)), blueWater(uv - vec2(0.013, 0.0)));
                interior = min(interior, min(blueWater(uv + vec2(0.0, 0.014)), blueWater(uv - vec2(0.0, 0.014))));
                gl_FragColor = mix(texture2D(u_texture, uv), texture2D(u_texture, next),
                                  water * interior * min(blueWater(uv), blueWater(next)));
            }
            """)
        scene.addChild(creek)
    }
}

struct FarmMapBoard<Content: View>: View {
    @ViewBuilder let content: (CGSize, CGFloat, FarmMapFormat) -> Content

    var body: some View {
        GeometryReader { geometry in
            let format = FarmMapFormat(viewport: geometry.size)
            let unit = min(geometry.size.width / 1024, geometry.size.height / 640)
            let board = format == .original ? CGSize(width: 1024 * unit, height: 640 * unit) : geometry.size
            ZStack(alignment: .topLeading) { content(board, unit, format) }
                .frame(width: board.width, height: board.height)
                .clipped()
                .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
        }
    }
}

struct FarmSun: View {
    var body: some View {
        FarmMapBoard { board, _, format in
            let shortEdge = format == .original ? board.width : min(board.width, board.height)
            let diameter = min(max(shortEdge * 0.13, 70), 96)
            // On larger screens, leave more room below the system status bar.
            let topInset = 10 + (diameter - 70) / 2
            AnimatedSunView()
                .frame(width: diameter, height: diameter)
                .position(x: 19 + diameter / 2, y: topInset + diameter / 2)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

struct FarmArrow: View {
    let east: Bool
    let english: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: east ? "arrow.right" : "arrow.left")
                .font(.system(size: 23, weight: .heavy))
                .frame(width: 54, height: 48)
                .background(.white, in: Capsule())
                .foregroundStyle(FarmColors.ink)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(east ? (english ? "Next farm map" : "Volgende boerderijkaart")
                                 : (english ? "Main farm map" : "Hoofdkaart"))
        .accessibilityIdentifier(east ? "farmMapEast" : "farmMapWest")
    }
}

enum FarmColors {
    static let ink = Color(red: 0.13, green: 0.28, blue: 0.20)
    static let sky = Color(red: 0.78, green: 0.93, blue: 0.98)
}

struct FarmMapLandmark: Identifiable {
    let id: String
    let title: String
    let englishTitle: String

    func title(in language: FarmLanguage) -> String { language.text(title, englishTitle) }
    /// Bounds in a 1024 × 640 map with its origin at the top left.
    let rect: CGRect

    static let western = [
        Self(id: "barn", title: "De stal", englishTitle: "The barn", rect: CGRect(x: 12, y: 155, width: 260, height: 280)),
        Self(id: "tractor", title: "Het veld", englishTitle: "The field", rect: CGRect(x: 278, y: 225, width: 235, height: 215)),
        Self(id: "garden", title: "De moestuin", englishTitle: "The garden", rect: CGRect(x: 520, y: 225, width: 235, height: 230)),
        Self(id: "eggs", title: "Het kippenhok", englishTitle: "The chicken coop", rect: CGRect(x: 770, y: 215, width: 240, height: 240)),
        Self(id: "apples", title: "Appels", englishTitle: "Apples", rect: CGRect(x: 862, y: 82, width: 150, height: 133))
    ]
}

struct FarmMapMarker: View {
    let title: String
    let size: CGSize
    let unit: CGFloat
    let isLocked: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var phase

    var body: some View {
        VStack {
            Spacer()
            HStack(spacing: 5 * unit) {
                Text(title).multilineTextAlignment(.center)
                if isLocked {
                    Image(systemName: "lock.fill")
                        .foregroundStyle(.yellow)
                        .accessibilityHidden(true)
                } else {
                    Text("👆").accessibilityHidden(true)
                }
            }
            .font(.system(size: 23 * unit, weight: .heavy, design: .rounded))
            .foregroundStyle(.white)
            .padding(.vertical, 5 * unit)
            .frame(maxWidth: .infinity)
            .background {
                TimelineView(.animation(minimumInterval: 0.06, paused: reduceMotion || phase != .active)) { time in
                    let signal = cos(time.date.timeIntervalSinceReferenceDate * 2.2)
                    RoundedRectangle(cornerRadius: 13 * unit)
                        .fill(FarmColors.ink.opacity(reduceMotion ? 0.91 : 0.81 + 0.16 * signal))
                }
            }
            .padding(6 * unit)
        }
        .frame(width: size.width, height: size.height)
        .background(.white.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 22 * unit))
        .overlay(RoundedRectangle(cornerRadius: 22 * unit).strokeBorder(.yellow, lineWidth: 3 * unit))
        .contentShape(Rectangle())
    }
}

struct FarmMapFarmerWave: View {
    let board: CGSize
    let format: FarmMapFormat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var start = Date()

    var body: some View {
        let wide = format == .wide
        let artHeight: CGFloat = switch format { case .wide: 294; case .tablet: 480; case .original: 400 }
        let scale = max(board.width / 640, board.height / artHeight)
        // The west half of the panorama is cropped from the outer edge.
        let origin = CGPoint(x: board.width - 640 * scale, y: (board.height - artHeight * scale) / 2)
        let joint: CGPoint = switch format {
        case .wide: CGPoint(x: 271, y: 245)
        case .tablet: CGPoint(x: 268, y: 389)
        case .original: CGPoint(x: 260, y: 338)
        }
        let outline = wide
            ? [CGPoint(x: 269.77, y: 239.54), CGPoint(x: 271.84, y: 239.88), CGPoint(x: 274.61, y: 241.96),
               CGPoint(x: 280.15, y: 246.46), CGPoint(x: 280.84, y: 249.23), CGPoint(x: 282.23, y: 252.34),
               CGPoint(x: 285.0, y: 254.42), CGPoint(x: 286.73, y: 257.19), CGPoint(x: 286.73, y: 259.96),
               CGPoint(x: 284.65, y: 262.73), CGPoint(x: 281.88, y: 263.42), CGPoint(x: 278.07, y: 263.42),
               CGPoint(x: 275.65, y: 261.34), CGPoint(x: 274.96, y: 258.92), CGPoint(x: 274.27, y: 255.8),
               CGPoint(x: 273.92, y: 252.0), CGPoint(x: 272.54, y: 249.92), CGPoint(x: 271.5, y: 245.77)]
            : [CGPoint(x: 263.76, y: 380.41), CGPoint(x: 268.18, y: 379.53), CGPoint(x: 273.92, y: 383.95),
               CGPoint(x: 282.76, y: 391.46), CGPoint(x: 283.65, y: 395.88), CGPoint(x: 286.3, y: 400.3),
               CGPoint(x: 290.72, y: 404.72), CGPoint(x: 292.49, y: 409.14), CGPoint(x: 290.72, y: 414.45),
               CGPoint(x: 287.62, y: 417.98), CGPoint(x: 282.76, y: 418.87), CGPoint(x: 278.78, y: 417.1),
               CGPoint(x: 276.57, y: 413.56), CGPoint(x: 275.25, y: 408.26), CGPoint(x: 273.92, y: 403.84),
               CGPoint(x: 271.27, y: 396.77), CGPoint(x: 268.62, y: 389.7)]
        let frames = ["Lift", "Open", "Out", "In", "Out", "In", "Open", "Lift"]
        TimelineView(.animation(minimumInterval: 1 / 24, paused: reduceMotion)) { frame in
            Canvas { context, _ in
                let time = max(0, frame.date.timeIntervalSince(start)).truncatingRemainder(dividingBy: 6)
                let index = Int(time / 0.19)
                let waving = !reduceMotion && frames.indices.contains(index)
                guard waving || format == .original else { return }
                if format != .original {
                    let artwork = context.resolve(Image(wide ? "FarmMapWestWide" : "FarmMapWestTablet"))
                    let bounds = CGRect(x: origin.x, y: origin.y, width: 640 * scale, height: artHeight * scale)
                    let armOutline = Path { path in
                        path.addLines(outline.map { CGPoint(x: origin.x + $0.x * scale, y: origin.y + $0.y * scale) })
                        path.closeSubpath()
                    }
                    var grass = context
                    grass.clip(to: armOutline)
                    grass.draw(artwork, in: bounds.offsetBy(dx: (wide ? -20 : -57) * scale, dy: (wide ? 4 : -7) * scale))
                }

                let arm = context.resolve(Image("East-FarmerWave" + (waving ? frames[index] : "Lift")))
                let armWidth = (wide ? 25.0 : 30.0) * scale
                let armHeight = armWidth * arm.size.height / arm.size.width
                var pose = context
                pose.translateBy(x: origin.x + joint.x * scale, y: origin.y + joint.y * scale)
                if !waving { pose.rotate(by: .degrees(78)) }
                pose.draw(arm, in: CGRect(x: -1.5 * scale, y: -armHeight * 0.76,
                                          width: armWidth, height: armHeight))
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

struct FarmMapBirdView: View {
    let offset: CGFloat
    let east: Bool
    let paused: Bool
    @State private var scene: SKScene = {
        let scene = SKScene(size: CGSize(width: 2048, height: 640))
        scene.backgroundColor = .clear
        scene.scaleMode = .fill
        scene.userData = ["east": false]
        scene.addChild(FarmBirdArtwork.wander(
            west: [CGPoint(x: 169, y: 507), CGPoint(x: 783, y: 458), CGPoint(x: 655, y: 474)],
            east: [CGPoint(x: 1290, y: 477), CGPoint(x: 1755, y: 477), CGPoint(x: 1680, y: 468)],
            atScale: 0.82,
            preferEast: { [weak scene] in scene?.userData?["east"] as? Bool ?? false }
        ))
        return scene
    }()

    var body: some View {
        GeometryReader { geometry in
            let w = geometry.size.width
            SpriteView(scene: scene, isPaused: paused, options: [.allowsTransparency])
                .frame(width: w * 2, height: geometry.size.height)
                .position(x: w + offset, y: geometry.size.height / 2)
                .onGeometryChange(for: CGSize.self) { $0.size } action: { size in
                    let shape = min(size.width / 2048, size.height / 640)
                    for child in scene.children.first?.children ?? [] {
                        child.xScale = shape * 2048 / max(1, size.width)
                        child.yScale = shape * 640 / max(1, size.height)
                    }
                }
        }
        .onChange(of: east, initial: true) { _, value in scene.userData?["east"] = value }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

struct EastMapView: View {
    let language: FarmLanguage
    private var english: Bool { language == .english }
    let isLocked: (EastGame) -> Bool
    let back: () -> Void
    let open: (EastGame) -> Void

    var body: some View {
        FarmMapBoard { board, unit, _ in
            let xScale = board.width / 1024
            let yScale = board.height / 640
            MapLadybug(board: board, unit: unit)
            ForEach(Array(EastGame.allCases.enumerated()), id: \.element) { index, game in
                let widths: [CGFloat] = [277, 216, 227, 269]
                let centers: [CGFloat] = [148, 396, 621, 875]
                let locked = isLocked(game)
                Button {
                    open(game)
                } label: {
                    FarmMapMarker(title: game.title(in: language),
                                  size: CGSize(width: widths[index] * xScale, height: 263 * yScale),
                                  unit: unit, isLocked: locked)
                }
                .buttonStyle(.plain)
                .accessibilityValue(locked ? (language == .spanish ? "Bloqueado" : (english ? "Locked" : "Vergrendeld")) : "")
                .accessibilityIdentifier("eastGame-\(game.id)")
                .position(x: centers[index] * xScale, y: 336 * yScale)
            }
            FarmArrow(east: false, english: english, action: back)
                .position(x: 90 * xScale, y: 552 * yScale)
        }
    }
}

private struct MapLadybug: View {
    let board: CGSize
    let unit: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var phase
    @State private var perch = CGPoint(x: 0.26, y: 0.91)
    @State private var facing: CGFloat = 1
    @State private var leg: Leg?

    private struct Leg {
        let start: Date
        let from: CGPoint
        let to: CGPoint
        let duration: Double
        let lift: CGFloat
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 24, paused: leg == nil)) { frame in
            let time = leg.map { min(1, max(0, frame.date.timeIntervalSince($0.start) / $0.duration)) } ?? 0
            let arc = sin(time * .pi)
            let lift = (leg?.lift ?? 0) * arc
            let point = leg.map {
                CGPoint(x: $0.from.x + ($0.to.x - $0.from.x) * time,
                        y: $0.from.y + ($0.to.y - $0.from.y) * time)
            } ?? perch
            let step = leg?.lift == 0 ? sin(time * 34) * arc : 0
            Image("East-GardenLadybug").resizable().scaledToFit()
                .frame(width: 30 * unit, height: 27 * unit)
                .background(alignment: .topLeading) {
                    if lift > 1 {
                        Image("East-BeeWing").resizable().scaledToFit()
                            .frame(width: 21 * unit, height: 15 * unit)
                            .rotationEffect(.degrees(44 * sin(time * 190)), anchor: .bottomTrailing)
                            .offset(x: -6 * unit, y: -2 * unit)
                    }
                }
                .scaleEffect(x: facing, y: 1)
                .rotationEffect(.degrees(step * 3))
                .position(x: board.width * point.x, y: board.height * point.y - (lift + 2 * abs(step)) * unit)
        }
        .frame(width: board.width, height: board.height)
        .task(id: !reduceMotion && phase == .active) {
            guard !reduceMotion, phase == .active else { return }
            await roam()
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func roam() async {
        defer { leg = nil }
        do {
            while !Task.isCancelled {
                try await Task.sleep(for: .seconds(Double.random(in: 1.4...3.8)))
                let flies = Bool.random()
                let direction: CGFloat = perch.x < 0.22 ? 1 : (perch.x > 0.77 ? -1 : (Bool.random() ? 1 : -1))
                let distance: CGFloat = flies ? .random(in: 0.14...0.32) : .random(in: 0.05...0.11)
                let target = CGPoint(x: min(0.89, max(0.11, perch.x + direction * distance)),
                                     y: .random(in: 0.90...0.97))
                let duration = flies ? Double.random(in: 1.4...2.7) : Double.random(in: 3...5.2)
                facing = direction
                leg = Leg(start: .now, from: perch, to: target, duration: duration,
                          lift: flies ? .random(in: 30...74) : 0)
                try await Task.sleep(for: .seconds(duration))
                perch = target
                leg = nil
            }
        } catch { return }
    }
}

/// Decorative movements stay along the edge of each activity's play area.
struct FarmCritterView: View {
    let game: EastGame
    let unit: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var phase
    @State private var start = Date()

    var body: some View {
        Group {
            if game == .ducklings {
                FishJumpView(unit: unit)
            } else if game == .bunny {
                TimelineView(.animation(minimumInterval: 1 / 24, paused: reduceMotion || phase != .active)) { time in
                    let elapsed = reduceMotion ? 0 : max(0, time.date.timeIntervalSince(start))
                    let clock = elapsed.truncatingRemainder(dividingBy: 44)
                    let outward = clock < 22
                    let walking = min(20, max(0, clock.truncatingRemainder(dividingBy: 22) - 1))
                    let step = walking - floor(walking)
                    let distance = (floor(walking) + step * step * (3 - 2 * step)) * 25
                    let frame = ["Reach", "Pull", "Arch", "Extend"][min(3, Int(step * 4))]
                    Image("East-BunnyCaterpillar" + frame).resizable().scaledToFit()
                        .frame(width: 56 * unit, height: 43 * unit, alignment: .bottom)
                        .scaleEffect(x: outward ? 1 : -1, y: 1)
                        .position(x: (outward ? 260 + distance : 760 - distance) * unit,
                                  y: (560 - 7 * sin(distance / 155)) * unit)
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

struct BunnySkyClouds: View {
    var body: some View {
        GeometryReader { geometry in
            if FarmMapFormat(viewport: geometry.size) != .tablet {
                Canvas { context, size in
                    let unit = min(size.width / 1024, size.height / 640)
                    for (x, y, scale) in [(0.26, 0.081, 1.0), (0.53, 0.11, 0.72), (0.76, 0.068, 0.9)] {
                        let center = CGPoint(x: size.width * x, y: size.height * y)
                        let u = unit * scale
                        let cloud = Path { path in
                            for (dx, dy, w, h) in [(-40.0, 5.0, 46.0, 22.0), (-18, -5, 37, 31), (5, -9, 43, 37), (31, 3, 48, 27), (0, 10, 92, 21)] {
                                path.addEllipse(in: CGRect(x: center.x + (dx - w / 2) * u,
                                                           y: center.y + (dy - h / 2) * u, width: w * u, height: h * u))
                            }
                        }
                        context.fill(cloud, with: .linearGradient(
                            Gradient(colors: [.white, Color(red: 0.73, green: 0.89, blue: 0.97)]),
                            startPoint: CGPoint(x: center.x, y: center.y - 19 * u),
                            endPoint: CGPoint(x: center.x, y: center.y + 22 * u)))
                    }
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

struct SceneryFlowerBee: View {
    let game: EastGame
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var phase
    @State private var start = Date()

    var body: some View {
        GeometryReader { geometry in
            let format = FarmMapFormat(viewport: geometry.size)
            let artHeight: CGFloat = switch format { case .wide: 294; case .tablet: 480; case .original: 400 }
            let sx = geometry.size.width / 640, sy = geometry.size.height / artHeight
            let scale = format == .original ? min(sx, sy) : max(sx, sy)
            let origin = CGPoint(x: (geometry.size.width - 640 * scale) / 2,
                                 y: (geometry.size.height - artHeight * scale) / 2)
            let locations = flowers(format)
            TimelineView(.animation(minimumInterval: 1 / 30, paused: reduceMotion || phase != .active)) { frame in
                let elapsed = reduceMotion ? 0 : max(0, frame.date.timeIntervalSince(start))
                let clock = elapsed.truncatingRemainder(dividingBy: Double(locations.count) * 5.2)
                let index = min(locations.count - 1, Int(clock / 5.2))
                let from = locations[index], to = locations[(index + 1) % locations.count]
                let time = min(1, max(0, (clock - Double(index) * 5.2 - 4) / 1.2))
                let t = time * time * (3 - 2 * time)
                let lift = sin(t * .pi)
                let facing: CGFloat = to.x > from.x ? 1 : -1
                Image("East-BeeResting").resizable().scaledToFit()
                    .frame(width: 14 * scale, height: 13 * scale)
                    .background(alignment: .topLeading) {
                        if lift > 0.02 {
                            Image("East-BeeWing").resizable().scaledToFit()
                                .frame(width: 12 * scale, height: 10 * scale)
                                .rotationEffect(.degrees(sin(elapsed * 84) * 32), anchor: .bottomTrailing)
                                .offset(x: -3 * scale, y: -2 * scale)
                        }
                    }
                    .scaleEffect(x: facing, y: 1)
                    .rotationEffect(.degrees(facing * 13 * lift))
                    .position(x: origin.x + (from.x + (to.x - from.x) * t) * scale,
                              y: origin.y + (from.y + (to.y - from.y) * t - 5 - 19 * lift) * scale)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func flowers(_ format: FarmMapFormat) -> [CGPoint] {
        let points: [(CGFloat, CGFloat)] = switch (game, format) {
        case (.bunny, .wide): [(568, 259), (601, 246), (621, 258)]
        case (.bunny, .tablet): [(550, 429), (593, 409), (614, 427)]
        case (.bunny, .original): [(560, 365), (598, 347), (620, 363)]
        case (_, .wide): [(577, 237), (609, 246), (581, 256)]
        case (_, .tablet): [(554, 444), (578, 421), (609, 435)]
        case (_, .original): [(585, 364), (613, 374)]
        }
        return points.map { CGPoint(x: $0.0, y: $0.1) }
    }
}

private struct FishJumpView: View {
    let unit: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var phase
    @State private var jump: Jump?

    private struct Jump {
        let start: Date
        let landing: CGPoint
        let direction: CGFloat
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: jump == nil)) { time in
            if let jump {
                let elapsed = max(0, time.date.timeIntervalSince(jump.start))
                if elapsed < 0.9 {
                    let p = elapsed / 0.9
                    Image("East-Fish").resizable().scaledToFit()
                        .frame(width: 60 * unit, height: 53 * unit)
                        .scaleEffect(x: jump.direction, y: 1)
                        .rotationEffect(.degrees(jump.direction * (-32 + p * 76)))
                        .opacity(min(1, min(p, 1 - p) * 8))
                        .position(x: (jump.landing.x - jump.direction * 96 * (1 - p)) * unit,
                                  y: (jump.landing.y - 230 * p * (1 - p)) * unit)
                } else if elapsed < 1.4 {
                    splash(at: jump.landing, progress: (elapsed - 0.9) / 0.5)
                }
            }
        }
        .task(id: phase == .active && !reduceMotion) {
            guard phase == .active, !reduceMotion else { return }
            await runJumps()
        }
    }

    private func runJumps() async {
        let landings = [CGPoint(x: 504, y: 411), CGPoint(x: 584, y: 432),
                        CGPoint(x: 537, y: 452), CGPoint(x: 476, y: 431)]
        var previous: CGPoint?
        var delay = Double.random(in: 15...20)
        defer { jump = nil }
        do {
            while !Task.isCancelled {
                try await Task.sleep(for: .seconds(delay))
                guard let landing = landings.filter({ $0 != previous }).randomElement() else { return }
                previous = landing
                jump = Jump(start: .now, landing: landing, direction: landing.x < 510 ? -1 : 1)
                try await Task.sleep(for: .milliseconds(900))
                AudioManager.shared.playAmbientEffect("fish-splash", volume: 0.44)
                try await Task.sleep(for: .milliseconds(500))
                jump = nil
                delay = Double.random(in: 15...20) - 1.4
            }
        } catch { return }
    }

    private func splash(at point: CGPoint, progress: Double) -> some View {
        ZStack {
            Ellipse().strokeBorder(.white.opacity((1 - progress) * 0.85), lineWidth: 2 * unit)
                .frame(width: (16 + 62 * progress) * unit, height: (5 + 16 * progress) * unit)
                .position(x: point.x * unit, y: point.y * unit)
            ForEach(0..<7) { index in
                let side = Double(index - 3)
                let lift = sin(progress * .pi) * (32 - abs(side) * 5)
                Capsule().fill(.white.opacity(1 - progress))
                    .frame(width: 4 * unit, height: 8 * unit)
                    .rotationEffect(.degrees(side * 12))
                    .position(x: (point.x + side * (3 + 14 * progress)) * unit,
                              y: (point.y - 5 - lift) * unit)
            }
        }
    }
}

enum FenceArtwork {
    static let postPositions: [CGFloat] = [-247, -120, 7, 123, 242, 369, 496, 623, 750, 877, 1004, 1131, 1258]
    static let postY: CGFloat = 354
    static let postHeight: CGFloat = 119
    static let perchPosts: [CGFloat] = [123, 877, 1004, 7]
}

struct FarmGameBirdView: View {
    let game: EastGame
    let paused: Bool
    @State private var scene = SKScene()

    var body: some View {
        GeometryReader { geometry in
            SpriteView(scene: scene, isPaused: paused, options: [.allowsTransparency])
                .onChange(of: geometry.size, initial: true) { _, viewport in
                    let unit = min(viewport.width / 1024, viewport.height / 640)
                    guard unit > 0 else { return }
                    let size = CGSize(width: viewport.width / unit, height: viewport.height / unit)
                    let dx = (size.width - 1024) / 2
                    let dy = (size.height - 640) / 2
                    let isFence = game == .fence
                    let birdScale: CGFloat = 0.78
                    let perchY = 640 - (FenceArtwork.postY - FenceArtwork.postHeight / 2) + 17 * birdScale
                    let ground: [CGPoint] = isFence
                        ? FenceArtwork.perchPosts.filter { (20...(size.width - 20)).contains($0 + dx) }
                            .map { CGPoint(x: $0, y: perchY) }
                        : [CGPoint(x: 253, y: 436), CGPoint(x: 765, y: 431), CGPoint(x: 898, y: 432), CGPoint(x: 336, y: 432)]
                    let perches = ground.map { CGPoint(x: $0.x + dx, y: $0.y + dy) }
                    scene.removeAllChildren()
                    scene.size = size
                    scene.backgroundColor = .clear
                    scene.scaleMode = .aspectFit
                    let bird = FarmBirdArtwork.wander(west: perches, atScale: birdScale,
                                                      perchPause: isFence ? 12...22 : 3...8,
                                                      excursionRange: isFence ? nil : -110...(size.width + 110)) {
                        AudioManager.shared.playAmbientEffect("bird", volume: 0.38)
                    }
                    // Center the feet on the post, including when the bird turns around.
                    if isFence { bird.children.forEach { $0.position.x += 4 } }
                    scene.addChild(bird)
                }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
