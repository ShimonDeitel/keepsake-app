import Foundation

struct GiftIdea: Identifiable, Codable, Equatable {
    let id: UUID
    var text: String
    var isWrapped: Bool   // true = still an idea to reveal/buy; false = unwrapped/purchased
    var createdDate: Date

    init(id: UUID = UUID(), text: String, isWrapped: Bool = true, createdDate: Date = Date()) {
        self.id = id
        self.text = text
        self.isWrapped = isWrapped
        self.createdDate = createdDate
    }
}

struct Person: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var occasionNote: String
    var ideas: [GiftIdea]
    var createdDate: Date

    init(
        id: UUID = UUID(),
        name: String,
        occasionNote: String = "",
        ideas: [GiftIdea] = [],
        createdDate: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.occasionNote = occasionNote
        self.ideas = ideas
        self.createdDate = createdDate
    }

    var wrappedCount: Int { ideas.filter { $0.isWrapped }.count }
    var unwrappedCount: Int { ideas.filter { !$0.isWrapped }.count }
}
