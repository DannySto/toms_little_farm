import SpriteKit

@MainActor enum EggGameArtwork {
    static func egg(color: EggColor, height: CGFloat = 84) -> SKNode {
        let root = SKNode()
        let target = SKShapeNode(rectOf: CGSize(width: 72, height: 92))
        target.fillColor = SKColor.white.withAlphaComponent(0.001)
        target.strokeColor = .clear
        target.zPosition = -1
        root.addChild(target)
        let outline = CGMutablePath()
        outline.move(to: CGPoint(x: 0, y: 42))
        outline.addCurve(to: CGPoint(x: -29, y: -15), control1: CGPoint(x: -14, y: 42), control2: CGPoint(x: -29, y: 7))
        outline.addCurve(to: CGPoint(x: 29, y: -15), control1: CGPoint(x: -29, y: -51), control2: CGPoint(x: 29, y: -51))
        outline.addCurve(to: CGPoint(x: 0, y: 42), control1: CGPoint(x: 29, y: 7), control2: CGPoint(x: 14, y: 42))
        outline.closeSubpath()
        let shell = SKShapeNode(path: outline)
        shell.fillColor = color == .white
            ? SKColor(red: 1, green: 0.98, blue: 0.90, alpha: 1)
            : SKColor(red: 0.63, green: 0.32, blue: 0.13, alpha: 1)
        shell.strokeColor = SKColor(red: 0.29, green: 0.16, blue: 0.08, alpha: 1)
        shell.lineWidth = 3
        root.addChild(shell)
        let highlight = SKShapeNode(ellipseOf: CGSize(width: 11, height: 24))
        highlight.position = CGPoint(x: -10, y: 13)
        highlight.zPosition = 1
        highlight.zRotation = -0.25
        highlight.fillColor = SKColor.white.withAlphaComponent(color == .white ? 0.75 : 0.35)
        highlight.strokeColor = .clear
        root.addChild(highlight)
        root.setScale(height / 84)
        return root
    }

    static func basket() -> SKNode {
        let root = SKNode()
        let art = SKSpriteNode(imageNamed: "WickerBasket")
        art.size = CGSize(width: 240, height: 220)
        root.addChild(art)
        return root
    }

    static func fill(_ basket: SKNode, color: EggColor, count: Int) {
        basket.childNode(withName: "contents")?.removeFromParent()
        let contents = SKNode()
        contents.name = "contents"
        contents.zPosition = 1
        for index in 0..<count {
            let egg = egg(color: color, height: 39)
            let offset = CGFloat(index) - CGFloat(count - 1) / 2
            egg.position = CGPoint(x: offset * 29, y: index.isMultiple(of: 2) ? -9 : -5)
            egg.zRotation = -offset * 0.10
            contents.addChild(egg)
        }
        basket.addChild(contents)
    }
}

@MainActor enum GardenArtwork {
    static func seedDish() -> SKNode {
        let dish = SKShapeNode(ellipseOf: CGSize(width: 178, height: 112))
        dish.fillColor = SKColor(red: 0.78, green: 0.38, blue: 0.20, alpha: 1)
        dish.strokeColor = SKColor(red: 0.48, green: 0.23, blue: 0.12, alpha: 1)
        dish.lineWidth = 4
        let inside = SKShapeNode(ellipseOf: CGSize(width: 162, height: 94))
        inside.position.y = 5
        inside.fillColor = SKColor(red: 1, green: 0.86, blue: 0.63, alpha: 1)
        inside.strokeColor = SKColor(red: 0.92, green: 0.63, blue: 0.35, alpha: 1)
        inside.lineWidth = 5
        dish.addChild(inside)
        return dish
    }

    static func seed() -> SKNode {
        // A generous invisible target keeps individual seeds easy to pick up.
        let root = SKShapeNode(ellipseOf: CGSize(width: 56, height: 36))
        root.fillColor = .white.withAlphaComponent(0.001); root.strokeColor = .clear
        let outline = CGMutablePath()
        outline.move(to: CGPoint(x: -18, y: -7))
        outline.addCurve(to: CGPoint(x: 19, y: 9), control1: CGPoint(x: -19, y: 18), control2: CGPoint(x: 10, y: 20))
        outline.addCurve(to: CGPoint(x: -18, y: -7), control1: CGPoint(x: 15, y: -15), control2: CGPoint(x: -7, y: -20))
        let body = SKShapeNode(path: outline)
        body.fillColor = SKColor(red: 0.57, green: 0.30, blue: 0.12, alpha: 1)
        body.strokeColor = SKColor(red: 0.32, green: 0.16, blue: 0.06, alpha: 1)
        body.lineWidth = 2
        root.addChild(body)
        let seam = CGMutablePath()
        seam.move(to: CGPoint(x: -11, y: -7)); seam.addQuadCurve(to: CGPoint(x: 13, y: 9), control: CGPoint(x: -2, y: 6))
        let highlight = SKShapeNode(path: seam)
        highlight.strokeColor = SKColor(red: 0.89, green: 0.65, blue: 0.34, alpha: 1)
        highlight.lineWidth = 2
        root.addChild(highlight)
        return root
    }

    static func wateringCan() -> SKNode {
        let root = SKNode()
        let yellow = SKColor(red: 1, green: 0.80, blue: 0.12, alpha: 1)
        // Rounded silhouette, broad rose and bold outline from the reference illustration.
        func shape(_ path: CGPath, fill: SKColor = .clear, width: CGFloat = 4) -> SKShapeNode {
            let node = SKShapeNode(path: path)
            node.fillColor = fill; node.strokeColor = .black; node.lineWidth = width
            root.addChild(node)
            return node
        }
        let handlePath = CGMutablePath()
        handlePath.move(to: CGPoint(x: -2, y: 25))
        handlePath.addCurve(to: CGPoint(x: 42, y: -2),
                            control1: CGPoint(x: 63, y: 80), control2: CGPoint(x: 73, y: 17))
        _ = shape(handlePath, width: 14)
        let handleInset = SKShapeNode(path: handlePath)
        handleInset.strokeColor = yellow; handleInset.lineWidth = 7
        root.addChild(handleInset)
        let body = CGMutablePath()
        body.move(to: CGPoint(x: -30, y: 25))
        body.addLine(to: CGPoint(x: 26, y: 12))
        body.addQuadCurve(to: CGPoint(x: 37, y: -31), control: CGPoint(x: 50, y: -25))
        body.addQuadCurve(to: CGPoint(x: -27, y: -40), control: CGPoint(x: 0, y: -51))
        body.addQuadCurve(to: CGPoint(x: -40, y: -23), control: CGPoint(x: -39, y: -38))
        body.closeSubpath()
        _ = shape(body, fill: yellow)
        let opening = SKShapeNode(ellipseOf: CGSize(width: 61, height: 24))
        opening.position = CGPoint(x: -3, y: 20); opening.zRotation = -0.23
        opening.fillColor = yellow; opening.strokeColor = .black; opening.lineWidth = 4
        root.addChild(opening)
        let hole = SKShapeNode(ellipseOf: CGSize(width: 43, height: 11))
        hole.fillColor = .black; hole.strokeColor = .clear; opening.addChild(hole)
        let spout = CGMutablePath()
        spout.move(to: CGPoint(x: -25, y: -27))
        spout.addQuadCurve(to: CGPoint(x: -40, y: -9), control: CGPoint(x: -43, y: -28))
        spout.addLine(to: CGPoint(x: -66, y: 22))
        spout.addLine(to: CGPoint(x: -78, y: 13))
        spout.addLine(to: CGPoint(x: -44, y: -34))
        spout.closeSubpath()
        _ = shape(spout, fill: yellow)
        let rose = SKShapeNode(ellipseOf: CGSize(width: 23, height: 39))
        rose.position = CGPoint(x: -74, y: 22); rose.zRotation = -0.65
        rose.fillColor = yellow; rose.strokeColor = .black; rose.lineWidth = 4
        root.addChild(rose)
        for point in [CGPoint(x: 0, y: 11), CGPoint(x: -5, y: 3), CGPoint(x: 5, y: -3), CGPoint(x: 0, y: -11)] {
            let hole = SKShapeNode(circleOfRadius: 2)
            hole.fillColor = .black; hole.strokeColor = .clear; hole.position = point
            rose.addChild(hole)
        }
        let shine = SKShapeNode(rectOf: CGSize(width: 5, height: 30), cornerRadius: 2)
        shine.position = CGPoint(x: 24, y: -14); shine.zRotation = -0.2
        shine.fillColor = .white; shine.strokeColor = .clear; root.addChild(shine)
        return root
    }

    static func plant() -> SKNode {
        let root = SKNode()
        let stem = SKShapeNode(rectOf: CGSize(width: 7, height: 80), cornerRadius: 3)
        stem.position.y = 35; stem.fillColor = .systemGreen; stem.strokeColor = .clear
        root.addChild(stem)
        for (x, y, angle): (CGFloat, CGFloat, CGFloat) in [(-19, 28, -0.8), (19, 45, 0.8), (-17, 65, -0.8)] {
            let leaf = SKShapeNode(ellipseOf: CGSize(width: 24, height: 42))
            leaf.position = CGPoint(x: x, y: y); leaf.zRotation = angle
            leaf.fillColor = SKColor(red: 0.35, green: 0.75, blue: 0.20, alpha: 1)
            leaf.strokeColor = .systemGreen; leaf.lineWidth = 2
            root.addChild(leaf)
        }
        return root
    }

    static func sun() -> SKNode {
        let root = SKNode()
        let rays = SKNode()
        root.addChild(rays)
        for i in 0..<12 {
            let angle = CGFloat(i) * .pi / 6
            let ray = SKShapeNode(rectOf: CGSize(width: 12, height: 25), cornerRadius: 6)
            ray.position = CGPoint(x: sin(angle) * 45, y: cos(angle) * 45)
            ray.zRotation = -angle
            ray.fillColor = .systemYellow; ray.strokeColor = .systemOrange; ray.lineWidth = 2
            rays.addChild(ray)
        }
        rays.run(.repeatForever(.rotate(byAngle: .pi * 2, duration: 40)))
        let face = SKShapeNode(circleOfRadius: 37)
        face.fillColor = .systemYellow; face.strokeColor = .systemOrange; face.lineWidth = 3
        root.addChild(face)
        for x in [-13, 13] {
            let eye = SKShapeNode(ellipseOf: CGSize(width: 5, height: 8))
            eye.position = CGPoint(x: x, y: 7); eye.fillColor = .brown; eye.strokeColor = .clear
            face.addChild(eye)
        }
        let path = CGMutablePath()
        path.move(to: CGPoint(x: -16, y: -6))
        path.addQuadCurve(to: CGPoint(x: 16, y: -6), control: CGPoint(x: 0, y: -29))
        let smile = SKShapeNode(path: path)
        smile.strokeColor = .brown; smile.lineWidth = 3; smile.alpha = 0
        face.addChild(smile)
        smile.run(.repeatForever(.sequence([.wait(forDuration: 3), .fadeIn(withDuration: 0.5),
                                            .wait(forDuration: 2.5), .fadeOut(withDuration: 0.5)])))
        return root
    }
}

@MainActor enum BarnMenuArtwork {
    static func milkBowl() -> SKNode {
        let root = SKNode()
        let outline = SKColor(red: 0.10, green: 0.17, blue: 0.36, alpha: 1)
        let profile = CGMutablePath()
        profile.move(to: CGPoint(x: -36, y: 11))
        profile.addLine(to: CGPoint(x: -42, y: -16))
        profile.addCurve(to: CGPoint(x: 42, y: -16),
                         control1: CGPoint(x: -41, y: -35), control2: CGPoint(x: 41, y: -35))
        profile.addLine(to: CGPoint(x: 36, y: 11))
        profile.closeSubpath()
        let body = SKShapeNode(path: profile)
        body.fillColor = SKColor(red: 0.02, green: 0.50, blue: 0.84, alpha: 1)
        body.strokeColor = outline
        body.lineWidth = 3
        root.addChild(body)

        let reflection = SKShapeNode(ellipseOf: CGSize(width: 10, height: 26))
        reflection.fillColor = SKColor(red: 0.30, green: 0.76, blue: 0.97, alpha: 0.7)
        reflection.strokeColor = .clear
        reflection.position = CGPoint(x: -28, y: -11)
        reflection.zRotation = -0.16
        reflection.zPosition = 1
        root.addChild(reflection)

        let rim = SKShapeNode(ellipseOf: CGSize(width: 74, height: 27))
        rim.fillColor = SKColor(red: 0.20, green: 0.66, blue: 0.94, alpha: 1)
        rim.strokeColor = outline
        rim.lineWidth = 3
        rim.position.y = 11
        rim.zPosition = 2
        root.addChild(rim)

        let milk = SKShapeNode(ellipseOf: CGSize(width: 61, height: 17))
        milk.fillColor = SKColor(red: 1.0, green: 0.99, blue: 0.95, alpha: 1)
        milk.strokeColor = SKColor(red: 0.30, green: 0.52, blue: 0.72, alpha: 1)
        milk.lineWidth = 2
        milk.position.y = 1
        milk.zPosition = 1
        rim.addChild(milk)
        return root
    }


    static func mouse() -> SKNode {
        let root = SKNode()
        let fur = SKColor(red: 0.53, green: 0.47, blue: 0.42, alpha: 1)
        let outline = SKColor(red: 0.30, green: 0.26, blue: 0.23, alpha: 1)
        let tailPath = CGMutablePath()
        tailPath.move(to: CGPoint(x: -19, y: 8))
        tailPath.addCurve(to: CGPoint(x: -56, y: 12), control1: CGPoint(x: -42, y: 1), control2: CGPoint(x: -49, y: 30))
        let tail = SKShapeNode(path: tailPath)
        tail.strokeColor = .systemPink.withAlphaComponent(0.7); tail.lineWidth = 3
        root.addChild(tail)
        tail.name = "ambientMouseTail"
        for x in [-12, 13] {
            let foot = SKShapeNode(ellipseOf: CGSize(width: 11, height: 5))
            foot.position = CGPoint(x: x, y: 0); foot.fillColor = outline; foot.strokeColor = .clear
            root.addChild(foot)
            foot.name = x < 0 ? "ambientMouseBackFoot" : "ambientMouseFrontFoot"
        }
        let body = SKShapeNode(ellipseOf: CGSize(width: 47, height: 27))
        body.position.y = 13; body.fillColor = fur; body.strokeColor = outline; body.lineWidth = 2
        root.addChild(body)
        let head = SKShapeNode(ellipseOf: CGSize(width: 26, height: 22))
        head.position = CGPoint(x: 23, y: 14); head.fillColor = fur; head.strokeColor = outline; head.lineWidth = 2
        root.addChild(head)
        let ear = SKShapeNode(circleOfRadius: 9)
        ear.position = CGPoint(x: 16, y: 29); ear.fillColor = fur; ear.strokeColor = outline; ear.lineWidth = 2
        root.addChild(ear)
        let inner = SKShapeNode(circleOfRadius: 5)
        inner.fillColor = .systemPink.withAlphaComponent(0.55); inner.strokeColor = .clear
        ear.addChild(inner)
        let eye = SKShapeNode(circleOfRadius: 2.5)
        eye.position = CGPoint(x: 27, y: 19); eye.fillColor = .black; eye.strokeColor = .clear
        root.addChild(eye)
        let nose = SKShapeNode(circleOfRadius: 3)
        nose.position = CGPoint(x: 37, y: 14); nose.fillColor = .systemPink; nose.strokeColor = .clear
        root.addChild(nose)
        for y in [10, 16] {
            let path = CGMutablePath()
            path.move(to: CGPoint(x: 30, y: 13)); path.addLine(to: CGPoint(x: 44, y: y))
            let whisker = SKShapeNode(path: path)
            whisker.strokeColor = outline; whisker.lineWidth = 1
            root.addChild(whisker)
        }
        return root
    }

    static func icon(for activity: Activity) -> SKNode {
        let root = SKNode()
        let target = SKShapeNode(rectOf: CGSize(width: 210, height: 190), cornerRadius: 30)
        target.fillColor = .white.withAlphaComponent(0.001)
        target.strokeColor = .clear
        root.addChild(target)
        if activity == .sounds {
            let earPath = CGMutablePath()
            earPath.move(to: CGPoint(x: -24, y: -54))
            earPath.addCurve(to: CGPoint(x: 1, y: -28), control1: CGPoint(x: 0, y: -65), control2: CGPoint(x: -4, y: -42))
            earPath.addCurve(to: CGPoint(x: 28, y: 25), control1: CGPoint(x: 5, y: -10), control2: CGPoint(x: 34, y: -2))
            earPath.addCurve(to: CGPoint(x: -48, y: 26), control1: CGPoint(x: 38, y: 84), control2: CGPoint(x: -55, y: 88))
            earPath.addCurve(to: CGPoint(x: -24, y: -54), control1: CGPoint(x: -50, y: 0), control2: CGPoint(x: -47, y: -49))
            let ear = SKShapeNode(path: earPath)
            ear.fillColor = SKColor(red: 1, green: 0.79, blue: 0.49, alpha: 1)
            ear.strokeColor = SKColor(red: 0.64, green: 0.35, blue: 0.16, alpha: 1)
            ear.lineWidth = 5
            root.addChild(ear)
            let innerPath = CGMutablePath()
            innerPath.move(to: CGPoint(x: -30, y: 18))
            innerPath.addCurve(to: CGPoint(x: 9, y: 25), control1: CGPoint(x: -33, y: 53), control2: CGPoint(x: 16, y: 56))
            innerPath.addQuadCurve(to: CGPoint(x: -14, y: -10), control: CGPoint(x: 10, y: 7))
            innerPath.addQuadCurve(to: CGPoint(x: -19, y: -29), control: CGPoint(x: -30, y: -5))
            let inner = SKShapeNode(path: innerPath)
            inner.strokeColor = ear.strokeColor; inner.lineWidth = 5
            root.addChild(inner)
            for i in 0..<3 {
                let path = CGMutablePath()
                let x = CGFloat(43 + i * 17)
                let height = CGFloat(17 + i * 13)
                path.move(to: CGPoint(x: x, y: -height))
                path.addQuadCurve(to: CGPoint(x: x, y: height), control: CGPoint(x: x + 18, y: 0))
                let wave = SKShapeNode(path: path)
                wave.strokeColor = .systemTeal; wave.lineWidth = 6
                root.addChild(wave)
                wave.run(.repeatForever(.sequence([.fadeAlpha(to: 0.4, duration: 0.6), .fadeIn(withDuration: 0.6)])))
            }
            return root
        }

        let wood = SKColor(red: 0.66, green: 0.37, blue: 0.16, alpha: 1)
        let outline = SKColor(red: 0.35, green: 0.21, blue: 0.11, alpha: 1)
        let clean = activity == .care
        let handlePath = CGMutablePath()
        handlePath.move(to: CGPoint(x: -61, y: 15))
        handlePath.addCurve(to: CGPoint(x: 61, y: 15), control1: CGPoint(x: -80, y: 112), control2: CGPoint(x: 80, y: 112))
        let handle = SKShapeNode(path: handlePath)
        handle.strokeColor = outline; handle.lineWidth = 9
        root.addChild(handle)
        let bodyPath = CGMutablePath()
        bodyPath.move(to: CGPoint(x: -68, y: 24))
        bodyPath.addLine(to: CGPoint(x: -50, y: -62))
        bodyPath.addQuadCurve(to: CGPoint(x: 50, y: -62), control: CGPoint(x: 0, y: -80))
        bodyPath.addLine(to: CGPoint(x: 68, y: 24))
        bodyPath.closeSubpath()
        let body = SKShapeNode(path: bodyPath)
        body.fillColor = wood
        body.strokeColor = outline; body.lineWidth = 4
        root.addChild(body)
        do {
            for x in [-40, -20, 0, 20, 40] {
                let path = CGMutablePath()
                path.move(to: CGPoint(x: x, y: 20)); path.addLine(to: CGPoint(x: CGFloat(x) * 0.75, y: -62))
                let seam = SKShapeNode(path: path)
                seam.strokeColor = outline.withAlphaComponent(0.6); seam.lineWidth = 2
                root.addChild(seam)
            }
        }
        for y in [-44, 4] {
            let band = SKShapeNode(rectOf: CGSize(width: y == 4 ? 123 : 106, height: 9), cornerRadius: 3)
            band.position.y = CGFloat(y)
            band.fillColor = .darkGray
            band.strokeColor = .clear
            root.addChild(band)
        }
        let opening = SKShapeNode(ellipseOf: CGSize(width: 136, height: 34))
        opening.position.y = 24
        opening.fillColor = clean ? .systemCyan : SKColor(red: 0.90, green: 0.69, blue: 0.34, alpha: 1)
        opening.strokeColor = outline; opening.lineWidth = 4
        root.addChild(opening)
        if clean {
            for x in stride(from: -48, through: 48, by: 16) {
                let foam = SKShapeNode(circleOfRadius: CGFloat(10 + abs(x) % 7))
                foam.position = CGPoint(x: x, y: 28)
                foam.fillColor = .white; foam.strokeColor = .systemCyan; foam.lineWidth = 1
                root.addChild(foam)
            }
            for (i, point) in [CGPoint(x: 30, y: 46), CGPoint(x: 48, y: 69), CGPoint(x: 21, y: 88), CGPoint(x: -43, y: 64)].enumerated() {
                let bubble = SKShapeNode(circleOfRadius: CGFloat(9 + i % 2 * 4))
                bubble.position = point
                bubble.fillColor = .white.withAlphaComponent(0.8); bubble.strokeColor = .systemCyan; bubble.lineWidth = 2
                root.addChild(bubble)
                let glint = SKShapeNode(circleOfRadius: 3)
                glint.position = CGPoint(x: -3, y: 3); glint.fillColor = .white; glint.strokeColor = .clear
                bubble.addChild(glint)
                bubble.run(.repeatForever(.sequence([.group([.moveBy(x: 0, y: 8, duration: 1.3), .fadeAlpha(to: 0.5, duration: 1.3)]),
                    .group([.moveBy(x: 0, y: -8, duration: 1.3), .fadeIn(withDuration: 1.3)])])))
            }
        } else {
            for (symbol, x, y, angle): (String, CGFloat, CGFloat, CGFloat) in [
                ("🌽", -36, 43, -0.25), ("🥕", 0, 48, 0.25), ("🍎", 35, 36, 0)
            ] {
                let food = SKLabelNode(text: symbol)
                food.fontSize = 53; food.verticalAlignmentMode = .center
                food.position = CGPoint(x: x, y: y); food.zRotation = angle
                root.addChild(food)
            }
        }
        return root
    }
}

@MainActor enum TractorArtwork {
    static func vehicle() -> SKNode {
        let root = SKNode()
        func box(_ size: CGSize, _ position: CGPoint, _ color: SKColor, radius: CGFloat = 5) {
            let node = SKShapeNode(rectOf: size, cornerRadius: radius)
            node.position = position; node.fillColor = color; node.strokeColor = .darkGray; node.lineWidth = 2
            root.addChild(node)
        }
        box(CGSize(width: 104, height: 27), CGPoint(x: 4, y: 2), .systemRed)
        box(CGSize(width: 46, height: 49), CGPoint(x: -21, y: 29), .systemRed)
        box(CGSize(width: 31, height: 32), CGPoint(x: -19, y: 33), .systemCyan)
        box(CGSize(width: 59, height: 8), CGPoint(x: -21, y: 55), .systemRed)
        box(CGSize(width: 7, height: 27), CGPoint(x: 30, y: 29), .darkGray, radius: 2)
        box(CGSize(width: 9, height: 15), CGPoint(x: 54, y: 4), .systemYellow, radius: 2)
        for (x, y, radius): (CGFloat, CGFloat, CGFloat) in [(-35, -20, 28), (45, -31, 17)] {
            let wheel = SKShapeNode(circleOfRadius: radius)
            wheel.name = "wheel"; wheel.position = CGPoint(x: x, y: y)
            wheel.fillColor = SKColor(white: 0.16, alpha: 1); wheel.strokeColor = .black; wheel.lineWidth = 3
            root.addChild(wheel)
            let hub = SKShapeNode(circleOfRadius: radius * 0.48)
            hub.fillColor = .systemYellow; hub.strokeColor = .darkGray; hub.lineWidth = 2
            wheel.addChild(hub)
            for i in 0..<8 {
                let tread = SKShapeNode(rectOf: CGSize(width: 3, height: radius * 0.22), cornerRadius: 1)
                let angle = CGFloat(i) * .pi / 4
                tread.position = CGPoint(x: sin(angle) * radius * 0.8, y: cos(angle) * radius * 0.8)
                tread.zRotation = -angle; tread.fillColor = .gray; tread.strokeColor = .clear
                wheel.addChild(tread)
            }
        }
        return root
    }
    static func hayBale() -> SKNode {
        let bale = SKShapeNode(rectOf: CGSize(width: 64, height: 44), cornerRadius: 9)
        bale.fillColor = SKColor(red: 0.91, green: 0.69, blue: 0.22, alpha: 1)
        bale.strokeColor = .brown; bale.lineWidth = 2
        for row in 0..<7 {
            let straw = SKShapeNode(rectOf: CGSize(width: 55, height: 1.5))
            straw.position.y = CGFloat(row * 5 - 15)
            straw.fillColor = .systemYellow; straw.strokeColor = .clear
            bale.addChild(straw)
        }
        for x: CGFloat in [-18, 18] {
            let twine = SKShapeNode(rectOf: CGSize(width: 4, height: 44), cornerRadius: 1)
            twine.position.x = x; twine.fillColor = .brown; twine.strokeColor = .clear
            bale.addChild(twine)
        }
        return bale
    }

    static func trailer() -> SKNode {
        let root = SKNode()
        let hitch = SKShapeNode(rectOf: CGSize(width: 52, height: 7), cornerRadius: 2)
        hitch.position = CGPoint(x: 65, y: -9)
        hitch.fillColor = .darkGray; hitch.strokeColor = .black
        root.addChild(hitch)
        let bed = SKShapeNode(rectOf: CGSize(width: 105, height: 28), cornerRadius: 5)
        bed.fillColor = .systemGreen; bed.strokeColor = .darkGray; bed.lineWidth = 3
        root.addChild(bed)
        for x: CGFloat in [-33, 33] {
            let wheel = SKShapeNode(circleOfRadius: 19)
            wheel.name = "wheel"; wheel.position = CGPoint(x: x, y: -29)
            wheel.fillColor = .darkGray; wheel.strokeColor = .black; wheel.lineWidth = 3
            let hub = SKShapeNode(rectOf: CGSize(width: 21, height: 5), cornerRadius: 2)
            hub.fillColor = .systemYellow; hub.strokeColor = .clear
            wheel.addChild(hub); root.addChild(wheel)
        }
        return root
    }

    static func horn() -> SKNode {
        let root = SKShapeNode(rectOf: CGSize(width: 140, height: 90), cornerRadius: 20)
        root.fillColor = .white.withAlphaComponent(0.001); root.strokeColor = .clear
        let bulb = SKShapeNode(ellipseOf: CGSize(width: 50, height: 47))
        bulb.position.x = -36
        bulb.fillColor = SKColor(red: 0.90, green: 0.13, blue: 0.16, alpha: 1)
        bulb.strokeColor = SKColor(red: 0.59, green: 0.07, blue: 0.10, alpha: 1)
        bulb.lineWidth = 3
        root.addChild(bulb)
        let shine = SKShapeNode(ellipseOf: CGSize(width: 9, height: 19))
        shine.fillColor = .white.withAlphaComponent(0.32)
        shine.strokeColor = .clear
        shine.position = CGPoint(x: -11, y: 7)
        shine.zRotation = -0.46
        shine.zPosition = 1
        bulb.addChild(shine)

        let bellPath = CGMutablePath()
        bellPath.move(to: CGPoint(x: -17, y: -6))
        bellPath.addQuadCurve(to: CGPoint(x: 39, y: -26), control: CGPoint(x: 21, y: -7))
        bellPath.addLine(to: CGPoint(x: 39, y: 26))
        bellPath.addQuadCurve(to: CGPoint(x: -17, y: 6), control: CGPoint(x: 21, y: 7))
        bellPath.closeSubpath()
        let bell = SKShapeNode(path: bellPath)
        bell.fillColor = SKColor(red: 1, green: 0.79, blue: 0.23, alpha: 1)
        bell.strokeColor = SKColor(red: 0.79, green: 0.48, blue: 0.10, alpha: 1)
        bell.lineWidth = 3
        bell.zPosition = 1
        root.addChild(bell)

        let opening = SKShapeNode(ellipseOf: CGSize(width: 16, height: 52))
        opening.position.x = 39
        opening.fillColor = SKColor(red: 0.76, green: 0.47, blue: 0.10, alpha: 1)
        opening.strokeColor = SKColor(red: 1, green: 0.86, blue: 0.39, alpha: 1)
        opening.lineWidth = 4
        opening.zPosition = 2
        root.addChild(opening)
        let soundMarks = CGMutablePath()
        soundMarks.move(to: CGPoint(x: 53, y: 11))
        soundMarks.addLine(to: CGPoint(x: 63, y: 19))
        soundMarks.move(to: CGPoint(x: 55, y: 0))
        soundMarks.addLine(to: CGPoint(x: 68, y: 0))
        let rays = SKShapeNode(path: soundMarks)
        rays.strokeColor = .white
        rays.lineWidth = 3
        rays.lineCap = .round
        root.addChild(rays)
        return root
    }
}
