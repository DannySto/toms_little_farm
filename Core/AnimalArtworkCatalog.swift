import Foundation
import CoreGraphics

/// Grid coordinates start at the top-left of the source illustration sheet.
public struct AnimalArtworkCatalog: Decodable, Sendable {
    public struct Cell: Decodable, Sendable {
        public let column: Int
        public let row: Int
    }
    public let image: String
    public let columns: Int
    public let rows: Int
    public let animals: [String: Cell]
    /// Standalone illustrations share rendering and animation with the atlas animals.
    public let individualImages: [String: String]?

    public static func load(data: Data) throws -> AnimalArtworkCatalog {
        let catalog = try JSONDecoder().decode(Self.self, from: data)
        guard !catalog.image.isEmpty, catalog.columns > 0, catalog.rows > 0,
              !catalog.animals.isEmpty,
              catalog.animals.values.allSatisfy({
                  (0..<catalog.columns).contains($0.column) && (0..<catalog.rows).contains($0.row)
              }) else { throw CocoaError(.fileReadCorruptFile) }
        let cells = catalog.animals.values.map { $0.row * catalog.columns + $0.column }
        guard Set(cells).count == cells.count else { throw CocoaError(.fileReadCorruptFile) }
        return catalog
    }

    /// SpriteKit texture coordinates start at the bottom-left.
    public func textureRegion(for reference: String) -> CGRect? {
        guard let cell = animals[reference] else { return nil }
        let width = 1 / CGFloat(columns), height = 1 / CGFloat(rows)
        return CGRect(x: CGFloat(cell.column) * width,
                      y: 1 - CGFloat(cell.row + 1) * height, width: width, height: height)
    }
}
