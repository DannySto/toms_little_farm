import SpriteKit

/// Species-specific storybook artwork; the scene still owns interaction and gameplay.
@MainActor enum AnimalRenderer {
    static func make(_ animal: Animal, size: CGFloat, language: FarmLanguage) -> SKNode {
        let root = SKNode()
        let shadow = SKShapeNode(ellipseOf: CGSize(width: size * 0.6, height: size * 0.06))
        shadow.fillColor = SKColor.black.withAlphaComponent(0.10)
        shadow.strokeColor = .clear
        shadow.position.y = -size * 0.41
        shadow.zPosition = -1
        root.addChild(shadow)

        if let texture = AnimalArtworkStore.texture(for: animal.illustration) {
            let sprite = SKSpriteNode(texture: texture, size: CGSize(width: size, height: size))
            root.addChild(sprite)
            let inhale = SKAction.scaleY(to: 1.012, duration: animal.idleDuration)
            let exhale = SKAction.scaleY(to: 1, duration: animal.idleDuration)
            inhale.timingMode = .easeInEaseOut
            exhale.timingMode = .easeInEaseOut
            sprite.run(.repeatForever(.sequence([inhale, exhale])))
        } else {
            // A readable fallback for an incomplete custom content package, without a crash.
            let label = SKLabelNode(fontNamed: "AvenirNext-Bold")
            label.text = animal.name(in: language)
            label.fontSize = 26
            label.fontColor = .darkGray
            root.addChild(label)
        }

        let hit = SKShapeNode(rectOf: CGSize(width: max(170, size * 0.94), height: max(170, size * 0.94)))
        hit.fillColor = .white
        hit.strokeColor = .clear
        hit.alpha = 0.001
        hit.zPosition = -2
        root.addChild(hit)
        return root
    }

}
