import Foundation
import CoreGraphics
import Testing
#if SWIFT_PACKAGE
@testable import FarmLogic
#else
@testable import MijnKleineBoerderij
#endif

struct ArtworkCatalogTests {
    private func catalog(
        image: String = "animals",
        columns: Int = 2,
        rows: Int = 2,
        animals: [String: [String: Int]] = ["cow": ["column": 0, "row": 0]]
    ) throws -> AnimalArtworkCatalog {
        let data = try JSONSerialization.data(withJSONObject: [
            "image": image, "columns": columns, "rows": rows, "animals": animals
        ])
        return try AnimalArtworkCatalog.load(data: data)
    }

    @Test func textureRegionsFlipTheVerticalAxis() throws {
        let atlas = try catalog(animals: [
            "cow": ["column": 0, "row": 0],
            "pig": ["column": 1, "row": 1]
        ])
        #expect(atlas.textureRegion(for: "cow") == CGRect(x: 0, y: 0.5, width: 0.5, height: 0.5))
        #expect(atlas.textureRegion(for: "pig") == CGRect(x: 0.5, y: 0, width: 0.5, height: 0.5))
        #expect(atlas.textureRegion(for: "missing") == nil)
        #expect(atlas.individualImages == nil)
    }

    @Test(arguments: [0, -1])
    func rejectsNonpositiveGridDimensions(dimension: Int) {
        #expect(throws: CocoaError.self) { try catalog(columns: dimension) }
        #expect(throws: CocoaError.self) { try catalog(rows: dimension) }
    }

    @Test(arguments: [
        ["column": -1, "row": 0],
        ["column": 2, "row": 0],
        ["column": 0, "row": -1],
        ["column": 0, "row": 2]
    ])
    func rejectsCellsOutsideTheGrid(cell: [String: Int]) {
        #expect(throws: CocoaError.self) { try catalog(animals: ["cow": cell]) }
    }

    @Test func rejectsMissingImageEmptyAnimalsAndOverlappingCells() {
        #expect(throws: CocoaError.self) { try catalog(image: "") }
        #expect(throws: CocoaError.self) { try catalog(animals: [:]) }
        #expect(throws: CocoaError.self) {
            try catalog(animals: [
                "cow": ["column": 0, "row": 0],
                "pig": ["column": 0, "row": 0]
            ])
        }
    }

    @Test func preservesStandaloneImageReferences() throws {
        let data = Data(#"{"image":"atlas","columns":1,"rows":1,"animals":{"cow":{"column":0,"row":0}},"individualImages":{"dog":"dog-art"}}"#.utf8)
        let atlas = try AnimalArtworkCatalog.load(data: data)
        #expect(atlas.individualImages?["dog"] == "dog-art")
        #expect(atlas.textureRegion(for: "cow") == CGRect(x: 0, y: 0, width: 1, height: 1))
        #expect(atlas.textureRegion(for: "dog") == nil)
    }
}

struct GameplayBoundaryTests {
    @Test func gardenChangesOnlyTheSelectedPlot() {
        var garden = Garden()
        let planted = garden.advance(3)
        let watered = garden.advance(3)
        #expect(planted)
        #expect(watered)
        #expect(garden.plots == [.empty, .empty, .empty, .watered])
        let negativeIndex = garden.advance(-1)
        let pastEnd = garden.advance(4)
        #expect(!negativeIndex)
        #expect(!pastEnd)
        #expect(garden.plots == [.empty, .empty, .empty, .watered])
    }

    @Test func careSwipeUsesSegmentEndpointsAndIncludesRadiusBoundary() {
        var mask = CareMask()
        let spots = [
            CGPoint(x: -11, y: 0),
            CGPoint(x: -10, y: 0),
            CGPoint(x: 50, y: 10),
            CGPoint(x: 110, y: 0),
            CGPoint(x: 111, y: 0),
            CGPoint(x: 50, y: 11)
        ]
        mask.clean(from: .zero, to: CGPoint(x: 100, y: 0), spots: spots, radius: 10)
        #expect(mask.dirty == Set(0..<CareMask.spotCount).subtracting([1, 2, 3]))
        let remaining = mask.dirty
        mask.clean(from: CGPoint(x: 100, y: 0), to: .zero, spots: spots, radius: 10)
        #expect(mask.dirty == remaining)
    }

    @Test func stationaryCareTouchCleansOnlyWithinRadius() {
        var mask = CareMask()
        mask.clean(from: .zero, to: .zero,
                   spots: [.zero, CGPoint(x: 3, y: 4), CGPoint(x: 6, y: 0)], radius: 5)
        #expect(mask.dirty == Set(2..<CareMask.spotCount))
    }

    @Test(arguments: [-21.0, -20.0, 20.0, 21.0])
    func tractorParkingToleranceAppliesAtBothStops(offset: Double) {
        var tractor = TractorState()
        tractor.move(delta: TractorState.hayPosition + offset - tractor.position)
        let pickup = tractor.stop()
        let insideTolerance = abs(offset) <= TractorState.parkingTolerance
        #expect(pickup == (insideTolerance ? .pickedUp : .none))
        #expect(tractor.loaded == insideTolerance)

        if !insideTolerance {
            tractor.move(delta: -offset)
            #expect(tractor.stop() == .pickedUp)
        }
        tractor.move(delta: TractorState.barnPosition + offset - tractor.position)
        #expect(tractor.stop() == (insideTolerance ? .delivered : .none))
        #expect(tractor.delivered == insideTolerance)
        #expect(tractor.loaded == !insideTolerance)
    }

    @Test(arguments: [Double.nan, Double.infinity, -Double.infinity])
    func tractorIgnoresNonfiniteMovement(delta: Double) {
        var tractor = TractorState()
        tractor.move(delta: delta)
        #expect(tractor.position == TractorState.startPosition)
        #expect(!tractor.loaded)
        #expect(!tractor.delivered)
    }

    @Test func completedDeliveryCannotBeRepeatedOrMovedManually() {
        var tractor = TractorState()
        tractor.move(delta: TractorState.hayPosition - tractor.position)
        #expect(tractor.stop() == .pickedUp)
        #expect(tractor.stop() == .none)
        tractor.move(delta: TractorState.barnPosition - tractor.position)
        #expect(tractor.stop() == .delivered)
        #expect(tractor.stop() == .none)
        tractor.move(delta: 100)
        #expect(tractor.position == TractorState.barnPosition)
        #expect(tractor.delivered)
        #expect(!tractor.loaded)
    }

    @Test func completedCareSequenceToleratesExtraCompletion() {
        var sequence = CareSequence()
        for _ in CareTool.allCases { sequence.completeTool() }
        sequence.completeTool()
        #expect(sequence.isComplete)
        #expect(sequence.remaining.isEmpty)
    }
}
