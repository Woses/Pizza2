import SwiftUI
import PizzaCore

enum PizzaTheme {
    static let tomato = Color("Tomato")
    static let basil = Color(red: 0.07, green: 0.24, blue: 0.18)
    static let canvas = Color("Canvas")
    static let surface = Color("Surface")
    static let ink = Color("Ink")
    static let muted = Color("MutedInk")
    static let border = Color("Border")
}

struct ComparisonView: View {
    @EnvironmentObject private var store: OfferStore
    @State private var variety = ""
    @State private var shop = ""
    @State private var showEditor = false
    @State private var editing: PizzaOffer?
    @State private var deleting: PizzaOffer?
    @State private var showMath = false
    @State private var query = ""
    @State private var favoritesOnly = false
    @State private var scope: OfferScope = .all
    @State private var budget = ""
    @State private var asTemplate = false

    private var varieties: [String] { Array(Set(store.offers.map(\.variety))).sorted() }
    private var shops: [String] { Array(Set(store.offers.map(\.shop))).sorted() }
    private var ranked: [PizzaOffer] {
        PizzaComparison.ranked(store.offers, variety: variety.isEmpty ? nil : variety, shop: shop.isEmpty ? nil : shop, query: query, favoritesOnly: favoritesOnly,
                               scope: scope, maximumPriceCents: try? PizzaInput.cents(budget))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header
                    if store.offers.isEmpty { emptyState }
                    else {
                        filters
                        if let best = ranked.first {
                            bestValue(best)
                            HStack {
                                Text("Dein Vergleich").font(.title2.bold())
                                Spacer()
                                Text(ranked.count == 1 ? "1 Angebot" : "\(ranked.count) Angebote").foregroundStyle(PizzaTheme.muted)
                            }
                            LazyVStack(spacing: 12) {
                                ForEach(Array(ranked.enumerated()), id: \.element.id) { index, offer in
                                    offerCard(offer, rank: index + 1, best: best)
                                }
                            }
                        } else {
                            ContentUnavailableView("Keine passenden Angebote", systemImage: "line.3.horizontal.decrease.circle",
                                                   description: Text("Ändere deine Filter oder füge ein passendes Angebot hinzu."))
                            Button("Filter zurücksetzen") { resetFilters() }
                        }
                        if store.offers.contains(where: \.isExample) {
                            Label(store.offers.contains(where: { $0.isExample && $0.exampleSnapshot == nil })
                                  ? "Beispiele mit eigenen oder älteren fiktiven Werten. Aktualisiere sie auf öffentliche Preisbeispiele."
                                  : "Öffentliche Preisbeispiele, Abruf \(PizzaExamples.snapshotDate). Geschäftsnamen ersetzt, keine Live-Preise.", systemImage: "info.circle")
                                .font(.footnote).foregroundStyle(PizzaTheme.muted)
                            Button("Beispielangebote aktualisieren") { store.addExamples() }.font(.footnote)
                            Button("Beispielangebote entfernen", role: .destructive) { store.removeExamples() }
                                .font(.footnote)
                        } else {
                            Button("Öffentliche Preisbeispiele hinzufügen") { store.addExamples() }
                                .font(.footnote)
                        }
                    }
                    Text("Die Sortenbilder sind symbolische Illustrationen, keine Produktfotos.").font(.caption).foregroundStyle(PizzaTheme.muted)
                    Button { showMath = true } label: { Label("Wie wird gerechnet?", systemImage: "function") }
                        .font(.subheadline)
                }
                .padding(24)
                .frame(maxWidth: 860)
                .frame(maxWidth: .infinity)
            }
            .foregroundStyle(PizzaTheme.ink)
            .background(PizzaTheme.canvas)
            .navigationTitle("Pizza²")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { editing = nil; asTemplate = false; showEditor = true } label: { Label("Angebot hinzufügen", systemImage: "plus") }
                        .keyboardShortcut("n", modifiers: .command)
                }
            }
            .sheet(isPresented: $showEditor) { OfferEditor(offer: editing, asTemplate: asTemplate).environmentObject(store) }
            .sheet(isPresented: $showMath) { CalculationView() }
            .alert("Das hat nicht geklappt", isPresented: Binding(get: { store.errorMessage != nil }, set: { if !$0 { store.errorMessage = nil } })) {
                Button("OK") { store.errorMessage = nil }
            } message: { Text(store.errorMessage ?? "") }
            .confirmationDialog("Angebot entfernen?", isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } }), titleVisibility: .visible) {
                Button("Entfernen", role: .destructive) { if let deleting { store.remove(deleting) }; deleting = nil }
                Button("Abbrechen", role: .cancel) { deleting = nil }
            }
            .onChange(of: varieties) { _, values in if !values.contains(variety) { variety = "" } }
            .onChange(of: shops) { _, values in if !values.contains(shop) { shop = "" } }
        }
    }

    private var header: some View {
        HStack(spacing: 16) {
            Image("PizzaLogo").resizable().scaledToFit().frame(width: 84, height: 84)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 6) {
                Text("Mehr Pizza fürs Geld.").font(.largeTitle.bold())
                Text("Rund oder Blech? Vergleich den Preis pro dm².")
                    .foregroundStyle(PizzaTheme.muted)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 18) {
            Image("PizzaLogo").resizable().scaledToFit().frame(width: 128, height: 128).accessibilityHidden(true)
            Text("Was kostet deine Lieblingspizza?").font(.title2.bold())
            Text("Trag Sorte, Geschäft, Größe und Preis ein. Pizza² zeigt dir, wo du die meiste Fläche für dein Geld bekommst.")
                .multilineTextAlignment(.center).foregroundStyle(PizzaTheme.muted).frame(maxWidth: 420)
            Button("Erstes Angebot hinzufügen") { editing = nil; asTemplate = false; showEditor = true }.buttonStyle(.borderedProminent)
            Button("Mit öffentlichen Preisbeispielen ausprobieren") { store.addExamples() }
        }
        .padding(32).frame(maxWidth: .infinity)
        .background(PizzaTheme.surface, in: RoundedRectangle(cornerRadius: 24))
    }

    private func resetFilters() {
        variety = ""; shop = ""; query = ""; budget = ""; favoritesOnly = false; scope = .all
    }

    private var filters: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Label("Finde deine Pizza", systemImage: "slider.horizontal.3").font(.headline)
                Spacer()
                Button("Zurücksetzen") { resetFilters() }.font(.caption)
            }
            TextField("Sorte oder Geschäft suchen", text: $query).textFieldStyle(.roundedBorder)
                .accessibilityLabel("Sorte oder Geschäft suchen")
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 16) { varietyPicker; shopPicker }
                VStack(alignment: .leading, spacing: 12) { varietyPicker; shopPicker }
            }
            Picker("Angebote", selection: $scope) {
                ForEach(OfferScope.allCases) { Text($0.title).tag($0) }
            }.pickerStyle(.segmented)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 20) { favoriteFilter; budgetField }
                VStack(alignment: .leading, spacing: 12) { favoriteFilter; budgetField }
            }
            if !budget.isEmpty && (try? PizzaInput.cents(budget)) == nil {
                Text("Preislimit bitte als Betrag eingeben, z. B. 12,50. Der Filter greift erst bei einem gültigen Betrag.")
                    .font(.footnote).foregroundStyle(PizzaTheme.tomato)
            }
        }.padding(20)
            .background(PizzaTheme.surface, in: RoundedRectangle(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(PizzaTheme.border))
    }

    private var favoriteFilter: some View {
        Toggle(isOn: $favoritesOnly) { Label("Nur Favoriten", systemImage: "star.fill") }
            .toggleStyle(.switch).fixedSize()
    }
    private var budgetField: some View {
        HStack {
            Text("Max. Gesamtpreis").font(.subheadline)
            TextField("Ohne Limit", text: $budget).textFieldStyle(.roundedBorder).frame(maxWidth: 130)
                .accessibilityLabel("Maximaler Gesamtpreis in Euro")
                #if os(iOS)
                .keyboardType(.decimalPad)
                #endif
            Text("€")
        }
    }
    private var varietyPicker: some View {
        Picker("Sorte", selection: $variety) {
            Text("Alle Sorten").tag("")
            ForEach(varieties, id: \.self) { Text($0).tag($0) }
        }.pickerStyle(.menu)
    }
    private var shopPicker: some View {
        Picker("Geschäft", selection: $shop) {
            Text("Alle Geschäfte").tag("")
            ForEach(shops, id: \.self) { Text($0).tag($0) }
        }.pickerStyle(.menu)
    }

    private func bestValue(_ offer: PizzaOffer) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Günstigster Flächenpreis in deiner Auswahl", systemImage: "checkmark.seal.fill")
                .font(.subheadline.weight(.semibold))
            Text(PizzaFormat.unitPrice(offer.eurosPerDM2))
                .font(.system(size: 36, weight: .bold, design: .rounded)).minimumScaleFactor(0.6).lineLimit(1)
            Text("\(offer.variety) · \(offer.shop) · \(offer.size.label)")
            Text("Gesamtpreis \(PizzaFormat.money(offer.priceEUR)) für \(PizzaFormat.number(offer.size.areaDM2, digits: 2)) dm²")
                .font(.subheadline)
            if Set(ranked.map(\.variety)).count > 1 {
                Text("Du vergleichst gerade verschiedene Sorten. Wähle eine Sorte, um ähnliche Pizzen zu vergleichen.")
                    .font(.footnote)
            }
        }
        .foregroundStyle(.white).padding(24).frame(maxWidth: .infinity, alignment: .leading)
        .background(PizzaTheme.basil, in: RoundedRectangle(cornerRadius: 24))
    }

    private func offerCard(_ offer: PizzaOffer, rank: Int, best: PizzaOffer) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(spacing: 4) {
                    Image(PizzaCatalog.artwork(for: offer.variety)).resizable().scaledToFit().frame(width: 64, height: 64).accessibilityHidden(true)
                    Text(String(format: "%02d", rank)).font(.caption.monospaced().bold()).foregroundStyle(PizzaTheme.muted)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(offer.variety).font(.headline)
                    Text(offer.shop).font(.subheadline).foregroundStyle(PizzaTheme.muted)
                }
                Spacer()
                Button { store.toggleFavorite(offer) } label: {
                    Image(systemName: offer.isFavorite ? "star.fill" : "star").font(.title3)
                        .frame(width: 44, height: 44)
                }.buttonStyle(.plain).foregroundStyle(PizzaTheme.tomato)
                    .accessibilityLabel(offer.isFavorite ? "Aus Favoriten entfernen" : "Als Favorit merken")
                Menu {
                    Button("Als Vorlage verwenden", systemImage: "doc.on.doc") { editing = offer; asTemplate = true; showEditor = true }
                    Button("Bearbeiten", systemImage: "pencil") { editing = offer; asTemplate = false; showEditor = true }
                    Button("Entfernen", systemImage: "trash", role: .destructive) { deleting = offer }
                } label: { Image(systemName: "ellipsis.circle").font(.title3) }
                    .accessibilityLabel("Aktionen für \(offer.variety), \(offer.shop)")
                    #if os(macOS)
                    .menuStyle(.borderlessButton)
                    .menuIndicator(.hidden)
                    #endif
                    .frame(width: 44, height: 44)
            }
            ViewThatFits(in: .horizontal) {
                HStack { metrics(offer); Spacer(); unitPrice(offer) }
                VStack(alignment: .leading, spacing: 10) { metrics(offer); unitPrice(offer) }
            }
            if offer.eurosPerDM2 > best.eurosPerDM2 {
                Text("\(PizzaFormat.number((offer.eurosPerDM2 / best.eurosPerDM2 - 1) * 100)) % teurer pro dm² als das beste Angebot")
                    .font(.caption).foregroundStyle(PizzaTheme.muted)
            }
            if offer.isExample {
                Text(offer.exampleSnapshot.map { "BEISPIEL · ABRUF \($0)" } ?? "BEISPIEL · EIGENE WERTE")
                    .font(.caption2.weight(.bold)).foregroundStyle(PizzaTheme.muted)
            }
        }
        .padding(18).background(PizzaTheme.surface, in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(PizzaTheme.border))
    }
    private func metrics(_ offer: PizzaOffer) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(offer.size.label) · \(PizzaFormat.number(offer.size.areaDM2, digits: 2)) dm²").font(.subheadline)
            Text("Gesamt \(PizzaFormat.money(offer.priceEUR))").font(.caption).foregroundStyle(PizzaTheme.muted)
        }
    }
    private func unitPrice(_ offer: PizzaOffer) -> some View {
        Text(PizzaFormat.unitPrice(offer.eurosPerDM2)).font(.system(.title3, design: .rounded).bold()).foregroundStyle(PizzaTheme.tomato)
    }
}

struct CalculationView: View {
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Eine gemeinsame Größe: dm²").font(.title2.bold())
                    Text("Ein Quadratdezimeter ist eine Fläche von 10 × 10 cm, also 100 cm².")
                    Group {
                        Text("Runde Pizza").font(.headline)
                        Text("Fläche in dm² = π × (Durchmesser in cm ÷ 2)² ÷ 100").monospaced()
                        Text("Rechteckiges Blech").font(.headline)
                        Text("Fläche in dm² = Breite in cm × Länge in cm ÷ 100").monospaced()
                        Text("Dein Vergleichspreis").font(.headline)
                        Text("€/dm² = Gesamtpreis in € ÷ Fläche in dm²").monospaced()
                    }
                    Text("Beispiel: Eine Pizza mit 30 cm Durchmesser hat etwa 7,07 dm². Bei 9 € ergibt das etwa 1,27 €/dm². Ein Blech mit 40 × 60 cm hat 24 dm².")
                    Text("Für die Rangfolge rechnen wir mit ungerundeten Flächenpreisen. Die Anzeige wird auf zwei Nachkommastellen gerundet. Belag, Dicke, Rand, Lieferkosten und Qualität sind dabei nicht berücksichtigt.")
                        .font(.footnote).foregroundStyle(PizzaTheme.muted)
                }.padding(24)
            }
            .navigationTitle("Die Rechnung")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Fertig") { dismiss() } } }
        }
        #if os(macOS)
        .frame(width: 560, height: 600)
        #endif
    }
}
