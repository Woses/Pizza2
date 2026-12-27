import SwiftUI
import PizzaStorage

@main
struct PizzaApp: App {
    @StateObject private var store = OfferStore()
    @AppStorage("appearance") private var appearance = "system"

    var body: some Scene {
        WindowGroup {
            ComparisonView()
                .modifier(PublicCatalogProvider())
                .environmentObject(store)
                .tint(PizzaTheme.tomato)
                .preferredColorScheme(appearance == "light" ? .light : appearance == "dark" ? .dark : nil)
                #if os(macOS)
                .frame(minWidth: 620, minHeight: 640)
                #endif
        }
        #if os(macOS)
        .defaultSize(width: 940, height: 800)
        #endif
    }
}
