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
    @AppStorage("a.rating") private var ratingA = 0
    @AppStorage("b.rating") private var ratingB = 0

    private func offer(_ name: String, diameter: Int, tray: Bool, cents: Int, rating: Int) -> PizzaOffer? {
        try? PizzaOffer(variety: name, shop: "Schnellvergleich",
                        size: PizzaSize(shape: tray ? .rectangle : .round,
                                        widthCM: tray ? 40 : Double(diameter), heightCM: tray ? 60 : 0), priceCents: cents,
                        rating: (1...5).contains(rating) ? rating : nil)
    }
    private var a: PizzaOffer? { offer(varietyA, diameter: diameterA, tray: trayA, cents: centsA, rating: ratingA) }
    private var b: PizzaOffer? { offer(varietyB, diameter: diameterB, tray: trayB, cents: centsB, rating: ratingB) }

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
                    ratingSummary
                }
                Section {
                    NavigationLink {
                        WatchOfferEditor(name: "Pizza A", variety: $varietyA, diameter: $diameterA, tray: $trayA, cents: $centsA, quantity: $quantityA, delivery: $deliveryA)
                    } label: { summary(orderA, name: "Pizza A", rating: ratingA) }
                    NavigationLink {
                        WatchOfferEditor(name: "Pizza B", variety: $varietyB, diameter: $diameterB, tray: $trayB, cents: $centsB, quantity: $quantityB, delivery: $deliveryB)
                    } label: { summary(orderB, name: "Pizza B", rating: ratingB) }
                } header: {
                    Text("Pizzen bearbeiten")
                } footer: {
                    Text("Tippe auf Pizza A oder B. Die Eingaben bleiben auf dieser Watch.")
                }
                Section {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Pizza A").font(.caption)
                        WatchStarRating(rating: $ratingA)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Pizza B").font(.caption)
                        WatchStarRating(rating: $ratingB)
                    }
                } header: {
                    Text("Deine Bewertung")
                } footer: {
                    Text("Bewertung nur auf dieser Watch. Erneut auf denselben Stern tippen entfernt sie.")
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
                            Text("Sterne sind deine eigene Bewertung. Jede bewertete Pizza zählt im Durchschnitt gleich und der Preis bleibt unverändert.")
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

    private var ratingSummary: some View {
        let summary = PizzaRatings.summary(for: [a, b].compactMap { $0 })
        let countText = summary.count == 1 ? "1 Pizza bewertet" : "\(summary.count) Pizzen bewertet"
        let shortCount = summary.count == 1 ? "1 Pizza" : "\(summary.count) Pizzen"
        return Group {
            if let average = summary.average {
                Label("Ø \(PizzaFormat.rating(average)) ★ · \(shortCount)", systemImage: "star.fill")
                    .font(.footnote)
                    .foregroundStyle(.orange)
                    .accessibilityLabel("Durchschnittliche Bewertung: \(PizzaFormat.rating(average)) von 5 Sternen, \(countText)")
            } else {
                Text("Noch keine Bewertung")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func summary(_ order: PizzaOrder?, name: String, rating: Int) -> some View {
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
                if (1...5).contains(rating) {
                    Text(String(repeating: "★", count: rating) + String(repeating: "☆", count: 5 - rating))
                        .font(.caption)
                        .foregroundStyle(.orange)
                        .accessibilityLabel("Bewertung: \(rating) von 5 Sternen")
                }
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
                if variety == "Beleger" {
                    NavigationLink {
                        WatchBelegerPicker(selection: $variety)
                    } label: {
                        Label("Beleger-Vorschlag wählen", systemImage: "list.bullet")
                    }
                    Text("Ein Beleger wird selbst aus einer Margherita-Basis und Belägen zusammengestellt. Trag hier den Gesamtpreis der Margherita mit allen gewählten Zutaten ein.")
                        .font(.footnote)
                }
                if let match = PizzaIngredients.match(variety, in: PizzaIngredients.sortedTemplateList) {
                    Text("Zutaten: \(PizzaIngredients.summary(for: match))")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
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

struct WatchStarRating: View {
    @Binding var rating: Int

    var body: some View {
        HStack(spacing: 0) {
            ForEach(1...5, id: \.self) { star in
                Button {
                    rating = rating == star ? 0 : star
                } label: {
                    Image(systemName: star <= rating ? "star.fill" : "star")
                        .font(.title3)
                        .foregroundStyle(star <= rating ? Color.orange : Color.gray)
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(rating == star ? "Bewertung entfernen" : "Mit \(star) von 5 Sternen bewerten")
                .accessibilityValue(rating == 0 ? "Nicht bewertet" : "\(rating) von 5 Sternen")
                .accessibilityHint(rating == star ? "Entfernt die Bewertung." : "Setzt die Bewertung auf \(star) von 5 Sternen.")
            }
        }
        .accessibilityElement(children: .contain)
    }
}

struct WatchBelegerPicker: View {
    @Binding var selection: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        List(PizzaIngredients.sortedTemplateList) { item in
            Button {
                selection = item.name
                dismiss()
            } label: {
                VStack(alignment: .leading, spacing: 3) {
                    Text(item.name).font(.headline)
                    Text(PizzaIngredients.summary(for: item))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(item.name), \(PizzaIngredients.summary(for: item))")
        }
        .safeAreaInset(edge: .bottom) {
            Text("Vorschläge mit Zutaten. Wähle eine Sorte; der Name wird übernommen und die Zutaten erscheinen im Editor.")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 8)
                .padding(.bottom, 4)
        }
        .navigationTitle("Beleger-Vorschlag")
    }
}
