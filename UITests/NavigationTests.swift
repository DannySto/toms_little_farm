import XCTest
import UIKit

final class NavigationTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testEastMapArrowsSwipesAndAllFourActivities() {
        let app = XCUIApplication()
        app.launchArguments += ["-farmLanguage", "dutch", "-sound", "NO", "-music", "NO"]
        app.launch()
        app.buttons["play"].tap()
        let east = app.buttons["farmMapEast"]
        let west = app.buttons["farmMapWest"]
        XCTAssertTrue(east.waitForExistence(timeout: 5))
        east.tap()
        waitForMapButton(west)
        west.tap()
        waitForMapButton(east)

        let world = app.otherElements["farmWorld"]
        let originalArrowX = east.frame.midX
        let shortSwipeStart = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.56))
        shortSwipeStart.press(forDuration: 0.1, thenDragTo: shortSwipeStart.withOffset(CGVector(dx: -30, dy: 0)))
        waitForMapButton(east)
        let returned = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in
            abs(east.frame.midX - originalArrowX) < 1
        }, object: east)
        XCTAssertEqual(XCTWaiter.wait(for: [returned], timeout: 3), .completed)
        world.swipeRight()
        waitForMapButton(east)
        XCTAssertTrue(app.buttons["farmAnimal-sheep"].isHittable)
        app.buttons["farmAnimal-sheep"].tap()
        XCTAssertTrue(app.buttons["farmAnimal-pig"].isHittable)
        app.buttons["farmAnimal-pig"].tap()
        app.buttons["farmFarmer"].tap()
        world.swipeLeft()
        waitForMapButton(west)
        app.buttons["eastGame-bunny"].swipeLeft()
        waitForMapButton(west)
        for (game, title) in [
            ("families", "Jong en oud"), ("bunny", "Verstoppertje"),
            ("fence", "Maak het hek"), ("ducklings", "De vijver")
        ] {
            app.buttons["eastGame-" + game].tap()
            XCTAssertTrue(app.buttons["eastGameBack"].waitForExistence(timeout: 3))
            XCTAssertFalse(app.staticTexts[title].exists)
            app.buttons["eastGameBack"].tap()
            waitForMapButton(west)
        }
        app.buttons["eastGame-bunny"].swipeRight()
        waitForMapButton(east)
        world.swipeLeft()
        waitForMapButton(west)
        let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.22, dy: 0.12))
        let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.75, dy: 0.12))
        start.press(forDuration: 0.1, thenDragTo: end)
        waitForMapButton(east)
    }

    @MainActor
    func testDucklingsCrossTwoRoutesAndRestartInEnglish() throws {
        XCUIDevice.shared.orientation = .landscapeLeft
        let app = XCUIApplication()
        app.launchArguments += ["-farmLanguage", "english", "-sound", "NO", "-music", "NO"]
        app.launch()
        app.buttons["play"].tap()
        app.buttons["farmMapEast"].tap()
        waitForMapButton(app.buttons["farmMapWest"])
        XCTAssertEqual(app.buttons["farmMapWest"].label, "Main farm map")
        app.buttons["eastGame-ducklings"].tap()
        XCTAssertTrue(app.buttons["eastGameBack"].waitForExistence(timeout: 3))

        XCTAssertTrue(app.buttons["eastPiece-2"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.buttons["eastPiece-3"].exists)
        captureReleaseFrame("ducklings-three-stones")

        for round in 0..<2 {
            let slots = try crossingSlots(in: app)
            for (piece, slot) in slots.enumerated() {
                app.buttons["eastPiece-\(piece)"].tap()
                app.buttons["eastTarget-\(slot)"].tap()
            }
            let stone = app.buttons["eastPiece-0"]
            XCTAssertFalse(stone.isEnabled)
            if round == 0 {
                Thread.sleep(forTimeInterval: 1.45)
                captureReleaseFrame("ducklings-diagonal")
            }
            waitUntilEnabled(stone, timeout: 18)
            XCTAssertFalse(app.buttons["eastPlayAgain"].exists)
            XCTAssertFalse(app.staticTexts["Make a path of stones across the water."].exists)
        }
    }

    @MainActor
    func testFenceHammerRequiresHoldingOverANail() {
        XCUIDevice.shared.orientation = .landscapeLeft
        let app = XCUIApplication()
        app.launchArguments += ["-farmLanguage", "dutch", "-sound", "NO", "-music", "NO"]
        app.launchEnvironment["FARM_TEST_RESET_FENCE"] = "1"
        app.launch()
        app.buttons["play"].tap()
        app.buttons["farmMapEast"].tap()
        waitForMapButton(app.buttons["farmMapWest"])
        app.buttons["eastGame-fence"].tap()
        app.buttons["eastPiece-0"].tap()
        app.buttons["eastTarget-0"].tap()
        strikeFirstNail(in: app)
        let second = app.buttons["fenceNail-1"]
        XCTAssertTrue(second.isEnabled)
        second.press(forDuration: 0.65)
        let driven = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: second)
        XCTAssertEqual(XCTWaiter.wait(for: [driven], timeout: 3), .completed)
        app.buttons["eastGameBack"].tap()
        app.buttons["eastGame-fence"].tap()
        XCTAssertFalse(app.buttons["eastTarget-0"].exists)
        XCTAssertFalse(app.buttons["fenceNail-0"].exists)
        XCTAssertFalse(app.buttons["fenceNail-1"].exists)
        XCTAssertTrue(app.buttons["eastTarget-1"].exists)
    }

    @MainActor
    private func strikeFirstNail(in app: XCUIApplication) {
        let hammer = app.buttons["fenceHammer"]
        hammer.tap()
        let first = app.buttons["fenceNail-0"]
        first.tap()
        XCTAssertTrue(first.exists)
        hammer.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
            .press(forDuration: 0.1, thenDragTo: first.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)),
                   withVelocity: .default, thenHoldForDuration: 0)
        let driven = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: first)
        XCTAssertEqual(XCTWaiter.wait(for: [driven], timeout: 3), .completed)
    }

    @MainActor
    private func hammerFence(in app: XCUIApplication) {
        strikeFirstNail(in: app)
        for slot in 0..<8 {
            for nail in [slot * 2 + 1, slot * 2] {
                if nail == 0 { continue }
                let target = app.buttons["fenceNail-\(nail)"]
                if !target.isEnabled { waitUntilEnabled(target, timeout: 2) }
                target.press(forDuration: 0.53)
            }
        }
    }

    @MainActor
    private func waitUntilEnabled(_ button: XCUIElement, timeout: TimeInterval) {
        let ready = XCTNSPredicateExpectation(predicate: NSPredicate(format: "enabled == true"), object: button)
        XCTAssertEqual(XCTWaiter.wait(for: [ready], timeout: timeout), .completed)
    }

    @MainActor
    private func waitForMapButton(_ button: XCUIElement, file: StaticString = #filePath, line: UInt = #line) {
        let ready = XCTNSPredicateExpectation(predicate: NSPredicate(format: "hittable == true"), object: button)
        XCTAssertEqual(XCTWaiter.wait(for: [ready], timeout: 4), .completed, file: file, line: line)
    }

    @MainActor
    private func crossingSlots(in app: XCUIApplication) throws -> [Int] {
        let occupied = (0..<20).filter {
            app.descendants(matching: .any).matching(identifier: "eastStarter-\($0)").firstMatch.exists
        }.sorted { ($0 % 5, $0) < ($1 % 5, $1) }
        XCTAssertEqual(occupied.count, 2)
        let first = try XCTUnwrap(occupied.first)
        let last = try XCTUnwrap(occupied.last)
        let firstRow = first / 5, lastRow = last / 5
        XCTAssertEqual(abs(firstRow - lastRow), 1)
        let turn = first % 5 + 1
        return ((0..<turn).map { firstRow * 5 + $0 } + (turn..<5).map { lastRow * 5 + $0 })
            .filter { !occupied.contains($0) }
    }

    @MainActor
    func testEastFenceDragAndBunnyRestartInSupportedOrientations() {
        let app = XCUIApplication()
        app.launchArguments += ["-farmLanguage", "dutch", "-sound", "NO", "-music", "NO"]
        XCUIDevice.shared.orientation = .landscapeLeft
        app.launchEnvironment["FARM_TEST_RESET_FENCE"] = "1"
        app.launch()
        app.buttons["play"].tap()
        app.buttons["farmMapEast"].tap()
        waitForMapButton(app.buttons["farmMapWest"])
        let orientations: [UIDeviceOrientation] = UIDevice.current.userInterfaceIdiom == .pad
            ? [.portrait, .portraitUpsideDown, .landscapeLeft, .landscapeRight]
            : [.landscapeLeft, .landscapeRight]
        for orientation in orientations {
            XCUIDevice.shared.orientation = orientation
            // XCTest can find buttons before UIKit finishes rotating their hit frames.
            Thread.sleep(forTimeInterval: 0.8)
            for game in ["families", "bunny", "fence", "ducklings"] {
                waitForMapButton(app.buttons["eastGame-" + game])
            }
            XCTAssertTrue(app.buttons["farmMapWest"].isHittable)
            app.buttons["eastGame-fence"].tap()
            XCTAssertTrue(app.buttons["fenceHammer"].exists)
            XCTAssertTrue(app.buttons["eastPiece-0"].isHittable)
            app.buttons["eastGameBack"].tap()
        }

        app.buttons["eastGame-fence"].tap()
        XCTAssertTrue(app.buttons["fenceHammer"].exists)
        let first = app.buttons["eastPiece-0"]
        let second = app.buttons["eastPiece-1"]
        let firstGap = app.buttons["eastTarget-0"]
        let secondGap = app.buttons["eastTarget-1"]
        first.press(forDuration: 0.1, thenDragTo: firstGap)
        second.tap()
        secondGap.tap()
        for slot in 2..<8 {
            app.buttons["eastPiece-\(slot)"].tap()
            app.buttons["eastTarget-\(slot)"].tap()
        }
        XCTAssertFalse(app.buttons["fenceNail-0"].isEnabled)
        XCTAssertTrue(app.buttons["fenceHammer"].isEnabled)
        hammerFence(in: app)
        let done = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value == %@", "Goed gedaan!"),
                                              object: app.buttons["eastGameBack"])
        XCTAssertEqual(XCTWaiter.wait(for: [done], timeout: 12), .completed)
        XCTAssertFalse(app.buttons["eastPlayAgain"].exists)
        app.buttons["eastGameBack"].tap()

        app.buttons["eastGame-fence"].tap()
        XCTAssertTrue(app.buttons["eastPiece-0"].isEnabled)
        XCTAssertTrue(app.buttons["eastTarget-0"].isEnabled)
        XCTAssertFalse(app.buttons["fenceNail-0"].exists)
        app.buttons["eastGameBack"].tap()

        app.buttons["eastGame-bunny"].tap()
        let hidingPlaces = (0..<5).map { app.buttons["bunnyHide-\($0)"] }
        let labels = hidingPlaces.map(\.label)
        for place in hidingPlaces {
            place.tap()
            if app.buttons["eastGameBack"].value as? String == "Je hebt het konijn gevonden!" { break }
        }
        XCTAssertFalse(hidingPlaces[0].isEnabled)
        waitUntilEnabled(hidingPlaces[0], timeout: 6)
        XCTAssertNotEqual(labels, hidingPlaces.map(\.label))
        XCTAssertFalse(app.buttons["eastPlayAgain"].exists)
    }

    @MainActor
    func testEastFamilyWrongMatchAndReplay() {
        let app = XCUIApplication()
        app.launchArguments += ["-farmLanguage", "english", "-sound", "NO", "-music", "NO"]
        app.launch()
        app.buttons["play"].tap()
        app.buttons["farmMapEast"].tap()
        waitForMapButton(app.buttons["farmMapWest"])
        app.buttons["eastGame-families"].tap()

        let chick = app.buttons["eastPiece-0"]
        let hen = app.buttons.matching(NSPredicate(format: "label == %@", "Hen")).firstMatch
        let cow = app.buttons.matching(NSPredicate(format: "label == %@", "Cow")).firstMatch
        let sheep = app.buttons.matching(NSPredicate(format: "label == %@", "Sheep")).firstMatch
        chick.tap()
        cow.tap()
        XCTAssertEqual(app.buttons["eastGameBack"].value as? String, "Try another spot!")
        XCTAssertTrue(chick.isEnabled)
        chick.tap()
        hen.tap()
        app.buttons["eastPiece-1"].tap()
        cow.tap()
        app.buttons["eastPiece-2"].tap()
        sheep.tap()
        XCTAssertTrue(app.buttons["eastPiece-3"].waitForExistence(timeout: 5))
        XCTAssertFalse(chick.exists)
        XCTAssertFalse(app.buttons["eastPlayAgain"].exists)
        XCTAssertEqual(app.buttons["eastPiece-3"].label, "Piglet")
        XCTAssertEqual(app.buttons["eastPiece-4"].label, "Kid")
    }

    @MainActor
    func testEastLanguageChangesWhileGameIsOpen() {
        XCUIDevice.shared.orientation = UIDevice.current.userInterfaceIdiom == .pad ? .portrait : .landscapeLeft
        let app = XCUIApplication()
        app.launchArguments += ["-sound", "NO", "-music", "NO"]
        app.launch()
        app.buttons["play"].tap()
        app.buttons["farmMapEast"].tap()
        waitForMapButton(app.buttons["farmMapWest"])
        app.buttons["eastGame-bunny"].tap()

        chooseLanguage("Nederlands", in: app)
        XCTAssertEqual(app.buttons["eastGameBack"].label, "Terug naar de boerderijkaart")
        chooseLanguage("English", in: app)
        XCTAssertEqual(app.buttons["eastGameBack"].label, "Back to farm map")
        XCTAssertTrue(app.buttons.matching(NSPredicate(format: "label == %@", "Bush")).firstMatch.exists)
        app.buttons["eastGameBack"].tap()
        XCTAssertEqual(app.buttons["eastGame-bunny"].label, "Hide and seek")
        chooseLanguage("Automatisch (regio)", in: app)
    }

    @MainActor
    private func chooseLanguage(_ option: String, in app: XCUIApplication) {
        app.buttons.matching(NSPredicate(format: "label IN %@", ["Voor ouders", "For parents"])).firstMatch.tap()
        submitParentAnswer("56", in: app)
        let language = app.buttons["farmLanguagePicker"]
        if !language.isHittable { app.swipeUp() }
        language.tap()
        let choices = option == "Automatisch (regio)" ? [option, "Automatic (region)"] : [option]
        app.buttons.matching(NSPredicate(format: "label IN %@", choices)).firstMatch.tap()
        app.buttons.matching(NSPredicate(format: "label IN %@", ["Sluiten", "Close"])).firstMatch.tap()
    }

    @MainActor
    private func submitParentAnswer(_ answer: String, in app: XCUIApplication) {
        for digit in answer {
            let button = app.buttons["parentGateDigit-\(digit)"]
            XCTAssertTrue(button.waitForExistence(timeout: 5))
            if !button.isHittable { app.swipeUp() }
            button.tap()
        }
        XCTAssertEqual(app.staticTexts["parentGateAnswer"].label, answer)
        let open = app.buttons["parentGateOpen"]
        if !open.isHittable { app.swipeUp() }
        open.tap()
    }

    @MainActor
    func testCaptureReleaseGameplay() throws {
        let world = openFarm(resetTractor: true)
        Thread.sleep(forTimeInterval: 6)
        captureReleaseFrame("map")
        tapScenePoint(x: 400, y: 370, world: world)
        assertScreen("Met de tractor", world: world)
        captureReleaseFrame("tractor-start")
        sceneCoordinate(x: 390, y: 65, world: world).press(forDuration: 2.33)
        assertEggState("Hooibaal op de aanhanger", world: world)
        captureReleaseFrame("tractor")
        Thread.sleep(forTimeInterval: 1)
        returnToMap(world)

        tapScenePoint(x: 930, y: 480, world: world)
        assertScreen("Appels vangen", world: world)
        Thread.sleep(forTimeInterval: 3)
        captureReleaseFrame("apples-start")
        sceneCoordinate(x: 512, y: 105, world: world).press(forDuration: 0.1,
            thenDragTo: sceneCoordinate(x: 722, y: 105, world: world))
        Thread.sleep(forTimeInterval: 3)
        captureReleaseFrame("apples")
        returnToMap(world)

        tapScenePoint(x: 640, y: 370, world: world)
        assertScreen("De moestuin", world: world)
        captureReleaseFrame("garden-start")
        sceneCoordinate(x: 126, y: 80, world: world).press(forDuration: 0.1,
            thenDragTo: sceneCoordinate(x: 184, y: 300, world: world))
        assertEggState("Vak 1: gezaaid", world: world)
        sceneCoordinate(x: 353, y: 100, world: world).press(forDuration: 0.1,
            thenDragTo: sceneCoordinate(x: 184, y: 300, world: world))
        assertEggState("Vak 1: klaar om te oogsten", world: world, timeout: 14)
        captureReleaseFrame("garden")
        returnToMap(world)

        tapScenePoint(x: 869, y: 315, world: world)
        assertScreen("Eieren zoeken", world: world)
        captureReleaseFrame("eggs-start")
        let layout = world.label.components(separatedBy: "Nesten: ")[1]
            .components(separatedBy: ".")[0].components(separatedBy: ",")
        let target = world.label.contains("witte ei") ? "wit" : "bruin"
        let index = try XCTUnwrap(layout.firstIndex(of: target))
        dragEgg(index, to: CGPoint(x: 512, y: 125), world: world)
        assertEggState("Totaal: 1.", world: world)
        captureReleaseFrame("eggs")
        Thread.sleep(forTimeInterval: 10)
        captureReleaseFrame("coop-hen")
        Thread.sleep(forTimeInterval: 1.5)
    }

    @MainActor
    func testCaptureMapArtwork() {
        captureLocalizedMapArtwork(language: "dutch")
    }

    @MainActor
    func testCaptureEnglishMapArtwork() {
        captureLocalizedMapArtwork(language: "english")
    }

    @MainActor
    private func captureLocalizedMapArtwork(language: String) {
        XCUIDevice.shared.orientation = .landscapeLeft
        let app = XCUIApplication()
        app.launchArguments += ["-farmLanguage", language, "-sound", "NO"]
        app.launch()
        app.buttons["play"].tap()
        waitForMapButton(app.buttons["farmMapEast"])
        captureMaps(in: app)
    }

    @MainActor
    private func captureMaps(in app: XCUIApplication) {
        captureReleaseFrame("main-map")
        let swipeStart = app.coordinate(withNormalizedOffset: CGVector(dx: 0.85, dy: 0.55))
        let swipeEnd = app.coordinate(withNormalizedOffset: CGVector(dx: 0.20, dy: 0.55))
        swipeStart.press(forDuration: 0.1, thenDragTo: swipeEnd, withVelocity: .slow, thenHoldForDuration: 0)
        waitForMapButton(app.buttons["farmMapWest"])
        captureReleaseFrame("east-map")
    }

    @MainActor
    func testCaptureEastGameplay() throws {
        XCUIDevice.shared.orientation = .landscapeLeft
        let app = XCUIApplication()
        app.launchArguments += ["-farmLanguage", "dutch", "-sound", "NO"]
        app.launchEnvironment["FARM_TEST_RESET_FENCE"] = "1"
        app.launch()
        app.buttons["play"].tap()
        captureMaps(in: app)
        for game in ["families", "bunny", "fence", "ducklings"] {
            app.buttons["eastGame-" + game].tap()
            XCTAssertTrue(app.buttons["eastGameBack"].waitForExistence(timeout: 4))
            captureReleaseFrame(game)
            switch game {
            case "families":
                for (round, pairings) in [[(0, "Kip"), (1, "Koe"), (2, "Schaap")],
                                          [(2, "Schaap"), (3, "Varken"), (4, "Geit")]].enumerated() {
                    if round == 1 { XCTAssertTrue(app.buttons["eastPiece-3"].waitForExistence(timeout: 4)) }
                    for (baby, parent) in pairings {
                        let piece = app.buttons["eastPiece-\(baby)"]
                        XCTAssertTrue(piece.waitForExistence(timeout: 4))
                        piece.tap()
                        app.buttons.matching(NSPredicate(format: "label == %@", parent)).firstMatch.tap()
                    }
                }
                XCTAssertTrue(app.buttons["eastPiece-5"].waitForExistence(timeout: 4))
                captureReleaseFrame("families-variety")
            case "bunny":
                for position in 0..<5 {
                    let target = app.buttons["bunnyHide-\(position)"]
                    if target.isEnabled { target.tap() }
                    if app.buttons["eastGameBack"].value as? String == "Je hebt het konijn gevonden!" {
                        captureReleaseFrame("bunny-hop")
                        break
                    }
                }
            case "fence":
                for slot in 0..<8 {
                    app.buttons["eastPiece-\(slot)"].tap()
                    app.buttons["eastTarget-\(slot)"].tap()
                }
                hammerFence(in: app)
                captureReleaseFrame("fence-walk")
            default:
                for (piece, slot) in try crossingSlots(in: app).enumerated() {
                    app.buttons["eastPiece-\(piece)"].tap()
                    app.buttons["eastTarget-\(slot)"].tap()
                }
                Thread.sleep(forTimeInterval: 1.6)
                captureReleaseFrame("ducklings-walk")
            }
            Thread.sleep(forTimeInterval: game == "ducklings" ? 13 : game == "fence" ? 6 : 2)
            app.buttons["eastGameBack"].tap()
        }
    }

    @MainActor
    func testCaptureBarnGameplay() {
        let world = openFarm()
        tapScenePoint(x: 155, y: 315, world: world)
        assertScreen("Welkom in de stal", world: world)
        captureReleaseFrame("barn")

        tapScenePoint(x: 260, y: 200, world: world)
        assertScreen("Dieren voeren", world: world)
        captureReleaseFrame("feeding-start")
        let animal = world.label.components(separatedBy: ". ")[1]
        let foodByAnimal = ["Koe": "Hooi", "Varken": "Graan", "Schaap": "Hooi", "Kip": "Graan",
                            "Paard": "Hooi", "Konijn": "Wortel", "Geit": "Hooi", "Eend": "Graan",
                            "Gans": "Graan", "Ezel": "Hooi", "Hond": "Bot", "Kat": "Vis"]
        let foods = world.label.components(separatedBy: "Voeding: ").last!.components(separatedBy: ",")
        if let food = foodByAnimal[animal], let slot = foods.firstIndex(of: food) {
            sceneCoordinate(x: CGFloat(192 + slot * 160), y: 140, world: world).press(forDuration: 0.1,
                thenDragTo: sceneCoordinate(x: 512, y: 298, world: world))
        }
        Thread.sleep(forTimeInterval: 1.3)
        captureReleaseFrame("feeding")
        tapScenePoint(x: 948, y: 575, world: world)
        assertScreen("Welkom in de stal", world: world)

        tapScenePoint(x: 510, y: 200, world: world)
        assertScreen("Lekker schoon", world: world)
        captureReleaseFrame("care-start")
        let toolX: CGFloat = world.label.contains("spons") ? 280 : (world.label.contains("borstelen") ? 512 : 744)
        sceneCoordinate(x: toolX, y: 130, world: world).press(forDuration: 0.1,
            thenDragTo: sceneCoordinate(x: 512, y: 298, world: world))
        Thread.sleep(forTimeInterval: 0.7)
        captureReleaseFrame("care")
        tapScenePoint(x: 948, y: 575, world: world)
        assertScreen("Welkom in de stal", world: world)

        tapScenePoint(x: 760, y: 200, world: world)
        assertScreen("Wie hoor je?", world: world)
        captureReleaseFrame("quiz-start")
        Thread.sleep(forTimeInterval: 1.5)
        tapScenePoint(x: 260, y: 210, world: world)
        Thread.sleep(forTimeInterval: 1.8)
        captureReleaseFrame("quiz")
        Thread.sleep(forTimeInterval: 0.7)
    }

    @MainActor
    private func captureReleaseFrame(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = "Store - " + name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    @MainActor
    func testLanguageChangesInTheFarmAndPersistsAfterRelaunch() {
        XCUIDevice.shared.orientation = .landscapeLeft
        let app = XCUIApplication()
        app.launch()

        func openParentSettings() {
            let parents = app.buttons.matching(NSPredicate(format: "label IN %@", ["Voor ouders", "For parents"])).firstMatch
            XCTAssertTrue(parents.waitForExistence(timeout: 5))
            parents.tap()
            submitParentAnswer("56", in: app)
        }

        func chooseLanguage(_ option: String) {
            let picker = app.buttons["farmLanguagePicker"]
            XCTAssertTrue(picker.waitForExistence(timeout: 5))
            picker.tap()
            app.buttons[option].tap()
        }

        openParentSettings()
        chooseLanguage("English")
        XCTAssertTrue(app.buttons["Close"].waitForExistence(timeout: 5))
        app.buttons["Close"].tap()
        XCTAssertTrue(app.staticTexts["Toms Little Farm"].exists)
        app.buttons["play"].tap()

        let world = app.descendants(matching: .any)["farmWorld"].firstMatch
        assertScreen("Come play on the farm!", world: world)
        openParentSettings()
        chooseLanguage("Nederlands")
        XCTAssertTrue(app.buttons["Sluiten"].waitForExistence(timeout: 5))
        app.buttons["Sluiten"].tap()
        assertScreen("Kom je spelen op de boerderij?", world: world)

        app.terminate()
        app.launch()
        XCTAssertTrue(app.staticTexts["Mijn Kleine Boerderij"].waitForExistence(timeout: 5))
        openParentSettings()
        chooseLanguage("Automatisch (regio)")
    }

    @MainActor
    func testAppVersionControlsAreBehindTheParentGate() {
        XCUIDevice.shared.orientation = .landscapeLeft
        let app = XCUIApplication()
        app.launchArguments += ["-farmLanguage", "dutch"]
        app.launch()
        app.buttons["Voor ouders"].tap()
        let answer = app.staticTexts["parentGateAnswer"]
        XCTAssertTrue(answer.waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Controleer op updates"].exists)
        submitParentAnswer("55", in: app)
        XCTAssertTrue(app.staticTexts["Probeer het opnieuw."].exists)
        XCTAssertFalse(app.buttons["Controleer op updates"].exists)
        if !app.buttons["parentGateDigit-5"].isHittable { app.swipeDown() }
        submitParentAnswer("56", in: app)

        let check = app.buttons["Controleer op updates"]
        let visible = check.waitForExistence(timeout: 8)
        let preview = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        preview.name = "Voor ouders - appversie"
        preview.lifetime = .keepAlways
        add(preview)
        XCTAssertTrue(visible)
        XCTAssertTrue(check.isHittable)
    }

    @MainActor
    func testMenuMapAndFeeding() async {
        let world = openFarm()
        let map = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        map.name = "Boerderijkaart - vijf locaties"
        map.lifetime = .keepAlways
        add(map)
        tapScenePoint(x: 155, y: 315, world: world)
        assertScreen("Welkom in de stal", world: world)
        let barn = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        barn.name = "Spelachtergrond - De stal"
        barn.lifetime = .keepAlways
        add(barn)
        tapScenePoint(x: 260, y: 200, world: world)
        assertScreen("Dieren voeren", world: world)
        let initialAnimal = world.label
        let animalName = initialAnimal.components(separatedBy: ". ")[1]
        let diets: [(String, [String])] = [("Koe", ["hay"]), ("Varken", ["grain","carrot","apple","tomato"]),
            ("Schaap", ["hay"]), ("Kip", ["grain","tomato"]), ("Paard", ["hay","apple","carrot"]),
            ("Konijn", ["hay","carrot"]), ("Geit", ["hay","apple"]), ("Eend", ["grain"]),
            ("Gans", ["grain","peas"]), ("Ezel", ["hay","carrot"]),
            ("Hond", ["dogFood"]), ("Kat", ["catFood","fish"])]
        let slots = initialAnimal.components(separatedBy: "Voeding: ").last!.components(separatedBy: ",")
        XCTAssertEqual(slots.count, 5)
        let titles = ["hay":"Hooi", "grain":"Graan", "carrot":"Wortel", "apple":"Appel", "tomato":"Tomaat",
                      "peas":"Erwten", "dogFood":"Bot", "catFood":"Bakje melk", "fish":"Vis"]
        let foods = diets.first { initialAnimal.components(separatedBy: ". ")[1] == $0.0 }!.1.map { slots.firstIndex(of: titles[$0]!)! }
        for (offset, slot) in foods.enumerated() {
            sceneCoordinate(x: CGFloat(192 + slot * 160), y: 140, world: world)
                .press(forDuration: 0.1, thenDragTo: sceneCoordinate(x: 512, y: 298, world: world))
            if offset < foods.count - 1 {
                XCTAssertTrue(world.label.contains(". \(animalName)."))
                assertEggState("Nog \(foods.count - offset - 1).", world: world)
                // Feedback locks input briefly; wait for its star to finish.
                try? await Task.sleep(for: .seconds(1))
            }
        }
        let changed = XCTNSPredicateExpectation(predicate: NSPredicate(format: "NOT (label CONTAINS %@)", ". \(animalName)."), object: world)
        XCTAssertEqual(XCTWaiter.wait(for: [changed], timeout: 5), .completed)
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = "Dieren voeren - na dierwissel"
        attachment.lifetime = .keepAlways
        add(attachment)
        // Feed choices vary. Capture the milk bowl whenever it appears.
        for _ in 0..<10 {
            if world.label.contains("Bakje melk") {
                let milkPreview = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
                milkPreview.name = "Dieren voeren - blauw melkschaaltje"
                milkPreview.lifetime = .keepAlways
                add(milkPreview)
                break
            }
            tapScenePoint(x: 948, y: 575, world: world)
            assertScreen("Welkom in de stal", world: world)
            tapScenePoint(x: 260, y: 200, world: world)
            assertScreen("Dieren voeren", world: world)
        }
        returnToMap(world)
        for (x, title): (CGFloat, String) in [(393, "Met de tractor"), (631, "De moestuin"), (869, "Eieren zoeken")] {
            tapScenePoint(x: x, y: 315, world: world)
            assertScreen(title, world: world)
            let background = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
            background.name = "Spelachtergrond - \(title)"
            background.lifetime = .keepAlways
            add(background)
            tapScenePoint(x: 948, y: 575, world: world)
            assertScreen("Kom je spelen op de boerderij?", world: world)
        }
    }

    @MainActor
    func testAppleScreenAndBasket() {
        let world = openFarm()
        tapScenePoint(x: 930, y: 480, world: world)
        assertScreen("Appels vangen", world: world)
        assertEggState("Gevangen appels: 0", world: world)
        sceneCoordinate(x: 512, y: 105, world: world).press(forDuration: 0.1,
            thenDragTo: sceneCoordinate(x: 147, y: 105, world: world))
        sceneCoordinate(x: 300, y: 105, world: world).press(forDuration: 0.1,
            thenDragTo: sceneCoordinate(x: 750, y: 105, world: world))
        Thread.sleep(forTimeInterval: 6)
        let preview = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        preview.name = "Appels - gras bosjes diepte en vogel op hek"
        preview.lifetime = .keepAlways
        add(preview)
        assertEggState("Appels aan de boom: 11", world: world)
        sceneCoordinate(x: 147, y: 109, world: world).press(forDuration: 0.1,
            thenDragTo: sceneCoordinate(x: 580, y: 171, world: world))
        assertEggState("De boom krijgt water", world: world)
        let pouring = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        pouring.name = "Appels - gieter geeft de boomstam water"
        pouring.lifetime = .keepAlways
        add(pouring)
        assertEggState("Appels aan de boom: 12", world: world, timeout: 8)
        returnToMap(world)
    }

    @MainActor
    func testMapTitleFadesAfterOpeningAndReturning() {
        let world = openFarm()
        for visit in 0..<2 {
            Thread.sleep(forTimeInterval: 6)
            assertScreen("Kom je spelen op de boerderij?", world: world)
            let preview = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
            preview.name = "Boerderijkaart - titel vervaagd na \(visit == 0 ? "openen" : "terugkeren")"
            preview.lifetime = .keepAlways
            add(preview)
            if visit == 0 {
                tapScenePoint(x: 155, y: 315, world: world)
                assertScreen("Welkom in de stal", world: world)
                tapScenePoint(x: 948, y: 575, world: world)
            }
        }
    }

    @MainActor
    func testMapOnlyLandmarksOpenActivities() async {
        let world = openFarm()
        // Sky, foreground and former bottom buttons keep the map open.
        for point in [CGPoint(x: 76, y: 575), CGPoint(x: 720, y: 575),
                      CGPoint(x: 512, y: 500), CGPoint(x: 155, y: 50)] {
            tapScenePoint(x: point.x, y: point.y, world: world)
            assertScreen("Kom je spelen op de boerderij?", world: world)
        }
        for (point, title) in [
            (CGPoint(x: 150, y: 420), "Welkom in de stal"),
            (CGPoint(x: 400, y: 370), "Met de tractor"),
            (CGPoint(x: 640, y: 370), "De moestuin"),
            (CGPoint(x: 890, y: 370), "Eieren zoeken")
        ] {
            tapScenePoint(x: point.x, y: point.y, world: world)
            assertScreen(title, world: world)
            tapScenePoint(x: 948, y: 575, world: world)
        }
    }

    @MainActor
    func testSeedDishConsumesAndRefills() {
        let world = openFarm()
        tapScenePoint(x: 640, y: 370, world: world)
        assertEggState("4 zaadjes op het schaaltje", world: world)
        // A drop outside the beds returns the seed without consuming it.
        sceneCoordinate(x: 126, y: 80, world: world).press(forDuration: 0.1,
            thenDragTo: sceneCoordinate(x: 512, y: 450, world: world))
        assertEggState("4 zaadjes op het schaaltje", world: world)
        for slot in 0..<4 {
            sceneCoordinate(x: CGFloat(126 + (slot % 2) * 68), y: CGFloat(80 + (slot / 2) * 40), world: world)
                .press(forDuration: 0.1, thenDragTo: sceneCoordinate(x: CGFloat(184 + slot * 219), y: 300, world: world))
            assertEggState("Vak \(slot + 1): gezaaid", world: world)
            assertEggState("\(slot == 3 ? 4 : 3 - slot) zaadjes op het schaaltje", world: world)
        }
        let preview = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        preview.name = "Moestuin - vier nieuwe zaadjes op schaaltje"
        preview.lifetime = .keepAlways
        add(preview)
        // Occupied soil does not consume any of the new seeds.
        sceneCoordinate(x: 126, y: 80, world: world).press(forDuration: 0.1,
            thenDragTo: sceneCoordinate(x: 184, y: 300, world: world))
        assertEggState("4 zaadjes op het schaaltje", world: world)
    }

    @MainActor
    func testGardenWaterGrowthAndHarvest() {
        let world = openFarm()
        tapScenePoint(x: 640, y: 370, world: world)
        assertScreen("De moestuin", world: world)
        XCTAssertFalse(world.label.contains("Het konijntje zit naast de mand"))
        sceneCoordinate(x: 126, y: 80, world: world).press(forDuration: 0.1,
            thenDragTo: sceneCoordinate(x: 184, y: 300, world: world))
        assertEggState("Geef het zaadje water", world: world)
        sceneCoordinate(x: 353, y: 100, world: world).press(forDuration: 0.1,
            thenDragTo: sceneCoordinate(x: 184, y: 300, world: world))
        assertEggState("Vak 1: water gegeven", world: world)
        assertEggState("Vak 1: groeit", world: world)
        let growth = XCTNSPredicateExpectation(predicate: NSPredicate(format: "label CONTAINS %@", "Vak 1: klaar om te oogsten"), object: world)
        XCTAssertEqual(XCTWaiter.wait(for: [growth], timeout: 12), .completed)
        assertEggState("Het konijntje zit naast de mand", world: world)
        captureReleaseFrame("garden-rabbit-waiting")
        let preview = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        preview.name = "Moestuin - gieter mand en zon"
        preview.lifetime = .keepAlways
        add(preview)
        sceneCoordinate(x: 184, y: 300, world: world).press(forDuration: 0.1,
            thenDragTo: sceneCoordinate(x: 710, y: 125, world: world))
        assertEggState("Vak 1: leeg", world: world)
        sceneCoordinate(x: 710, y: 135, world: world).press(forDuration: 0.1,
            thenDragTo: sceneCoordinate(x: 895, y: 135, world: world))
        assertEggState("Het konijntje smikkelt", world: world)
        assertEggState("Het konijntje huppelt weg", world: world)
        let finishedEating = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "NOT (label CONTAINS %@)", "Het konijntje"), object: world)
        XCTAssertEqual(XCTWaiter.wait(for: [finishedEating], timeout: 8), .completed)
        returnToMap(world)
    }

    @MainActor
    func testCareUsesRequestedTool() {
        let world = openFarm()
        tapScenePoint(x: 155, y: 315, world: world)
        tapScenePoint(x: 510, y: 200, world: world)
        assertScreen("Lekker schoon", world: world)
        assertEggState("Nog 24 vuile plekjes", world: world)
        let toolX: CGFloat = world.label.contains("spons") ? 280 : (world.label.contains("geborsteld") || world.label.contains("borstelen") ? 512 : 744)
        let wrongX: CGFloat = toolX == 280 ? 512 : 280
        sceneCoordinate(x: wrongX, y: 130, world: world).press(forDuration: 0.1,
            thenDragTo: sceneCoordinate(x: 512, y: 298, world: world))
        assertEggState("Nog 24 vuile plekjes", world: world)
        // The requested tool does remove dirt.
        sceneCoordinate(x: toolX, y: 130, world: world).press(forDuration: 0.1,
            thenDragTo: sceneCoordinate(x: 512, y: 298, world: world))
        XCTAssertFalse(world.label.contains("Nog 24 vuile plekjes"))
    }

    @MainActor
    func testCareChangesAnimalAfterEachCompletedTool() {
        let world = openFarm()
        tapScenePoint(x: 155, y: 315, world: world)
        tapScenePoint(x: 510, y: 200, world: world)
        assertEggState("Nog 24 vuile plekjes", world: world)
        var completed = Set<String>()
        for round in 0..<3 {
            let marker = world.label.contains("spons") ? "spons" : (world.label.contains("borstelen") ? "borstelen" : "afspoelen")
            XCTAssertTrue(completed.insert(marker).inserted)
            let currentAnimal = world.label.components(separatedBy: ". ")[1]
            let toolX: CGFloat = marker == "spons" ? 280 : (marker == "borstelen" ? 512 : 744)
            if round == 0 {
                let preview = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
                preview.name = "Dieren wassen - zonder tekstbalk"
                preview.lifetime = .keepAlways
                add(preview)
            }
            for target in (0..<4).flatMap({ row in
                (0..<6).map { column in CGPoint(x: 412 + column * 40, y: 223 + row * 38) }
            }) {
                sceneCoordinate(x: toolX, y: 130, world: world).press(forDuration: 0.1,
                    thenDragTo: sceneCoordinate(x: target.x, y: target.y, world: world))
                if world.label.contains("Nog 0 vuile plekjes")
                    || !world.label.contains(marker) || !world.label.contains(currentAnimal) { break }
            }
            let predicate = NSPredicate(format: "NOT (label CONTAINS %@) AND label CONTAINS %@",
                                        ". " + currentAnimal + ".", "Nog 24 vuile plekjes")
            XCTAssertEqual(XCTWaiter.wait(for: [XCTNSPredicateExpectation(predicate: predicate, object: world)], timeout: 6), .completed)
        }
    }

    @MainActor
    func testTractorDriveAndHorn() {
        let world = openFarm(resetTractor: true)
        tapScenePoint(x: 400, y: 370, world: world)
        assertScreen("Met de tractor", world: world)
        tapScenePoint(x: 650, y: 65, world: world)
        sceneCoordinate(x: 390, y: 65, world: world).press(forDuration: 2.33)
        assertEggState("Hooibaal op de aanhanger", world: world)
        returnToMap(world)
        tapScenePoint(x: 400, y: 370, world: world)
        assertEggState("Hooibaal op de aanhanger", world: world)
        sceneCoordinate(x: 390, y: 65, world: world).press(forDuration: 2.67)
        assertEggState("Hooibalen in de schuur: 1", world: world)
        let preview = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        preview.name = "Tractor - kleine voorwielen grote achterwielen en losse toeter"
        preview.lifetime = .keepAlways
        add(preview)
        returnToMap(world)
    }

    @MainActor
    func testAnimalSoundRoundChanges() {
        let world = openFarm()
        tapScenePoint(x: 155, y: 315, world: world)
        assertScreen("Welkom in de stal", world: world)
        tapScenePoint(x: 760, y: 200, world: world)
        assertScreen("Wie hoor je?", world: world)
        // The old skip button is gone; tapping its former position stays in the quiz.
        tapScenePoint(x: 512, y: 125, world: world)
        assertScreen("Wie hoor je?", world: world)
        returnToMap(world)
        tapScenePoint(x: 155, y: 315, world: world)
        assertScreen("Welkom in de stal", world: world)
        tapScenePoint(x: 260, y: 200, world: world)
        assertScreen("Dieren voeren", world: world)
    }

    @MainActor
    func testQuizIncludesGooseDonkeyDogAndCat() {
        let world = openFarm()
        tapScenePoint(x: 155, y: 315, world: world)
        tapScenePoint(x: 760, y: 200, world: world)
        assertScreen("Wie hoor je?", world: world)
        var seen = Set<String>()
        for round in 0..<11 {
            let current = world.label
            for name in ["Gans", "Ezel", "Hond", "Kat"] where current.contains(name) { seen.insert(name) }
            if round == 7 || round == 9 {
                let preview = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
                preview.name = round == 7 ? "Nieuwe dieren - gans en ezel" : "Nieuwe dieren - ezel hond en kat"
                preview.lifetime = .keepAlways; add(preview)
            }
            if round == 10 { break }
            tapScenePoint(x: CGFloat(260 + (round % 3) * 250), y: 210, world: world)
            let changed = XCTNSPredicateExpectation(predicate: NSPredicate(format: "label != %@", current), object: world)
            XCTAssertEqual(XCTWaiter.wait(for: [changed], timeout: 5), .completed)
        }
        XCTAssertEqual(seen, Set(["Gans", "Ezel", "Hond", "Kat"]))
    }

    @MainActor
    func testEggColorSortingCountingAndNewRound() {
        let world = openFarm()
        tapScenePoint(x: 869, y: 315, world: world)
        assertScreen("Eieren zoeken", world: world)
        assertEggState("Ronde 1.", world: world)
        let white = world.label.contains("witte ei")
        let layout = world.label.components(separatedBy: "Nesten: ")[1]
            .components(separatedBy: ".")[0].components(separatedBy: ",")
        let target = white ? "wit" : "bruin"
        let correctIndices = layout.indices.filter { layout[$0] == target }
        let goal = correctIndices.count
        let wrongIndex = layout.firstIndex { $0 != target }!
        let first = correctIndices[0]

        dragEgg(first, to: CGPoint(x: 850, y: 155), world: world)
        assertEggState("0 van \(goal) eieren", world: world)
        dragEgg(wrongIndex, to: CGPoint(x: 512, y: 125), world: world)
        assertEggState("Oeps, verkeerde kleur ei", world: world)
        XCTAssertTrue(world.label.contains("0 van \(goal) eieren"))
        let rejection = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        rejection.name = "Eieren zoeken - verkeerde kleur telt niet mee"
        rejection.lifetime = .keepAlways
        add(rejection)
        // A second attempt proves that a rejected egg returns to its nest.
        dragEgg(wrongIndex, to: CGPoint(x: 512, y: 125), world: world)
        assertEggState("0 van \(goal) eieren", world: world)

        dragEgg(first, to: CGPoint(x: 512, y: 125), world: world)
        assertEggState("1 van \(goal) eieren", world: world)
        let basket = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        basket.name = "Eieren zoeken - kleurvraag en rieten mand"
        basket.lifetime = .keepAlways
        add(basket)
        // The collected egg cannot be counted again from its old nest position.
        if goal > 1 {
        dragEgg(first, to: CGPoint(x: 512, y: 125), world: world)
        assertEggState("1 van \(goal) eieren", world: world)
        }
        for (offset, index) in correctIndices.dropFirst().enumerated() {
            dragEgg(index, to: CGPoint(x: 512, y: 125), world: world)
            assertEggState("\(offset + 2) van \(goal) eieren", world: world)
        }
        assertEggState("Ronde 2.", world: world)
        assertEggState("Totaal: \(goal).", world: world)
        XCTAssertTrue(world.label.contains("0 van"))
        returnToMap(world)
        tapScenePoint(x: 869, y: 315, world: world)
        assertScreen("Eieren zoeken", world: world)
        assertEggState("Totaal: \(goal).", world: world)
        returnToMap(world)
        // Navigation remains available after the round changes.
        tapScenePoint(x: 155, y: 315, world: world)
        assertScreen("Welkom in de stal", world: world)
    }

    @MainActor
    private func returnToMap(_ world: XCUIElement) {
        let fromBarnActivity = ["Dieren voeren", "Wie hoor je?", "Lekker schoon"].contains(world.value as? String ?? "")
        tapScenePoint(x: 948, y: 575, world: world)
        if fromBarnActivity {
            assertScreen("Welkom in de stal", world: world)
            tapScenePoint(x: 948, y: 575, world: world)
        }
        assertScreen("Kom je spelen op de boerderij?", world: world)
    }

    @MainActor
    private func assertEggState(_ text: String, world: XCUIElement, timeout: TimeInterval = 5, file: StaticString = #filePath, line: UInt = #line) {
        let state = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "label CONTAINS %@", text), object: world
        )
        XCTAssertEqual(XCTWaiter.wait(for: [state], timeout: timeout), .completed, file: file, line: line)
    }

    @MainActor
    private func dragEgg(_ index: Int, to destination: CGPoint, world: XCUIElement) {
        sceneCoordinate(x: CGFloat(190 + index * 160), y: 345, world: world)
            .press(forDuration: 0.1, thenDragTo: sceneCoordinate(x: destination.x, y: destination.y, world: world))
    }

    @MainActor
    private func openFarm(resetTractor: Bool = false) -> XCUIElement {
        XCUIDevice.shared.orientation = .landscapeLeft
        let app = XCUIApplication()
        app.launchEnvironment["FARM_TEST_RESET_SCORES"] = "1"
        if resetTractor { app.launchEnvironment["FARM_TEST_RESET_TRACTOR"] = "1" }
        app.launchArguments += ["-farmLanguage", "dutch"]
        app.launch()

        let play = app.buttons["play"]
        XCTAssertTrue(play.waitForExistence(timeout: 5))
        play.tap()

        // SwiftUI owns this identifier on SpriteView; SpriteKit supplies its screen value.
        let world = app.otherElements["farmWorld"]
        guard world.waitForExistence(timeout: 5) else {
            XCTFail("De boerderijwereld is niet verschenen na Spelen.")
            return world
        }
        assertScreen("Kom je spelen op de boerderij?", world: world)
        return world
    }

    @MainActor
    private func assertScreen(
        _ title: String, world: XCUIElement,
        file: StaticString = #filePath, line: UInt = #line
    ) {
        let screen = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "value == %@", title), object: world
        )
        XCTAssertEqual(
            XCTWaiter.wait(for: [screen], timeout: 5), .completed,
            "Verwacht scherm: \(title)", file: file, line: line
        )
    }

    @MainActor
    private func tapScenePoint(x: CGFloat, y: CGFloat, world: XCUIElement) {
        sceneCoordinate(x: x, y: y, world: world).tap()
    }

    @MainActor
    private func sceneCoordinate(x: CGFloat, y: CGFloat, world: XCUIElement) -> XCUICoordinate {
        let frame = world.frame
        let fillsMap = frame.width >= frame.height && (world.value as? String) == "Kom je spelen op de boerderij?"
        let xScale = frame.width / 1024
        let yScale = frame.height / 640
        let fitScale = min(xScale, yScale)
        return world.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
            .withOffset(CGVector(dx: (x - 512) * (fillsMap ? xScale : fitScale),
                                 dy: (320 - y) * (fillsMap ? yScale : fitScale)))
    }
}
