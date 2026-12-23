import SwiftUI
import PizzaStorage
import PizzaCore

enum PizzaTheme {
    static let tomato = Color("Tomato")
    static let basil = Color(red: 0.07, green: 0.24, blue: 0.18)
    static let canvas = Color("Canvas")
    static let surface = Color("Surface")
    static let ink = Color("Ink")
    static let muted = Color("MutedInk")
    static let border = Color("Border")
    static let onAccent = Color("OnAccent")
}

private struct OfferEditorRequest: Identifiable {
    let id = UUID()
    var offer: PizzaOffer? = nil
    var asTemplate = false
    var initialVariety: String? = nil
}

struct ComparisonView: View {
    /// Optional platform-supplied fold/duo segments. Without them the viewport is used.
    var segments: [CGRect] = []
    @EnvironmentObject private var store: OfferStore
    @State private var variety = ""
    @State private var shop = ""
    @State private var editorRequest: OfferEditorRequest?
    @State private var deleting: PizzaOffer?
    @State private var showMath = false
    @State private var query = ""
    @State private var favoritesOnly = false
    @State private var scope: OfferScope = .all
    @State private var budget = ""
    @State private var showData = false
    @State private var showDirect = false
    @State private var selectedIDs: [UUID] = []
    @State private var sort: OfferSort = .unitPrice
    @State private var filtersExpanded = false

    private var varieties: [String] { Array(Set(store.offers.map(\.variety))).sorted() }
    private var shops: [String] { Array(Set(store.offers.map(\.shop))).sorted() }
    private var ranked: [PizzaOffer] {
        PizzaComparison.ranked(store.offers, variety: variety.isEmpty ? nil : variety, shop: shop.isEmpty ? nil : shop, query: query, favoritesOnly: favoritesOnly,
                               scope: scope, maximumPriceCents: try? PizzaInput.cents(budget), sort: sort)
    }

    private var selected: [PizzaOffer] { selectedIDs.compactMap { id in store.offers.first { $0.id == id } } }
    private var best: PizzaOffer? { ranked.min { $0.eurosPerDM2 < $1.eurosPerDM2 } }
    private var activeFilters: Int { [!variety.isEmpty, !shop.isEmpty, favoritesOnly, scope != .all, !budget.isEmpty].filter { $0 }.count }

    var body: some View {
        GeometryReader { geometry in
            let decision = PizzaLayoutEngine.decide(viewport: geometry.size, segments: segments)
            NavigationStack {
                Group {
                    if decision.placement == .rail {
                        HStack(spacing: 0) {
                            mainScroll
                            Divider()
                            globalActions(vertical: true)
                                .frame(width: decision.railRegion?.width ?? PizzaLayoutRules.railWidth)
                                .frame(maxHeight: .infinity, alignment: .top)
                                .padding(.vertical, 10)
                                .padding(.horizontal, 8)
                                .background(PizzaTheme.surface)
                                .accessibilityElement(children: .contain)
                                .accessibilityIdentifier("appActionsRail")
                        }
                    } else {
                        mainScroll
                            .safeAreaInset(edge: .bottom) {
                                VStack(spacing: 0) {
                                    Divider()
                                    globalActions(vertical: false)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 10)
                                        .padding(.horizontal, 16)
                                        .background(PizzaTheme.surface)
                                        .accessibilityElement(children: .contain)
                                        .accessibilityIdentifier("appActionsBottom")
                                }
                            }
                    }
                }
                .sheet(item: $editorRequest) { request in OfferEditor(offer: request.offer, asTemplate: request.asTemplate, initialVariety: request.initialVariety).environmentObject(store) }
                .sheet(isPresented: $showMath) { CalculationView() }
                .sheet(isPresented: $showData) { DataManagementView().environmentObject(store) }
                .sheet(isPresented: $showDirect) { directSheet }
                .alert("Das hat nicht geklappt", isPresented: Binding(get: { store.errorMessage != nil }, set: { if !$0 { store.errorMessage = nil } })) {
                    Button("OK") { store.errorMessage = nil }
                } message: { Text(store.errorMessage ?? "") }
                .confirmationDialog("Angebot entfernen?", isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } }), titleVisibility: .visible) {
                    Button("Entfernen", role: .destructive) { if let deleting { store.remove(deleting) }; deleting = nil }
                    Button("Abbrechen", role: .cancel) { deleting = nil }
                }
                .onChange(of: store.offers.map(\.id)) { _, ids in selectedIDs.removeAll { !ids.contains($0) } }
                .onChange(of: varieties) { _, values in if !values.contains(variety) { variety = "" } }
                .onChange(of: shops) { _, values in if !values.contains(shop) { shop = "" } }
            }
        }
    }

    @ViewBuilder private func globalActions(vertical: Bool) -> some View {
        if vertical {
            VStack(spacing: 10) {
                dataHelpAction(vertical: true)
                addOfferAction(vertical: true)
            }
        } else {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    dataHelpAction(vertical: false)
                    addOfferAction(vertical: false)
                }
                VStack(spacing: 10) {
                    dataHelpAction(vertical: false)
                    addOfferAction(vertical: false)
                }
            }
        }
    }

    private func dataHelpAction(vertical: Bool) -> some View {
        Button { showData = true } label: {
            Label("Daten & Hilfe", systemImage: "gearshape")
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: vertical ? CGFloat.infinity : nil, minHeight: PizzaLayoutRules.minimumTouchTarget)
        }
        .buttonStyle(.bordered)
        .accessibilityIdentifier("dataHelp")
        .accessibilityValue(Text(showData ? "Geöffnet" : "Geschlossen"))
    }

    private func addOfferAction(vertical: Bool) -> some View {
        Menu {
            Button("Angebot hinzufügen") { editorRequest = OfferEditorRequest() }.keyboardShortcut("n", modifiers: .command)
            Button("Beleger zusammenstellen") { editorRequest = OfferEditorRequest(initialVariety: "Beleger") }
        } label: {
            Label("Angebot hinzufügen", systemImage: "plus")
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: vertical ? CGFloat.infinity : nil, minHeight: PizzaLayoutRules.minimumTouchTarget)
        }
        .buttonStyle(.borderedProminent)
        .accessibilityIdentifier("addOffer")
    }

    @ViewBuilder private var directSheet: some View {
        if selected.count == 2 {
            DirectComparisonView(first: selected[0], second: selected[1], onClose: { showDirect = false })
        } else {
            VStack(spacing: 20) {
                Text("Die gewählten Angebote sind nicht mehr vorhanden.")
                Button("Zur Übersicht", systemImage: "chevron.left") { showDirect = false }
                    .buttonStyle(.bordered).controlSize(.large)
            }.padding(30)
        }
    }
    private var mainScroll: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header
                libraryContent
                Text("Die Sortenbilder sind symbolische Illustrationen, keine Produktfotos.").font(.caption).foregroundStyle(PizzaTheme.muted)
                Button { showMath = true } label: { Label("Wie wird gerechnet?", systemImage: "function") }.font(.subheadline)
            }.padding(20).frame(maxWidth: 860).frame(maxWidth: .infinity)
        }.foregroundStyle(PizzaTheme.ink).background(PizzaTheme.canvas)
            .navigationTitle("Pizza²").safeAreaInset(edge: .bottom) { comparisonBar }
    }
    @ViewBuilder private var libraryContent: some View {
        if store.loadFailed {
            ContentUnavailableView("Angebote nicht lesbar", systemImage: "externaldrive.badge.exclamationmark",
                                   description: Text("Deine gespeicherte Datei bleibt erhalten. Unter Daten & Hilfe findest du die Wiederherstellung."))
            Button("Daten & Hilfe öffnen") { showData = true }
        } else if store.offers.isEmpty { emptyState }
        else {
            filters
            results
            Text("Markiere zwei Karten für den Direktvergleich mit Stückzahlen und Lieferkosten.").font(.footnote).foregroundStyle(PizzaTheme.muted)
            Button("Beispiele und Sicherungen verwalten") { showData = true }.font(.footnote)
        }
    }
    @ViewBuilder private var results: some View {
        if let best {
            bestValue(best)
            HStack {
                Text("Deine Angebote").font(.title2.bold())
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
    }

    @ViewBuilder private var comparisonBar: some View {
        if !selected.isEmpty || store.canUndo {
            VStack(spacing: 10) {
                if store.canUndo {
                    Button("Letzte Listenänderung rückgängig", systemImage: "arrow.uturn.backward") { store.undoRemoval() }
                        .font(.subheadline)
                }
                if !selected.isEmpty {
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 16) { selectionActions }
                        VStack(spacing: 12) { selectionActions }
                    }
                }
            }.padding(16).frame(maxWidth: .infinity)
                .background(PizzaTheme.surface)
                .overlay(alignment: .top) { Divider() }
        }
    }
    @ViewBuilder private var selectionActions: some View {
        Text("\(selected.count) von 2 gewählt").font(.subheadline)
        Button("Direktvergleich öffnen") { showDirect = true }
            .buttonStyle(.borderedProminent).foregroundStyle(PizzaTheme.onAccent).disabled(selected.count != 2)
        Button("Auswahl leeren") { selectedIDs = [] }.font(.caption)
    }
    private var headerTitle: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Mehr Pizza fürs Geld.").font(.largeTitle.bold())
            Text("Rund oder Blech? Vergleich den Preis pro dm².").foregroundStyle(PizzaTheme.muted)
        }
    }
    private var header: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 16) {
                Image("PizzaLogo").resizable().scaledToFit().frame(width: 84, height: 84).accessibilityHidden(true)
                headerTitle.fixedSize(horizontal: true, vertical: false)
            }
            VStack(alignment: .leading, spacing: 14) {
                Image("PizzaLogo").resizable().scaledToFit().frame(width: 60, height: 60).accessibilityHidden(true)
                headerTitle
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 18) {
            Image("PizzaLogo").resizable().scaledToFit().frame(width: 128, height: 128).accessibilityHidden(true)
            Text("Was kostet deine Lieblingspizza?").font(.title2.bold())
            Text("Trag Sorte, Geschäft, Größe und Preis ein. Pizza² zeigt dir, wo du die meiste Fläche für dein Geld bekommst.")
                .multilineTextAlignment(.center).foregroundStyle(PizzaTheme.muted).frame(maxWidth: 420)
            Button("Erstes Angebot hinzufügen") { editorRequest = OfferEditorRequest() }.buttonStyle(.borderedProminent).foregroundStyle(PizzaTheme.onAccent)
            Button("Beleger zusammenstellen") { editorRequest = OfferEditorRequest(initialVariety: "Beleger") }
            Button("Mit öffentlichen Preisbeispielen ausprobieren") { store.addExamples() }
        }
        .padding(20).frame(maxWidth: .infinity)
        .background(PizzaTheme.surface, in: RoundedRectangle(cornerRadius: 24))
    }

    private func resetFilters() {
        variety = ""; shop = ""; query = ""; budget = ""; favoritesOnly = false; scope = .all; sort = .unitPrice
    }

    private var filters: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Label("Finde deine Pizza", systemImage: "slider.horizontal.3").font(.headline)
                Spacer()
                Button { resetFilters() } label: { Text("Zurücksetzen").font(.caption).frame(minWidth: 44, minHeight: 44).contentShape(Rectangle()) }
            }
            TextField("Sorte oder Geschäft suchen", text: $query).textFieldStyle(.roundedBorder)
                .accessibilityLabel("Sorte oder Geschäft suchen")
            DisclosureGroup(isExpanded: $filtersExpanded) {
                VStack(alignment: .leading, spacing: 16) {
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
                        Text("Preislimit bitte als Betrag eingeben, z. B. 12,50. Erst ein gültiger Betrag filtert die Liste.")
                            .font(.footnote).foregroundStyle(PizzaTheme.tomato)
                    }
                    Picker("Sortieren nach", selection: $sort) {
                        ForEach(OfferSort.allCases) { Text($0.title).tag($0) }
                    }.pickerStyle(.menu)
                }.padding(.top, 12)
            } label: { Text(activeFilters == 0 ? "Filter und Sortierung" : "Filter · \(activeFilters) aktiv").frame(minHeight: 44) }

        }.padding(20)
            .background(PizzaTheme.surface, in: RoundedRectangle(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(PizzaTheme.border))
    }

    private var favoriteFilter: some View {
        Toggle(isOn: $favoritesOnly) { Label("Nur Favoriten", systemImage: "star.fill") }
            .toggleStyle(.switch).fixedSize(horizontal: false, vertical: true)
    }
    private var budgetField: some View {
        HStack {
            Text("Max. Gesamtpreis").font(.subheadline)
            TextField("Ohne Limit", text: $budget).textFieldStyle(.roundedBorder).frame(minWidth: 80, maxWidth: 130)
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
            if let recipe = offer.recipe { Text("Beleger · selbst zusammengestellt").font(.caption.bold()); Text(recipe.summary).font(.subheadline) }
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
                    Group { if let recipe = offer.recipe { RecipePizzaView(ingredients: recipe.toppings.map(\.name)) } else { Image(PizzaCatalog.artwork(for: offer.variety)).resizable().scaledToFit() } }.frame(width: 64, height: 64).accessibilityHidden(true)
                    Text(String(format: "%02d", rank)).font(.caption.monospaced().bold()).foregroundStyle(PizzaTheme.muted)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(offer.variety).font(.headline)
                    Text(offer.shop).font(.subheadline).foregroundStyle(PizzaTheme.muted)
                }
            }
            HStack {
                Button { toggleSelection(offer) } label: {
                    Label(selectedIDs.contains(offer.id) ? "Ausgewählt" : "Vergleichen",
                          systemImage: selectedIDs.contains(offer.id) ? "checkmark.circle.fill" : "plus.circle")
                        .frame(minHeight: 32).contentShape(Rectangle())
                }.buttonStyle(.bordered).frame(minHeight: 44)
                    .disabled(selectedIDs.count == 2 && !selectedIDs.contains(offer.id))
                    .accessibilityHint("Wähle zwei Angebote für den Direktvergleich.")
                Spacer()
                Button { store.toggleFavorite(offer) } label: {
                    Image(systemName: offer.isFavorite ? "star.fill" : "star").font(.title3)
                        .frame(width: 44, height: 44)
                }.buttonStyle(.plain).foregroundStyle(PizzaTheme.tomato)
                    .accessibilityLabel(offer.isFavorite ? "Aus Favoriten entfernen" : "Als Favorit merken")
                Menu {
                    Button("Als Vorlage verwenden", systemImage: "doc.on.doc") { editorRequest = OfferEditorRequest(offer: offer, asTemplate: true) }
                    Button("Bearbeiten", systemImage: "pencil") { editorRequest = OfferEditorRequest(offer: offer) }
                    Button("Entfernen", systemImage: "trash", role: .destructive) { deleting = offer }
                } label: { Image(systemName: "ellipsis.circle").font(.title3).frame(width: 44, height: 44).contentShape(Rectangle()) }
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
            if let recipe = offer.recipe { Text("Beleger · selbst zusammengestellt").font(.caption.bold()); Text(recipe.summary).font(.footnote).foregroundStyle(PizzaTheme.muted) }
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
    private func toggleSelection(_ offer: PizzaOffer) {
        if let index = selectedIDs.firstIndex(of: offer.id) { selectedIDs.remove(at: index) }
        else if selectedIDs.count < 2 { selectedIDs.append(offer.id) }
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
                    Text("Der Durchmesser allein vergleicht keine Flächen. Pro cm² wären die Beträge oft nur etwa 0,01 oder 0,02 €. Mit zum Beispiel 1 bis 2 €/dm² lassen sich Unterschiede leichter einordnen. Außerdem steigen die Preise größerer Pizzen nicht immer im selben Verhältnis wie ihre Fläche. Genau deshalb gibt es diesen gemeinsamen Maßstab.")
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
