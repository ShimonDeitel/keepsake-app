import SwiftUI

struct KeepsakeHomeView: View {
    @EnvironmentObject private var store: KeepsakeStore
    @EnvironmentObject private var purchases: PurchaseManager

    @State private var sheetMode: KeepsakeSheetMode?
    @State private var deletingPerson: Person?

    var body: some View {
        NavigationStack {
            ZStack {
                KSTheme.backdrop.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        HStack {
                            Text("Keepsake")
                                .font(KSTheme.titleFont)
                                .foregroundStyle(KSTheme.ink)
                            Spacer()
                            Button {
                                if store.canAddPerson(isPro: purchases.isPro) {
                                    sheetMode = .addPerson
                                } else {
                                    sheetMode = .paywall
                                }
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 24))
                                    .foregroundStyle(KSTheme.gold)
                            }
                            .accessibilityIdentifier("addPersonButton")
                        }
                        .padding(.horizontal, 18)
                        .padding(.top, 8)

                        if store.people.isEmpty {
                            emptyState
                        } else {
                            VStack(spacing: 14) {
                                ForEach(store.people) { person in
                                    NavigationLink {
                                        PersonVaultView(personID: person.id)
                                    } label: {
                                        PersonCard(person: person)
                                    }
                                    .buttonStyle(.plain)
                                    .contextMenu {
                                        Button {
                                            sheetMode = .editPerson(person)
                                        } label: {
                                            Label("Edit", systemImage: "pencil")
                                        }
                                        Button(role: .destructive) {
                                            deletingPerson = person
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, 18)

                            if !purchases.isPro {
                                Text("Free plan: \(store.people.count)/\(KeepsakeStore.freePersonLimit) people tracked")
                                    .font(.caption)
                                    .foregroundStyle(KSTheme.inkFaded)
                                    .padding(.horizontal, 18)
                            }
                        }
                    }
                    .padding(.bottom, 24)
                }
            }
            .navigationBarHidden(true)
            .sheet(item: $sheetMode) { mode in
                switch mode {
                case .paywall:
                    PaywallView().environmentObject(purchases)
                case .addPerson, .editPerson:
                    PersonEditSheet(mode: mode) { name, note in
                        switch mode {
                        case .addPerson:
                            store.addPerson(name: name, occasionNote: note, isPro: purchases.isPro)
                        case .editPerson(let p):
                            store.updatePerson(p.id, name: name, occasionNote: note)
                        default: break
                        }
                    }
                case .addIdea, .editIdea:
                    EmptyView()
                }
            }
            .confirmationDialog(
                "Remove \(deletingPerson?.name ?? "Person")?",
                isPresented: Binding(
                    get: { deletingPerson != nil },
                    set: { if !$0 { deletingPerson = nil } }
                ),
                titleVisibility: .visible
            ) {
                Button("Remove", role: .destructive) {
                    if let deletingPerson {
                        store.deletePerson(deletingPerson.id)
                    }
                    deletingPerson = nil
                }
                Button("Cancel", role: .cancel) { deletingPerson = nil }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "gift")
                .font(.system(size: 34))
                .foregroundStyle(KSTheme.inkFaded)
            Text("No one in your vault yet. Tap + to add someone.")
                .font(.subheadline)
                .foregroundStyle(KSTheme.inkFaded)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}

private struct PersonCard: View {
    let person: Person

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle().fill(KSTheme.surfaceRaised)
                Image(systemName: "gift.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(KSTheme.berryBright)
            }
            .frame(width: 48, height: 48)

            VStack(alignment: .leading, spacing: 3) {
                Text(person.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(KSTheme.ink)
                if !person.occasionNote.isEmpty {
                    Text(person.occasionNote)
                        .font(.caption)
                        .foregroundStyle(KSTheme.inkFaded)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(person.wrappedCount)")
                    .font(.headline)
                    .foregroundStyle(KSTheme.gold)
                Text(person.wrappedCount == 1 ? "idea" : "ideas")
                    .font(.caption2)
                    .foregroundStyle(KSTheme.inkFaded)
            }

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(KSTheme.inkFaded)
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 16).fill(KSTheme.surface))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(KSTheme.rule, lineWidth: 1)
        )
    }
}

/// The quirky signature feature: each gift idea renders as a wrapped present
/// box. Tapping it plays a bow-untying / lid-flipping reveal animation and
/// flips the card over to show the idea text — like literally unwrapping a
/// gift, distinct from a plain list-and-form utility.
struct PersonVaultView: View {
    let personID: UUID
    @EnvironmentObject private var store: KeepsakeStore
    @EnvironmentObject private var purchases: PurchaseManager

    @State private var sheetMode: KeepsakeSheetMode?
    @State private var deletingIdea: GiftIdea?

    private var person: Person? { store.person(personID) }

    var body: some View {
        ZStack {
            KSTheme.backdrop.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if let person {
                        HStack {
                            Text("Gift Vault")
                                .font(KSTheme.headlineFont)
                                .foregroundStyle(KSTheme.ink)
                            Spacer()
                            Button {
                                sheetMode = .addIdea(personID: person.id)
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 22))
                                    .foregroundStyle(KSTheme.gold)
                            }
                            .accessibilityIdentifier("addIdeaButton")
                        }
                        .padding(.horizontal, 18)
                        .padding(.top, 8)

                        if person.ideas.isEmpty {
                            Text("No gift ideas saved yet for \(person.name).")
                                .font(.subheadline)
                                .foregroundStyle(KSTheme.inkFaded)
                                .padding(.horizontal, 18)
                                .padding(.top, 30)
                        } else {
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                                ForEach(person.ideas) { idea in
                                    GiftBoxCard(
                                        idea: idea,
                                        onUnwrap: {
                                            Haptics.success()
                                            store.unwrapIdea(personID: person.id, ideaID: idea.id)
                                        },
                                        onRewrap: {
                                            Haptics.light()
                                            store.rewrapIdea(personID: person.id, ideaID: idea.id)
                                        },
                                        onEdit: {
                                            sheetMode = .editIdea(personID: person.id, idea: idea)
                                        },
                                        onDelete: {
                                            Haptics.warning()
                                            deletingIdea = idea
                                        }
                                    )
                                }
                            }
                            .padding(.horizontal, 18)
                        }
                    } else {
                        Text("Person not found.")
                            .foregroundStyle(KSTheme.inkFaded)
                    }
                }
                .padding(.bottom, 24)
            }
        }
        .navigationTitle(person?.name ?? "Vault")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $sheetMode) { mode in
            switch mode {
            case .paywall:
                PaywallView().environmentObject(purchases)
            case .addIdea(let pid):
                IdeaEditSheet(mode: mode) { text in
                    store.addIdea(to: pid, text: text)
                }
            case .editIdea(let pid, let idea):
                IdeaEditSheet(mode: mode) { text in
                    store.updateIdea(personID: pid, ideaID: idea.id, text: text)
                }
            case .addPerson, .editPerson:
                EmptyView()
            }
        }
        .confirmationDialog(
            "Remove this gift idea?",
            isPresented: Binding(
                get: { deletingIdea != nil },
                set: { if !$0 { deletingIdea = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Remove", role: .destructive) {
                if let deletingIdea, let person {
                    store.deleteIdea(personID: person.id, ideaID: deletingIdea.id)
                }
                deletingIdea = nil
            }
            Button("Cancel", role: .cancel) { deletingIdea = nil }
        }
    }
}

private struct GiftBoxCard: View {
    let idea: GiftIdea
    let onUnwrap: () -> Void
    let onRewrap: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void

    @State private var isFlipped: Bool = false

    var body: some View {
        ZStack {
            if idea.isWrapped {
                wrappedFace
            } else {
                unwrappedFace
            }
        }
        .frame(height: 140)
        .background(RoundedRectangle(cornerRadius: 16).fill(KSTheme.surface))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(idea.isWrapped ? KSTheme.gold.opacity(0.4) : KSTheme.berry.opacity(0.4), lineWidth: 1.5)
        )
        .rotation3DEffect(.degrees(isFlipped ? 0 : 0), axis: (x: 0, y: 1, z: 0))
        .onAppear { isFlipped = !idea.isWrapped }
        .accessibilityIdentifier(idea.isWrapped ? "wrappedBox_\(idea.text)" : "unwrappedBox_\(idea.text)")
        .contextMenu {
            Button { onEdit() } label: { Label("Edit", systemImage: "pencil") }
            Button(role: .destructive) { onDelete() } label: { Label("Delete", systemImage: "trash") }
        }
    }

    private var wrappedFace: some View {
        Button {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                isFlipped = true
            }
            onUnwrap()
        } label: {
            VStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(KSTheme.berry)
                        .frame(width: 64, height: 50)
                    Rectangle()
                        .fill(KSTheme.gold)
                        .frame(width: 10, height: 50)
                    Rectangle()
                        .fill(KSTheme.gold)
                        .frame(width: 64, height: 10)
                    Image(systemName: "bow.and.arrow")
                        .opacity(0)
                }
                Text("Tap to unwrap")
                    .font(.caption2)
                    .foregroundStyle(KSTheme.inkFaded)
            }
        }
        .buttonStyle(.plain)
    }

    private var unwrappedFace: some View {
        Button {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                isFlipped = false
            }
            onRewrap()
        } label: {
            VStack(spacing: 6) {
                Image(systemName: "sparkles")
                    .font(.system(size: 18))
                    .foregroundStyle(KSTheme.goldBright)
                Text(idea.text)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(KSTheme.ink)
                    .multilineTextAlignment(.center)
                    .lineLimit(4)
                    .padding(.horizontal, 8)
            }
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    KeepsakeHomeView()
        .environmentObject(KeepsakeStore())
        .environmentObject(PurchaseManager())
}
