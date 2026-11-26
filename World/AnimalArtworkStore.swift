import SpriteKit
import UIKit
import OSLog

/// Shared atlas and individual illustrations for SpriteKit and SwiftUI. All artwork is bundled.
@MainActor enum AnimalArtworkStore {
    private static let logger = Logger(subsystem: "nl.mijnkleineboerderij.app", category: "Artwork")
    private static let catalog: AnimalArtworkCatalog? = {
        do {
            guard let url = Bundle.main.url(forResource: "animal-artwork", withExtension: "json") else {
                throw CocoaError(.fileNoSuchFile)
            }
            return try AnimalArtworkCatalog.load(data: Data(contentsOf: url))
        } catch {
            logger.error("Could not load animal artwork: \(error.localizedDescription, privacy: .public)")
            return nil
        }
    }()
    private static let atlasImage: UIImage? = catalog.flatMap { UIImage(named: $0.image) }
    private static let atlasTexture: SKTexture? = atlasImage.map { SKTexture(image: $0) }
    private static var textures: [String: SKTexture] = [:]
    private static var images: [String: UIImage] = [:]

    static func texture(for reference: String) -> SKTexture? {
        if let texture = textures[reference] { return texture }
        if catalog?.individualImages?[reference] != nil, let image = image(for: reference) {
            let texture = SKTexture(image: image)
            texture.filteringMode = .linear
            textures[reference] = texture
            return texture
        }
        guard let atlasTexture, let region = catalog?.textureRegion(for: reference) else { return nil }
        let texture = SKTexture(rect: region, in: atlasTexture)
        texture.filteringMode = .linear
        textures[reference] = texture
        return texture
    }

    static func image(for reference: String) -> UIImage? {
        if let image = images[reference] { return image }
        if let assetName = catalog?.individualImages?[reference], let image = UIImage(named: assetName) {
            images[reference] = image
            return image
        }
        guard let atlas = atlasImage?.cgImage, let region = catalog?.textureRegion(for: reference) else { return nil }
        let rect = CGRect(x: region.minX * CGFloat(atlas.width),
                          y: (1 - region.maxY) * CGFloat(atlas.height),
                          width: region.width * CGFloat(atlas.width),
                          height: region.height * CGFloat(atlas.height)).integral
        guard let cropped = atlas.cropping(to: rect) else { return nil }
        let image = UIImage(cgImage: cropped)
        images[reference] = image
        return image
    }
}
