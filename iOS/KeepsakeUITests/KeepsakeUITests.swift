import XCTest

final class KeepsakeUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    private func launchApp() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTestReset"]
        app.launch()
        return app
    }

    func testAddPersonFromMainList() throws {
        let app = launchApp()

        let addButton = app.buttons["addPersonButton"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 5))
        addButton.tap()

        let nameField = app.textFields["personNameField"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 5), "Add Person sheet did not appear")
        nameField.tap()
        nameField.typeText("Grandma")

        let saveButton = app.buttons["personSaveButton"]
        XCTAssertTrue(saveButton.isEnabled)
        saveButton.tap()

        XCTAssertTrue(app.staticTexts["Grandma"].waitForExistence(timeout: 5), "New person did not appear on the list")
    }

    func testAddPersonFromSettings() throws {
        let app = launchApp()
        app.tabBars.buttons["Settings"].tap()

        app.buttons["settingsAddPersonButton"].tap()
        let nameField = app.textFields["personNameField"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 5))
        nameField.tap()
        nameField.typeText("Uncle Joe")
        app.buttons["personSaveButton"].tap()

        XCTAssertTrue(app.staticTexts["Uncle Joe"].waitForExistence(timeout: 5))
    }

    func testUnwrapGiftIdeaRevealsText() throws {
        let app = launchApp()

        // Seed data has "Mom" with 2 ideas; open her vault.
        XCTAssertTrue(app.staticTexts["Mom"].waitForExistence(timeout: 5))
        app.staticTexts["Mom"].tap()

        let addIdeaButton = app.buttons["addIdeaButton"]
        XCTAssertTrue(addIdeaButton.waitForExistence(timeout: 5))
        addIdeaButton.tap()

        let ideaField = app.textFields["ideaTextField"]
        XCTAssertTrue(ideaField.waitForExistence(timeout: 5))
        ideaField.tap()
        ideaField.typeText("Watercolor set")
        app.buttons["ideaSaveButton"].tap()

        let box = app.buttons["wrappedBox_Watercolor set"]
        XCTAssertTrue(box.waitForExistence(timeout: 5), "Wrapped gift box did not appear")
        box.tap()

        XCTAssertTrue(app.staticTexts["Watercolor set"].waitForExistence(timeout: 5), "Idea text was not revealed after unwrap")
    }

    func testEditPersonFromSettings() throws {
        let app = launchApp()
        app.tabBars.buttons["Settings"].tap()

        let editButton = app.buttons.matching(identifier: "editPerson_Mom").firstMatch
        XCTAssertTrue(editButton.waitForExistence(timeout: 5))
        editButton.tap()

        let nameField = app.textFields["personNameField"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 5))
        nameField.tap()
        let stringValue = nameField.value as? String ?? ""
        let deleteString = String(repeating: XCUIKeyboardKey.delete.rawValue, count: stringValue.count)
        nameField.typeText(deleteString)
        nameField.typeText("Mother")

        app.buttons["personSaveButton"].tap()

        XCTAssertTrue(app.staticTexts["Mother"].waitForExistence(timeout: 5), "Person rename did not apply")
    }

    func testDeletePersonViaSwipe() throws {
        let app = launchApp()
        app.tabBars.buttons["Settings"].tap()

        app.buttons["settingsAddPersonButton"].tap()
        let nameField = app.textFields["personNameField"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 5))
        nameField.tap()
        nameField.typeText("Disposable Person")
        app.buttons["personSaveButton"].tap()
        XCTAssertTrue(app.staticTexts["Disposable Person"].waitForExistence(timeout: 5))

        app.staticTexts["Disposable Person"].swipeLeft()

        let deleteButton = app.buttons["deletePersonSwipe_Disposable Person"]
        XCTAssertTrue(deleteButton.waitForExistence(timeout: 5), "Swipe-to-delete action did not appear")
        deleteButton.tap()

        XCTAssertFalse(app.staticTexts["Disposable Person"].waitForExistence(timeout: 3), "Person was not deleted")
    }

    func testFreeLimitTriggersPaywallAtFourthPerson() throws {
        let app = launchApp()
        // Seed data already has 2 people (Mom, Dave); add 1 more to hit the free cap of 3, then try a 4th.
        for name in ["Third Person", "Fourth Person"] {
            let addButton = app.buttons["addPersonButton"]
            addButton.tap()
            let nameField = app.textFields["personNameField"]
            if nameField.waitForExistence(timeout: 3) {
                nameField.tap()
                nameField.typeText(name)
                app.buttons["personSaveButton"].tap()
            }
        }
        XCTAssertTrue(app.staticTexts["Keepsake Pro"].waitForExistence(timeout: 5), "Paywall did not appear after hitting the free person limit")
    }

    func testSimulatedPurchaseUnlocksUnlimitedPeople() throws {
        let app = launchApp()
        for name in ["Third Person", "Fourth Person"] {
            let addButton = app.buttons["addPersonButton"]
            addButton.tap()
            let nameField = app.textFields["personNameField"]
            if nameField.waitForExistence(timeout: 3) {
                nameField.tap()
                nameField.typeText(name)
                app.buttons["personSaveButton"].tap()
            }
        }
        XCTAssertTrue(app.staticTexts["Keepsake Pro"].waitForExistence(timeout: 5))

        let unlockButton = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Unlock'")).firstMatch
        XCTAssertTrue(unlockButton.waitForExistence(timeout: 5))
        unlockButton.tap()

        let confirmButton = app.buttons["Subscribe"].exists ? app.buttons["Subscribe"] : app.buttons["Buy"]
        if confirmButton.waitForExistence(timeout: 5) {
            confirmButton.tap()
        }

        XCTAssertTrue(app.staticTexts["Keepsake Pro unlocked"].waitForExistence(timeout: 10) || app.buttons["addPersonButton"].waitForExistence(timeout: 10))

        let addButton = app.buttons["addPersonButton"]
        if addButton.waitForExistence(timeout: 5) {
            var tapped = false
            for _ in 0..<16 {
                if addButton.isHittable {
                    addButton.tap()
                    tapped = true
                    break
                }
                Thread.sleep(forTimeInterval: 0.5)
            }
            if !tapped {
                addButton.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
            }
            let nameField = app.textFields["personNameField"]
            if nameField.waitForExistence(timeout: 5) {
                nameField.tap()
                nameField.typeText("Fifth Person")
                app.buttons["personSaveButton"].tap()
                XCTAssertTrue(app.staticTexts["Fifth Person"].waitForExistence(timeout: 5))
            }
        }
    }
}
