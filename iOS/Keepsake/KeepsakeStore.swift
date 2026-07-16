import Foundation
import Combine

@MainActor
final class KeepsakeStore: ObservableObject {
    @Published private(set) var people: [Person] = []

    static let freePersonLimit = 3

    private let fileURL: URL

    init() {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        self.fileURL = dir.appendingPathComponent("keepsake_data.json")
        if ProcessInfo.processInfo.arguments.contains("-uiTestReset") {
            try? FileManager.default.removeItem(at: fileURL)
        }
        load()
        if people.isEmpty {
            seedDefaults()
        }
    }

    private func seedDefaults() {
        people = [
            Person(name: "Mom", occasionNote: "Birthday: March", ideas: [
                GiftIdea(text: "Cashmere scarf, navy"),
                GiftIdea(text: "That pasta cookbook she mentioned")
            ]),
            Person(name: "Dave", occasionNote: "Christmas", ideas: [
                GiftIdea(text: "Vinyl of the album he keeps playing")
            ])
        ]
        save()
    }

    // MARK: - People

    func canAddPerson(isPro: Bool) -> Bool {
        isPro || people.count < Self.freePersonLimit
    }

    @discardableResult
    func addPerson(name: String, occasionNote: String, isPro: Bool) -> Bool {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, canAddPerson(isPro: isPro) else { return false }
        people.append(Person(name: trimmed, occasionNote: occasionNote.trimmingCharacters(in: .whitespacesAndNewlines)))
        save()
        return true
    }

    func updatePerson(_ id: UUID, name: String, occasionNote: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let idx = people.firstIndex(where: { $0.id == id }) else { return }
        people[idx].name = trimmed
        people[idx].occasionNote = occasionNote.trimmingCharacters(in: .whitespacesAndNewlines)
        save()
    }

    func deletePerson(_ id: UUID) {
        people.removeAll { $0.id == id }
        save()
    }

    func movePeople(from source: IndexSet, to destination: Int) {
        people.move(fromOffsets: source, toOffset: destination)
        save()
    }

    // MARK: - Gift ideas

    @discardableResult
    func addIdea(to personID: UUID, text: String) -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let idx = people.firstIndex(where: { $0.id == personID }) else { return false }
        people[idx].ideas.append(GiftIdea(text: trimmed))
        save()
        return true
    }

    func updateIdea(personID: UUID, ideaID: UUID, text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let pIdx = people.firstIndex(where: { $0.id == personID }),
              let iIdx = people[pIdx].ideas.firstIndex(where: { $0.id == ideaID }) else { return }
        people[pIdx].ideas[iIdx].text = trimmed
        save()
    }

    /// The quirky signature feature: tapping a wrapped gift box "unwraps" it,
    /// flipping it from a mystery box to a revealed idea (marking as bought/decided).
    func unwrapIdea(personID: UUID, ideaID: UUID) {
        guard let pIdx = people.firstIndex(where: { $0.id == personID }),
              let iIdx = people[pIdx].ideas.firstIndex(where: { $0.id == ideaID }) else { return }
        people[pIdx].ideas[iIdx].isWrapped = false
        save()
    }

    func rewrapIdea(personID: UUID, ideaID: UUID) {
        guard let pIdx = people.firstIndex(where: { $0.id == personID }),
              let iIdx = people[pIdx].ideas.firstIndex(where: { $0.id == ideaID }) else { return }
        people[pIdx].ideas[iIdx].isWrapped = true
        save()
    }

    func deleteIdea(personID: UUID, ideaID: UUID) {
        guard let pIdx = people.firstIndex(where: { $0.id == personID }) else { return }
        people[pIdx].ideas.removeAll { $0.id == ideaID }
        save()
    }

    func person(_ id: UUID) -> Person? {
        people.first { $0.id == id }
    }

    func deleteAllData() {
        people = []
        seedDefaults()
    }

    // MARK: - Persistence

    private struct Snapshot: Codable {
        var people: [Person]
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        if let decoded = try? JSONDecoder().decode(Snapshot.self, from: data) {
            people = decoded.people
        }
    }

    private func save() {
        let snapshot = Snapshot(people: people)
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}
