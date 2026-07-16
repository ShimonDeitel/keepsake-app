import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            KeepsakeHomeView()
                .tabItem {
                    Label("Vault", systemImage: "gift.fill")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
        .tint(KSTheme.berry)
        .onAppear {
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor(KSTheme.surface)
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}

#Preview {
    RootTabView()
        .environmentObject(KeepsakeStore())
        .environmentObject(PurchaseManager())
}
