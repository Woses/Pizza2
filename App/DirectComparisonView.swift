import SwiftUI
import PizzaCore

struct DirectComparisonView: View {
    let first: PizzaOffer
    let second: PizzaOffer
    let onClose: () -> Void
    @State private var countA = 1
    @State private var countB = 1
    @State private var deliveryA = "0"
    @State private var deliveryB = "0"
    @FocusState private var deliveryFocused: Bool

    private var a: PizzaOrder? { order(first, count: countA, delivery: deliveryA) }
    private var b: PizzaOrder? { order(second, count: countB, delivery: deliveryB) }
    private var reference: Double {
        max(first.size.widthCM, first.size.heightCM, second.size.widthCM, second.size.heightCM)
    }
    private func order(_ offer: PizzaOffer, count: Int, delivery: String) -> PizzaOrder? {
        try? PizzaOrder(offer: offer, quantity: count, deliveryCents: PizzaInput.nonnegativeCents(delivery.isEmpty ? "0" : delivery))
    }
    private var resultText: String {
        guard let a, let b else { return "Bitte gib Lieferkosten von 0 bis 1.000 € mit höchstens zwei Nachkommastellen ein." }
        if abs(a.eurosPerDM2 - b.eurosPerDM2) < 1e-10 { return "Beide Bestellungen haben denselben Flächenpreis." }
        let best = a.eurosPerDM2 < b.eurosPerDM2 ? a : b
        let other = a.eurosPerDM2 < b.eurosPerDM2 ? b : a
        let name = a.eurosPerDM2 < b.eurosPerDM2 ? "A" : "B"
        let percentage = (1 - best.eurosPerDM2 / other.eurosPerDM2) * 100
        return "Bestellung \(name) kostet pro dm² \(PizzaFormat.number(percentage)) % weniger. Lieferkosten sind bereits eingerechnet."
    }
    private var shareText: String {
        guard let a, let b else { return "Pizza²" }
        return "Pizza², mein Vergleich\nA: \(first.variety)\(first.recipe.map { " (Beleger, selbst zusammengestellt; " + $0.summary + ")" } ?? ""), \(first.shop), \(countA) × \(first.size.label), insgesamt \(PizzaFormat.money(Double(a.totalCents) / 100)), \(PizzaFormat.unitPrice(a.eurosPerDM2))\nB: \(second.variety)\(second.recipe.map { " (Beleger, selbst zusammengestellt; " + $0.summary + ")" } ?? ""), \(second.shop), \(countB) × \(second.size.label), insgesamt \(PizzaFormat.money(Double(b.totalCents) / 100)), \(PizzaFormat.unitPrice(b.eurosPerDM2))\n\(resultText)\n\(first.isExample || second.isExample ? "Mit Beispielangeboten, keine Live-Preise.\n" : "")Flächenvergleich ohne Bewertung von Belag, Dicke und Qualität."
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    Text("Zwei Angebote, ein fairer Maßstab.").font(.title2.bold())
                    Text("Pro Bestellung kannst du mehrere Pizzen derselben Größe und einmalige Lieferkosten einrechnen. Die gespeicherten Angebote bleiben unverändert.")
                        .foregroundStyle(PizzaTheme.muted)
                    ViewThatFits(in: .horizontal) {
                        HStack(alignment: .top, spacing: 16) {
                            orderCard(first, name: "A", count: $countA, delivery: $deliveryA, order: a).frame(minWidth: 250)
                            orderCard(second, name: "B", count: $countB, delivery: $deliveryB, order: b).frame(minWidth: 250)
                        }
                        VStack(spacing: 16) {
                            orderCard(first, name: "A", count: $countA, delivery: $deliveryA, order: a)
                            orderCard(second, name: "B", count: $countB, delivery: $deliveryB, order: b)
                        }
                    }
                    Text(resultText).font(.headline).padding(20).frame(maxWidth: .infinity, alignment: .leading)
                        .foregroundStyle(.white).background(PizzaTheme.basil, in: RoundedRectangle(cornerRadius: 18))
                    geometry
                    Text("Gesamtfläche = Stückzahl × Fläche einer Pizza\nGesamtpreis = Stückzahl × Einzelpreis + Lieferkosten\nFlächenpreis = Gesamtpreis ÷ Gesamtfläche")
                        .font(.footnote.monospaced()).foregroundStyle(PizzaTheme.muted).textSelection(.enabled)
                    if first.variety != second.variety || first.recipe?.toppings.map(\.name) != second.recipe?.toppings.map(\.name) {
                        Label("Du vergleichst unterschiedliche Sorten oder Beläge.", systemImage: "info.circle").font(.footnote)
                    }
                    Text("Belagmenge, Dicke, Rand, Geschmack und Mindestbestellwert sind nicht berücksichtigt. Prozentwerte beziehen sich auf den Flächenpreis, nicht auf denselben Einkaufsbetrag.")
                        .font(.footnote).foregroundStyle(PizzaTheme.muted)
                    ShareLink(item: shareText) { Label("Vergleich teilen", systemImage: "square.and.arrow.up") }
                        .disabled(a == nil || b == nil)
                }.padding(20)
            }.foregroundStyle(PizzaTheme.ink).background(PizzaTheme.canvas)
                .safeAreaInset(edge: .top, spacing: 0) {
                    HStack {
                        Button {
                            deliveryFocused = false
                            onClose()
                        } label: {
                            Label("Zur Übersicht", systemImage: "chevron.left")
                                .frame(minHeight: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.bordered)
                        .accessibilityIdentifier("returnToOffers")
                        #if os(macOS)
                        .keyboardShortcut(.cancelAction)
                        #endif
                        Spacer()
                    }
                    .padding(.horizontal, 20).padding(.vertical, 8)
                    .background(PizzaTheme.surface)
                    .overlay(alignment: .bottom) { Divider() }
                }
                .navigationTitle("Direktvergleich")
                #if os(iOS)
                .navigationBarTitleDisplayMode(.inline)
                .scrollDismissesKeyboard(.interactively)
                .toolbar { ToolbarItemGroup(placement: .keyboard) { Spacer(); Button("Fertig") { deliveryFocused = false } } }
                #endif
        }
        #if os(macOS)
        .frame(minWidth: 620, idealWidth: 720, minHeight: 420, idealHeight: 680)
        #endif
    }

    private func orderCard(_ offer: PizzaOffer, name: String, count: Binding<Int>, delivery: Binding<String>, order: PizzaOrder?) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Group { if let recipe = offer.recipe { RecipePizzaView(ingredients: recipe.toppings.map(\.name)) } else { Image(PizzaCatalog.artwork(for: offer.variety)).resizable().scaledToFit() } }.frame(width: 56, height: 56).accessibilityHidden(true)
                Text("Bestellung \(name)").font(.headline)
            }
            Text(offer.variety).font(.headline)
            Text(offer.shop).foregroundStyle(PizzaTheme.muted)
            if let recipe = offer.recipe { Text("Beleger · selbst zusammengestellt").font(.caption.bold()); Text(recipe.summary).font(.footnote).foregroundStyle(PizzaTheme.muted) }
            if offer.isExample {
                Text(offer.exampleSnapshot.map { "Beispiel · Abruf \($0)" } ?? "Beispiel · eigene Werte")
                    .font(.caption).foregroundStyle(PizzaTheme.muted)
            }
            Text("\(offer.size.label) · \(PizzaFormat.money(offer.priceEUR)) pro Stück").font(.subheadline)
            Stepper("\(count.wrappedValue) \(count.wrappedValue == 1 ? "Pizza" : "Pizzen")", value: count, in: 1...100)
                .accessibilityLabel("Stückzahl Bestellung \(name)")
            VStack(alignment: .leading, spacing: 6) {
                Text("Lieferkosten einmalig (€)").font(.subheadline)
                TextField("0,00", text: delivery).textFieldStyle(.roundedBorder)
                    .focused($deliveryFocused)
                    .accessibilityLabel("Lieferkosten Bestellung \(name) in Euro")
                    #if os(iOS)
                    .keyboardType(.decimalPad)
                    #endif
            }
            Divider()
            if let order {
                LabeledContent("Gesamt", value: PizzaFormat.money(Double(order.totalCents) / 100))
                LabeledContent("Fläche", value: PizzaFormat.number(order.areaDM2, digits: 2) + " dm²")
                Text(PizzaFormat.unitPrice(order.eurosPerDM2)).font(.title2.bold()).foregroundStyle(PizzaTheme.tomato)
            } else { Text("Lieferkosten bitte prüfen.").foregroundStyle(PizzaTheme.tomato) }
        }.frame(maxWidth: .infinity, alignment: .leading).padding(18)
            .background(PizzaTheme.surface, in: RoundedRectangle(cornerRadius: 18))
            .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(PizzaTheme.border))
    }
    private var geometry: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Größen im selben Maßstab").font(.headline)
            HStack(alignment: .bottom, spacing: 20) {
                outline(first.size, name: "A")
                outline(second.size, name: "B")
            }.frame(maxWidth: .infinity)
            Text("Die Umrisse zeigen jeweils eine Pizza, unabhängig von der bestellten Stückzahl. Eine doppelt so breite runde Pizza hat die vierfache Fläche.")
                .font(.caption).foregroundStyle(PizzaTheme.muted)
        }.padding(18).background(PizzaTheme.surface, in: RoundedRectangle(cornerRadius: 18))
    }
    private func outline(_ size: PizzaSize, name: String) -> some View {
        VStack(spacing: 8) {
            Group {
                if size.shape == .round { Circle().stroke(PizzaTheme.tomato, lineWidth: 2) }
                else { Rectangle().stroke(PizzaTheme.tomato, lineWidth: 2) }
            }.frame(width: size.widthCM / reference * 100,
                    height: (size.shape == .round ? size.widthCM : size.heightCM) / reference * 100)
                .frame(width: 110, height: 110, alignment: .bottom)
                .accessibilityHidden(true)
            Text("\(name): \(size.label)").font(.caption).multilineTextAlignment(.center)
        }.frame(maxWidth: .infinity)
    }
}
