import SwiftUI
import PizzaCore

@main
struct PizzaWatchApp: App {
    var body: some Scene {
        WindowGroup { WatchComparisonView().modifier(PublicCatalogProvider()).tint(.orange) }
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

    @AppStorage("a.quantity") private var quantityA = 1
    @AppStorage("b.quantity") private var quantityB = 1
    @AppStorage("a.delivery") private var deliveryA = 0
    @AppStorage("b.delivery") private var deliveryB = 0

    private func offer(_ name: String, diameter: Int, tray: Bool, cents: Int) -> PizzaOffer? {
        try? PizzaOffer(variety: name, shop: "Schnellvergleich",
                        size: PizzaSize(shape: tray ? .rectangle : .round,
                                        widthCM: tray ? 40 : Double(diameter), heightCM: tray ? 60 : 0), priceCents: cents)
    }
    private var a: PizzaOffer? { offer(varietyA, diameter: diameterA, tray: trayA, cents: centsA) }
    private var b: PizzaOffer? { offer(varietyB, diameter: diameterB, tray: trayB, cents: centsB) }

    private var orderA: PizzaOrder? { a.flatMap { try? PizzaOrder(offer: $0, quantity: quantityA, deliveryCents: deliveryA) } }
    private var orderB: PizzaOrder? { b.flatMap { try? PizzaOrder(offer: $0, quantity: quantityB, deliveryCents: deliveryB) } }

    var body: some View {
        NavigationStack {
            List {
                Section("Ergebnis") {
                    if let a = orderA, let b = orderB {
                        if abs(a.eurosPerDM2 - b.eurosPerDM2) < 1e-10 {
                            Label("Gleicher Flächenpreis", systemImage: "equal.circle.fill").foregroundStyle(.green)
                        } else {
                            let best = a.eurosPerDM2 < b.eurosPerDM2 ? a : b
                            let name = a.eurosPerDM2 < b.eurosPerDM2 ? "Pizza A" : "Pizza B"
                            VStack(alignment: .leading, spacing: 5) {
                                Label("\(name) pro Fläche günstiger", systemImage: "checkmark.circle.fill")
                                    .font(.headline)
                                Text(PizzaFormat.unitPrice(best.eurosPerDM2)).font(.title3.bold())
                            }
                        }
                    } else { Text("Bitte für beide Pizzen einen Preis größer als 0 € einstellen.") }
                }
                Section {
                    NavigationLink {
                        WatchOfferEditor(name: "Pizza A", variety: $varietyA, diameter: $diameterA, tray: $trayA, cents: $centsA, quantity: $quantityA, delivery: $deliveryA)
                    } label: { summary(orderA, name: "Pizza A") }
                    NavigationLink {
                        WatchOfferEditor(name: "Pizza B", variety: $varietyB, diameter: $diameterB, tray: $trayB, cents: $centsB, quantity: $quantityB, delivery: $deliveryB)
                    } label: { summary(orderB, name: "Pizza B") }
                } header: {
                    Text("Pizzen bearbeiten")
                } footer: {
                    Text("Tippe auf Pizza A oder B. Die Eingaben bleiben auf dieser Watch.")
                }
                Section("Öffentlicher Katalog") {
                    NavigationLink {
                        PublicCatalogView()
                    } label: {
                        Label("Öffentliche Preise", systemImage: "globe.europe.africa")
                    }
                }
                Section {
                    NavigationLink("So wird verglichen") {
                        List {
                            Text("Verglichen wird der Preis pro Fläche. Ein dm² entspricht 10 × 10 cm.")
                            Text("Lieferkosten zählen einmal pro Bestellung. Belagmenge und Qualität werden nicht bewertet.")
                        }
                        .navigationTitle("Flächenpreis")
                    }
                } footer: {
                    if varietyA != varietyB { Text("Du vergleichst verschiedene Pizzasorten.") }
                }
            }
            .navigationTitle("Pizza²")
        }
    }

    private func summary(_ order: PizzaOrder?, name: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(name).font(.headline)
            if let order {
                let offer = order.offer
                HStack {
                    Image(PizzaCatalog.artwork(for: offer.variety)).resizable().scaledToFit().frame(width: 32, height: 32).accessibilityHidden(true)
                    Text(offer.variety).font(.caption)
                }
                Text("\(order.quantity) × \(offer.size.label) · \(PizzaFormat.money(Double(order.totalCents) / 100)) gesamt").font(.caption)
                Text(PizzaFormat.unitPrice(order.eurosPerDM2)).foregroundStyle(.orange)
            } else { Text("Einzelpreis fehlt · tippen zum Bearbeiten").font(.caption) }
        }
    }
}

struct WatchOfferEditor: View {
    let name: String
    @Binding var variety: String
    @Binding var diameter: Int
    @Binding var tray: Bool
    @Binding var cents: Int
    @Binding var quantity: Int
    @Binding var delivery: Int

    var body: some View {
        Form {
            Section("Pizza") {
                Picker("Pizzasorte", selection: $variety) {
                    ForEach(PizzaCatalog.varieties, id: \.self) { Text($0).tag($0) }
                }.pickerStyle(.navigationLink)
                if variety == "Beleger" { Text("Beim Beleger hier den Gesamtpreis der Margherita mit allen gewählten Zutaten eintragen.").font(.footnote) }
                Toggle("Blech 40 × 60 cm", isOn: $tray)
                if !tray {
                    Picker("Durchmesser", selection: $diameter) {
                        ForEach(10...100, id: \.self) { Text("\($0) cm").tag($0) }
                    }.pickerStyle(.navigationLink)
                }
            }
            Section("Einzelpreis") {
                Picker("Einzelpreis, Euro", selection: Binding(get: { cents / 100 }, set: { cents = $0 * 100 + cents % 100 })) {
                    ForEach(0...200, id: \.self) { Text("\($0) €").tag($0) }
                }.pickerStyle(.navigationLink)
                Picker("Einzelpreis, Cent", selection: Binding(get: { cents % 100 }, set: { cents = (cents / 100) * 100 + $0 })) {
                    ForEach(0...99, id: \.self) { Text(String(format: "%02d ct", $0)).tag($0) }
                }
                Text("Einzelpreis: \(PizzaFormat.money(Double(cents) / 100))").font(.footnote)
            }
            Section("Bestellung") {
                Stepper("\(quantity) \(quantity == 1 ? "Pizza" : "Pizzen")", value: $quantity, in: 1...100)
                Picker("Lieferkosten, Euro", selection: Binding(get: { delivery / 100 }, set: { delivery = $0 * 100 + delivery % 100 })) {
                    ForEach(0...100, id: \.self) { Text("\($0) €").tag($0) }
                }.pickerStyle(.navigationLink)
                Picker("Lieferkosten, Cent", selection: Binding(get: { delivery % 100 }, set: { delivery = (delivery / 100) * 100 + $0 })) {
                    ForEach(0...99, id: \.self) { Text(String(format: "%02d ct", $0)).tag($0) }
                }
                Text("Lieferkosten einmalig: \(PizzaFormat.money(Double(delivery) / 100))").font(.footnote)
            }
        }.navigationTitle(name)
    }
}
