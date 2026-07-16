import SwiftUI

/// One unified sheet enum per screen — stacking multiple `.sheet(item:)` or
/// `.alert(...)` modifiers on the same view is a known SwiftUI bug (only the
/// last-declared one reliably fires). Route every sheet through this enum.
enum KeepsakeSheetMode: Identifiable {
    case addPerson
    case editPerson(Person)
    case addIdea(personID: UUID)
    case editIdea(personID: UUID, idea: GiftIdea)
    case paywall

    var id: String {
        switch self {
        case .addPerson: return "addPerson"
        case .editPerson(let p): return "editPerson-\(p.id.uuidString)"
        case .addIdea(let personID): return "addIdea-\(personID.uuidString)"
        case .editIdea(let personID, let idea): return "editIdea-\(personID.uuidString)-\(idea.id.uuidString)"
        case .paywall: return "paywall"
        }
    }
}

struct PersonEditSheet: View {
    let mode: KeepsakeSheetMode
    let onSave: (String, String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var name: String
    @State private var occasionNote: String

    init(mode: KeepsakeSheetMode, onSave: @escaping (String, String) -> Void) {
        self.mode = mode
        self.onSave = onSave
        if case .editPerson(let p) = mode {
            _name = State(initialValue: p.name)
            _occasionNote = State(initialValue: p.occasionNote)
        } else {
            _name = State(initialValue: "")
            _occasionNote = State(initialValue: "")
        }
    }

    private var title: String {
        if case .editPerson = mode { return "Edit Person" }
        return "New Person"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Person") {
                    TextField("Name", text: $name)
                        .accessibilityIdentifier("personNameField")
                }
                Section("Occasion") {
                    TextField("e.g. Birthday: March", text: $occasionNote)
                        .accessibilityIdentifier("personOccasionField")
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(name, occasionNote)
                        dismiss()
                    }
                    .accessibilityIdentifier("personSaveButton")
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .dismissKeyboardOnTap()
    }
}

struct IdeaEditSheet: View {
    let mode: KeepsakeSheetMode
    let onSave: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var text: String

    init(mode: KeepsakeSheetMode, onSave: @escaping (String) -> Void) {
        self.mode = mode
        self.onSave = onSave
        if case .editIdea(_, let idea) = mode {
            _text = State(initialValue: idea.text)
        } else {
            _text = State(initialValue: "")
        }
    }

    private var title: String {
        if case .editIdea = mode { return "Edit Gift Idea" }
        return "New Gift Idea"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Idea") {
                    TextField("e.g. Cashmere scarf, navy", text: $text, axis: .vertical)
                        .lineLimit(1...4)
                        .accessibilityIdentifier("ideaTextField")
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(text)
                        dismiss()
                    }
                    .accessibilityIdentifier("ideaSaveButton")
                    .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .dismissKeyboardOnTap()
    }
}
