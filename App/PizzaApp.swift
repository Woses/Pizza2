import SwiftUI

@main
struct PizzaApp: App {
    @StateObject private var store = OfferStore()

    var body: some Scene {
        WindowGroup {
            ComparisonView()
                .environmentObject(store)
                .tint(PizzaTheme.tomato)
                #if os(macOS)
                .frame(minWidth: 620, minHeight: 640)
                #endif
        }
        #if os(macOS)
        .defaultSize(width: 940, height: 800)
        #endif
    }
}
