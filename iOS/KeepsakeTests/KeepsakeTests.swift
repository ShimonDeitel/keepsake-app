import XCTest
@testable import Keepsake

final class KeepsakeTests: XCTestCase {

    @MainActor
    private func freshStore() -> KeepsakeStore {
        let store = KeepsakeStore()
        for person in store.people { store.deletePerson(person.id) }
        return store
    }

    @MainActor
    func testAddPersonRespectsFreeLimit() {
        let store = freshStore()
        XCTAssertTrue(store.addPerson(name: "A", occasionNote: "", isPro: false))
        XCTAssertTrue(store.addPerson(name: "B", occasionNote: "", isPro: false))
        XCTAssertTrue(store.addPerson(name: "C", occasionNote: "", isPro: false))
        XCTAssertFalse(store.addPerson(name: "D", occasionNote: "", isPro: false))
        XCTAssertTrue(store.addPerson(name: "D", occasionNote: "", isPro: true))
    }

    @MainActor
    func testAddIdeaToPerson() {
        let store = freshStore()
        store.addPerson(name: "Mom", occasionNote: "", isPro: false)
        let person = store.people[0]
        XCTAssertTrue(store.addIdea(to: person.id, text: "Scarf"))
        XCTAssertEqual(store.person(person.id)?.ideas.count, 1)
    }

    @MainActor
    func testUnwrapIdeaFlipsWrappedState() {
        let store = freshStore()
        store.addPerson(name: "Mom", occasionNote: "", isPro: false)
        let person = store.people[0]
        store.addIdea(to: person.id, text: "Scarf")
        let idea = store.person(person.id)!.ideas[0]
        XCTAssertTrue(idea.isWrapped)
        store.unwrapIdea(personID: person.id, ideaID: idea.id)
        XCTAssertFalse(store.person(person.id)!.ideas[0].isWrapped)
    }

    @MainActor
    func testRewrapIdeaRestoresWrappedState() {
        let store = freshStore()
        store.addPerson(name: "Mom", occasionNote: "", isPro: false)
        let person = store.people[0]
        store.addIdea(to: person.id, text: "Scarf")
        let idea = store.person(person.id)!.ideas[0]
        store.unwrapIdea(personID: person.id, ideaID: idea.id)
        store.rewrapIdea(personID: person.id, ideaID: idea.id)
        XCTAssertTrue(store.person(person.id)!.ideas[0].isWrapped)
    }

    @MainActor
    func testUpdateIdeaText() {
        let store = freshStore()
        store.addPerson(name: "Mom", occasionNote: "", isPro: false)
        let person = store.people[0]
        store.addIdea(to: person.id, text: "Scarf")
        let idea = store.person(person.id)!.ideas[0]
        store.updateIdea(personID: person.id, ideaID: idea.id, text: "Blue Scarf")
        XCTAssertEqual(store.person(person.id)!.ideas[0].text, "Blue Scarf")
    }

    @MainActor
    func testDeleteIdeaRemovesIt() {
        let store = freshStore()
        store.addPerson(name: "Mom", occasionNote: "", isPro: false)
        let person = store.people[0]
        store.addIdea(to: person.id, text: "Scarf")
        let idea = store.person(person.id)!.ideas[0]
        store.deleteIdea(personID: person.id, ideaID: idea.id)
        XCTAssertTrue(store.person(person.id)!.ideas.isEmpty)
    }

    @MainActor
    func testDeletePersonRemovesThem() {
        let store = freshStore()
        store.addPerson(name: "Removable", occasionNote: "", isPro: false)
        let person = store.people[0]
        store.deletePerson(person.id)
        XCTAssertTrue(store.people.isEmpty)
    }

    @MainActor
    func testWrappedAndUnwrappedCounts() {
        let store = freshStore()
        store.addPerson(name: "Mom", occasionNote: "", isPro: false)
        let person = store.people[0]
        store.addIdea(to: person.id, text: "A")
        store.addIdea(to: person.id, text: "B")
        let ideaB = store.person(person.id)!.ideas[1]
        store.unwrapIdea(personID: person.id, ideaID: ideaB.id)
        let updated = store.person(person.id)!
        XCTAssertEqual(updated.wrappedCount, 1)
        XCTAssertEqual(updated.unwrappedCount, 1)
    }
}
