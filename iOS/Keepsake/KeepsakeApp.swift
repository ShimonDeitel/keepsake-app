import SwiftUI

@main
struct KeepsakeApp: App {
    @StateObject private var store = KeepsakeStore()
    @StateObject private var purchases = PurchaseManager()
    @AppStorage("keepsake_haptics_enabled") private var hapticsEnabled: Bool = true

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(store)
                .environmentObject(purchases)
                .preferredColorScheme(.dark)
                .onAppear {
                    Haptics.enabled = hapticsEnabled
                }
        }
    }
}
