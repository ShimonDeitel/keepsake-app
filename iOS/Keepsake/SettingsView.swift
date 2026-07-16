import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: KeepsakeStore
    @EnvironmentObject private var purchases: PurchaseManager
    @AppStorage("keepsake_haptics_enabled") private var hapticsEnabled: Bool = true
    @AppStorage("keepsake_default_wrapped") private var defaultWrapped: Bool = true

    @State private var showingDeleteConfirm = false
    @State private var sheetMode: KeepsakeSheetMode?

    var body: some View {
        NavigationStack {
            ZStack {
                KSTheme.backdrop.ignoresSafeArea()

                Form {
                    Section {
                        if purchases.isPro {
                            HStack {
                                Image(systemName: "checkmark.seal.fill").foregroundStyle(KSTheme.gold)
                                Text("Keepsake Pro unlocked")
                                    .foregroundStyle(KSTheme.ink)
                            }
                        } else {
                            Button {
                                sheetMode = .paywall
                            } label: {
                                HStack {
                                    Image(systemName: "star.fill").foregroundStyle(KSTheme.gold)
                                    Text("Unlock Keepsake Pro")
                                        .foregroundStyle(KSTheme.ink)
                                    Spacer()
                                    Image(systemName: "chevron.right").foregroundStyle(KSTheme.inkFaded)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Section("People") {
                        ForEach(store.people) { person in
                            HStack {
                                Text(person.name).foregroundStyle(KSTheme.ink)
                                Spacer()
                                Text("\(person.ideas.count) ideas")
                                    .font(.caption)
                                    .foregroundStyle(KSTheme.inkFaded)
                                Button {
                                    sheetMode = .editPerson(person)
                                } label: {
                                    Image(systemName: "pencil.circle").foregroundStyle(KSTheme.inkFaded)
                                }
                                .buttonStyle(.plain)
                                .accessibilityIdentifier("editPerson_\(person.name)")
                            }
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    store.deletePerson(person.id)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                                .accessibilityIdentifier("deletePersonSwipe_\(person.name)")
                            }
                        }
                        .onMove { source, destination in
                            store.movePeople(from: source, to: destination)
                        }

                        Button {
                            if store.canAddPerson(isPro: purchases.isPro) {
                                sheetMode = .addPerson
                            } else {
                                sheetMode = .paywall
                            }
                        } label: {
                            Label("Add Person", systemImage: "plus.circle")
                                .foregroundStyle(KSTheme.gold)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("settingsAddPersonButton")

                        if !purchases.isPro {
                            Text("\(store.people.count)/\(KeepsakeStore.freePersonLimit) free people used")
                                .font(.caption)
                                .foregroundStyle(KSTheme.inkFaded)
                        }
                    }

                    Section("Preferences") {
                        Toggle(isOn: $hapticsEnabled) {
                            Label("Haptics", systemImage: "hand.tap.fill")
                                .foregroundStyle(KSTheme.ink)
                        }
                        .tint(KSTheme.berry)
                        .onChange(of: hapticsEnabled) { _, newValue in
                            Haptics.enabled = newValue
                        }

                        Toggle(isOn: $defaultWrapped) {
                            Label("New ideas start wrapped", systemImage: "gift")
                                .foregroundStyle(KSTheme.ink)
                        }
                        .tint(KSTheme.berry)

                        Button {
                            Task { await purchases.restore() }
                        } label: {
                            Label("Restore Purchases", systemImage: "arrow.clockwise")
                                .foregroundStyle(KSTheme.ink)
                        }
                        .buttonStyle(.plain)
                    }

                    Section("About") {
                        Link(destination: URL(string: "https://shimondeitel.github.io/keepsake-site/privacy.html")!) {
                            Label("Privacy Policy", systemImage: "hand.raised.fill")
                                .foregroundStyle(KSTheme.ink)
                        }
                        Link(destination: URL(string: "https://shimondeitel.github.io/keepsake-site/support.html")!) {
                            Label("Support", systemImage: "questionmark.circle")
                                .foregroundStyle(KSTheme.ink)
                        }
                        Link(destination: URL(string: "mailto:s0533495227@gmail.com")!) {
                            Label("Contact Support", systemImage: "envelope.fill")
                                .foregroundStyle(KSTheme.ink)
                        }
                        HStack {
                            Text("Version").foregroundStyle(KSTheme.ink)
                            Spacer()
                            Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                                .foregroundStyle(KSTheme.inkFaded)
                        }
                    }

                    Section {
                        Button(role: .destructive) {
                            showingDeleteConfirm = true
                        } label: {
                            Label("Delete All Data", systemImage: "trash.fill")
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .navigationTitle("Settings")
            .toolbar { EditButton() }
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
            .alert("Delete All Data?", isPresented: $showingDeleteConfirm) {
                Button("Cancel", role: .cancel) {}
                Button("Delete Everything", role: .destructive) {
                    store.deleteAllData()
                }
            } message: {
                Text("This permanently removes every person and gift idea. This cannot be undone.")
            }
        }
        .dismissKeyboardOnTap()
    }
}

#Preview {
    SettingsView()
        .environmentObject(KeepsakeStore())
        .environmentObject(PurchaseManager())
}
