import SwiftUI
import PizzaCore

@main
struct PizzaWatchApp: App {
    var body: some Scene {
        WindowGroup { WatchComparisonView().tint(.orange) }
    }
}

struct WatchComparisonView: View {
    @AppStorage("a.diameter") private var diameterA = 28
    @AppStorage("b.diameter") private var diameterB = 32
    @AppStorage("a.tray") private var trayA = false
    @AppStorage("b.tray") private var trayB = false
    @AppStorage("a.cents") private var centsA = 850
    @AppStorage("b.cents") private var centsB = 1000
    @AppStorage("a.variety") private var varietyA = "Margherita"
    @AppStorage("b.variety") private var varietyB = "Margherita"

    private func offer(_ name: String, diameter: Int, tray: Bool, cents: Int) -> PizzaOffer? {
        try? PizzaOffer(variety: name, shop: "Schnellvergleich",
                        size: PizzaSize(shape: tray ? .rectangle : .round,
                                        widthCM: tray ? 40 : Double(diameter), heightCM: tray ? 60 : 0), priceCents: cents)
    }
    private var a: PizzaOffer? { offer(varietyA, diameter: diameterA, tray: trayA, cents: centsA) }
    private var b: PizzaOffer? { offer(varietyB, diameter: diameterB, tray: trayB, cents: centsB) }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if let a, let b {
                        if abs(a.eurosPerDM2 - b.eurosPerDM2) < 1e-10 {
                            Label("Gleicher Flächenpreis", systemImage: "equal.circle.fill").foregroundStyle(.green)
                        } else {
                            let best = a.eurosPerDM2 < b.eurosPerDM2 ? a : b
                            let name = a.eurosPerDM2 < b.eurosPerDM2 ? "Pizza A" : "Pizza B"
                            VStack(alignment: .leading, spacing: 5) {
                                Text("\(name) lohnt sich mehr").font(.headline).foregroundStyle(.green)
                                Text(PizzaFormat.unitPrice(best.eurosPerDM2)).font(.title3.bold())
                            }
                        }
                    } else { Text("Bitte für beide Pizzen einen Preis größer als 0 € einstellen.") }
                }
                Section("Direkt vergleichen") {
                    NavigationLink {
                        WatchOfferEditor(name: "Pizza A", variety: $varietyA, diameter: $diameterA, tray: $trayA, cents: $centsA)
                    } label: { summary(a, name: "Pizza A") }
                    NavigationLink {
                        WatchOfferEditor(name: "Pizza B", variety: $varietyB, diameter: $diameterB, tray: $trayB, cents: $centsB)
                    } label: { summary(b, name: "Pizza B") }
                }
                Text("Startwerte zum Ausprobieren. Tippe auf eine Pizza und trag deinen Preis ein.")
                    .font(.footnote).foregroundStyle(.secondary)
                Text("Verglichen wird die Fläche, ohne Lieferkosten und Belagmenge.")
                    .font(.footnote).foregroundStyle(.secondary)
                if varietyA != varietyB {
                    Text("Du vergleichst verschiedene Pizzasorten.").font(.footnote).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Pizza²")
        }
    }

    private func summary(_ offer: PizzaOffer?, name: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(name).font(.headline)
            if let offer {
                HStack {
                    Image(PizzaCatalog.artwork(for: offer.variety)).resizable().scaledToFit().frame(width: 32, height: 32).accessibilityHidden(true)
                    Text(offer.variety).font(.caption)
                }
                Text("\(offer.size.label) · \(PizzaFormat.money(offer.priceEUR))").font(.caption)
                Text(PizzaFormat.unitPrice(offer.eurosPerDM2)).foregroundStyle(.orange)
            } else { Text("Preis einstellen").font(.caption) }
        }
    }
}

struct WatchOfferEditor: View {
    let name: String
    @Binding var variety: String
    @Binding var diameter: Int
    @Binding var tray: Bool
    @Binding var cents: Int

    var body: some View {
        Form {
            Picker("Pizzasorte", selection: $variety) {
                ForEach(PizzaCatalog.varieties, id: \.self) { Text($0).tag($0) }
            }
            Toggle("Blech 40 × 60 cm", isOn: $tray)
            if !tray {
                Picker("Durchmesser", selection: $diameter) {
                    ForEach(10...100, id: \.self) { Text("\($0) cm").tag($0) }
                }
            }
            Picker("Euro", selection: Binding(get: { cents / 100 }, set: { cents = $0 * 100 + cents % 100 })) {
                ForEach(0...200, id: \.self) { Text("\($0) €").tag($0) }
            }
            Picker("Cent", selection: Binding(get: { cents % 100 }, set: { cents = (cents / 100) * 100 + $0 })) {
                ForEach(0...99, id: \.self) { Text(String(format: "%02d ct", $0)).tag($0) }
            }
            Text("Gesamtpreis: \(PizzaFormat.money(Double(cents) / 100))").font(.footnote)
        }.navigationTitle(name)
    }
}
