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

private enum PizzaActionButtonRole {
    case primary, secondary, neutral, compactNeutral
}

private struct PizzaOpaqueButtonStyle: ButtonStyle {
    let cornerRadius: CGFloat

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(PizzaTheme.ink)
            .background(configuration.isPressed ? PizzaTheme.surface : PizzaTheme.canvas,
                        in: RoundedRectangle(cornerRadius: cornerRadius))
            .overlay(RoundedRectangle(cornerRadius: cornerRadius).strokeBorder(PizzaTheme.border))
            .opacity(configuration.isPressed ? 0.86 : 1)
    }
}

private struct PizzaActionButtonModifier: ViewModifier {
    let role: PizzaActionButtonRole
    let usesNativeGlass: Bool

    @ViewBuilder func body(content: Content) -> some View {
        if #available(iOS 26.0, macOS 26.0, *), usesNativeGlass {
            switch role {
            case .primary:
                content.buttonStyle(.glassProminent).tint(PizzaTheme.tomato)
            case .secondary, .neutral, .compactNeutral:
                content.buttonStyle(.glass)
            }
        } else {
            switch role {
            case .primary:
                content.buttonStyle(.borderedProminent).tint(PizzaTheme.tomato)
            case .compactNeutral:
                content.buttonStyle(PizzaOpaqueButtonStyle(cornerRadius: 24))
            case .secondary, .neutral:
                content.buttonStyle(PizzaOpaqueButtonStyle(cornerRadius: 16))
            }
        }
    }
}

private struct FloatingComparisonSurfaceModifier: ViewModifier {
    let usesNativeGlass: Bool

    @ViewBuilder func body(content: Content) -> some View {
        if #available(iOS 26.0, macOS 26.0, *), usesNativeGlass {
            content.glassEffect(.regular.interactive(), in: RoundedRectangle(cornerRadius: 20))
        } else {
            content
                .background(PizzaTheme.surface, in: RoundedRectangle(cornerRadius: 20))
                .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(PizzaTheme.border))
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
        }
    }
}

/// Ein Segment des zusammengebauten Beleger-Elements. Die gemeinsame Fläche
/// liefert der umgebende Container; hier bleibt nur die Press-Rückmeldung.
private struct BuilderSegmentButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.55 : 1)
            .contentShape(Rectangle())
    }
}

/// Gemeinsame Fläche für „Beleger zusammenstellen“ und das zugehörige
/// Info-Symbol, damit beide als ein Element erkennbar sind.
private struct BelegerActionSurfaceModifier: ViewModifier {
    let usesNativeGlass: Bool

    @ViewBuilder func body(content: Content) -> some View {
        if #available(iOS 26.0, macOS 26.0, *), usesNativeGlass {
            content.glassEffect(.regular, in: RoundedRectangle(cornerRadius: 16))
        } else {
            content
                .background(PizzaTheme.canvas, in: RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(PizzaTheme.border))
        }
    }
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
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast
    @FocusState private var focusedAction: PizzaGlobalAction?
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
    @State private var showPublicPrices = false
    @State private var showProposal = false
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

    private var usesLiquidGlass: Bool {
        if #available(iOS 26.0, macOS 26.0, *) {
            return !reduceTransparency && colorSchemeContrast != .increased
        }
        return false
    }

    var body: some View {
        GeometryReader { geometry in
            let layout = PizzaLayoutEngine.decide(viewport: geometry.size, segments: segments)
            let actionBar = PizzaActionBarEngine.decide(
                placement: layout.placement,
                availableWidth: layout.placement == .rail
                    ? (layout.railRegion?.width ?? PizzaLayoutRules.railWidth)
                    : layout.contentRegion.width,
                availableHeight: layout.placement == .rail
                    ? (layout.railRegion?.height ?? layout.height)
                    : layout.contentRegion.height,
                isAccessibilityTextSize: dynamicTypeSize.isAccessibilitySize)
            NavigationStack {
                actionPlacement(layout, actionBar: actionBar, viewport: geometry.size)
                    .navigationTitle("Pizza²")
                    #if os(iOS)
                    // Keine Navigationstitelleiste auf iOS: Sie liegt sonst über dem
                    // Kopfbereich und ihr Ein-/Ausblenden beim Scrollen könnte das
                    // Safe-Area-Layout der rechten Leiste verschieben.
                    .toolbar(.hidden, for: .navigationBar)
                    #endif
                    .sheet(item: $editorRequest) { request in OfferEditor(offer: request.offer, asTemplate: request.asTemplate, initialVariety: request.initialVariety).environmentObject(store) }
                    .navigationDestination(isPresented: $showMath) { CalculationView() }
                    .navigationDestination(isPresented: $showData) { DataManagementView().environmentObject(store) }
                    .navigationDestination(isPresented: $showDirect) { directDestination }
                    .navigationDestination(isPresented: $showPublicPrices) {
                        PublicCatalogView(privateOffers: store.offers)
                    }
                    .navigationDestination(isPresented: $showProposal) {
                        PublicProposalView(offers: store.offers)
                    }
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

    private func actionPlacement(_ layout: PizzaLayoutDecision,
                                 actionBar: PizzaActionBarDecision,
                                 viewport: CGSize) -> some View {
        ZStack(alignment: .topLeading) {
            // Der komplette untere Bereich (Vergleichsauswahl und Aktionsleiste)
            // liegt als Geschwister der ScrollView in einem VStack. Früher hing
            // die Leiste per `.safeAreaInset` an der ScrollView und wanderte beim
            // Gummiband-Scrollen (Pull-to-Refresh, Zurückfedern) mit; so bleibt
            // sie pixelgenau an derselben Stelle. Die ScrollView erhält die
            // verbleibende Höhe und wird nicht von der Leiste verdeckt.
            VStack(spacing: 0) {
                mainScroll
                comparisonBar
                if layout.placement == .bottom {
                    bottomActions(actionBar)
                }
            }
            .frame(width: layout.contentRegion.width, height: layout.contentRegion.height, alignment: .topLeading)
            .offset(x: layout.contentRegion.x, y: layout.contentRegion.y)
            if layout.placement == .rail, let rail = layout.railRegion {
                railActions(actionBar)
                    .padding(12)
                    .frame(width: rail.width, height: rail.height, alignment: .topLeading)
                    .background(PizzaTheme.canvas)
                    .offset(x: rail.x, y: rail.y)
            }
        }
        .frame(width: viewport.width, height: viewport.height, alignment: .topLeading)
        .background(PizzaTheme.canvas)
    }

    private func railActions(_ decision: PizzaActionBarDecision) -> some View {
        VStack(alignment: .leading, spacing: PizzaLayoutRules.actionSpacing) {
            Text("Aktionen")
                .font(.caption2.weight(.bold))
                .textCase(.uppercase)
                .tracking(0.08)
                .foregroundStyle(PizzaTheme.muted)
                .padding(.horizontal, 4)
                .accessibilityHidden(true)
            if dynamicTypeSize.isAccessibilitySize {
                ScrollView {
                    actionDock {
                        verticalActionButtons
                    }
                }
                .scrollIndicators(.hidden)
            } else {
                actionDock {
                    verticalActionButtons
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("appActionsRail")
    }

    private func bottomActions(_ decision: PizzaActionBarDecision) -> some View {
        actionDock {
            switch decision.layout {
            case .horizontal:
                ViewThatFits(in: .horizontal) {
                    horizontalActionRow
                        .fixedSize(horizontal: true, vertical: false)
                    stackedActionRows
                }
            case .stacked:
                stackedActionRows
            case .accessibleStack:
                accessibleStackRows
            case .rail:
                horizontalActionRow
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 6)
        .padding(.bottom, PizzaLayoutRules.bottomActionClearance)
        .frame(maxWidth: .infinity)
        .background {
            if !usesLiquidGlass {
                PizzaTheme.canvas
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("appActionsBottom")
    }

    @ViewBuilder private func actionDock<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        if #available(iOS 26.0, macOS 26.0, *), usesLiquidGlass {
            GlassEffectContainer(spacing: PizzaLayoutRules.actionSpacing) {
                content()
            }
        } else {
            content()
                .padding(PizzaLayoutRules.actionSpacing)
                .background(PizzaTheme.surface, in: RoundedRectangle(cornerRadius: 24))
                .overlay(RoundedRectangle(cornerRadius: 24).strokeBorder(PizzaTheme.border))
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
        }
    }

    private var horizontalActionRow: some View {
        HStack(spacing: PizzaLayoutRules.actionSpacing) {
            addOfferAction(vertical: false, fillsWidth: false)
            assembleBuilderAction(vertical: false, fillsWidth: false)
            dataHelpAction(vertical: false, compact: false, fillsWidth: false)
        }
    }

    private var stackedActionRows: some View {
        VStack(spacing: PizzaLayoutRules.actionSpacing) {
            addOfferAction(vertical: false, fillsWidth: true)
            HStack(spacing: PizzaLayoutRules.actionSpacing) {
                assembleBuilderAction(vertical: false, fillsWidth: true)
                dataHelpAction(vertical: false, compact: true, fillsWidth: false)
            }
        }
    }

    private var accessibleStackRows: some View {
        VStack(spacing: PizzaLayoutRules.actionSpacing) {
            addOfferAction(vertical: false, fillsWidth: true)
            assembleBuilderAction(vertical: false, fillsWidth: true)
            dataHelpAction(vertical: false, compact: false, fillsWidth: true)
        }
    }

    private var verticalActionButtons: some View {
        VStack(spacing: PizzaLayoutRules.actionSpacing) {
            addOfferAction(vertical: true, fillsWidth: true)
            assembleBuilderAction(vertical: true, fillsWidth: true)
            dataHelpAction(vertical: true, compact: false, fillsWidth: true)
        }
    }

    private func addOfferAction(vertical: Bool, fillsWidth: Bool) -> some View {
        let action = PizzaGlobalAction.addOffer
        return Button { editorRequest = OfferEditorRequest() } label: {
            actionLabel(action, vertical: vertical, fillsWidth: fillsWidth)
        }
        .frame(maxWidth: fillsWidth ? .infinity : nil)
        .modifier(PizzaActionButtonModifier(role: .primary, usesNativeGlass: usesLiquidGlass))
        .keyboardShortcut("n", modifiers: .command)
        .focused($focusedAction, equals: action)
        .accessibilityLabel(action.title)
        .accessibilityHint("Öffnet den Editor für ein neues Angebot.")
        .accessibilityIdentifier(action.accessibilityIdentifier)
    }

    @ViewBuilder private func assembleBuilderAction(vertical: Bool, fillsWidth: Bool) -> some View {
        let action = PizzaGlobalAction.assembleBuilder
        let button = Button { editorRequest = OfferEditorRequest(initialVariety: "Beleger") } label: {
            actionLabel(action, vertical: vertical, fillsWidth: fillsWidth)
                .padding(.horizontal, vertical ? 0 : 10)
                .padding(.vertical, vertical ? 0 : 4)
                .contentShape(Rectangle())
        }
        .buttonStyle(BuilderSegmentButtonStyle())
        .frame(maxWidth: fillsWidth ? .infinity : nil)
        .focused($focusedAction, equals: action)
        .accessibilityLabel(action.title)
        .accessibilityHint("Öffnet den Editor mit vorausgewählter Beleger-Zusammenstellung.")
        .accessibilityIdentifier(action.accessibilityIdentifier)
        // Button und Info teilen sich eine Fläche und sind nur durch einen
        // Trennschnabel getrennt, damit das Info-Symbol sichtbar zum Beleger gehört.
        Group {
            if vertical {
                // Die Rail ist mit 168 Pt schmal. Der Info-Bereich sitzt unter
                // dem Button in derselben Fläche, damit dessen Text lesbar bleibt.
                VStack(spacing: 0) {
                    button
                    Rectangle()
                        .fill(PizzaTheme.border)
                        .frame(height: 1)
                        .padding(.horizontal, 8)
                    HStack(spacing: 0) {
                        Spacer(minLength: 0)
                        builderInfoButton
                    }
                }
            } else {
                HStack(spacing: 0) {
                    button
                    Rectangle()
                        .fill(PizzaTheme.border)
                        .frame(width: 1)
                        .padding(.vertical, 6)
                    builderInfoButton
                }
            }
        }
        .frame(maxWidth: fillsWidth ? .infinity : nil)
        .modifier(BelegerActionSurfaceModifier(usesNativeGlass: usesLiquidGlass))
    }

    private var builderInfoButton: some View {
        EditorInfoButton(topic: "builder")
            .accessibilityHint("Erklärt, was ein Beleger ist.")
    }

    private func dataHelpAction(vertical: Bool, compact: Bool, fillsWidth: Bool) -> some View {
        let action = PizzaGlobalAction.dataHelp
        return Menu {
            Button("Öffentliche Preise", systemImage: "globe.europe.africa") { showPublicPrices = true }
            Button("Daten & Hilfe", systemImage: "gearshape") { showData = true }
        } label: {
            actionLabel(action, vertical: vertical, fillsWidth: fillsWidth, compact: compact)
        }
        .frame(maxWidth: fillsWidth || vertical ? .infinity : nil)
        .modifier(PizzaActionButtonModifier(role: compact ? .compactNeutral : .neutral, usesNativeGlass: usesLiquidGlass))
        .focused($focusedAction, equals: action)
        .accessibilityLabel("Preise, Daten und Hilfe")
        .accessibilityIdentifier(action.accessibilityIdentifier)
    }

    @ViewBuilder private func actionLabel(_ action: PizzaGlobalAction, vertical: Bool, fillsWidth: Bool, compact: Bool = false) -> some View {
        let foreground = action == .addOffer ? PizzaTheme.onAccent : PizzaTheme.ink
        Group {
            if compact {
                Image(systemName: action.systemImage)
                    .font(.title3.weight(.semibold))
                    .frame(width: 48, height: 48)
                    .contentShape(Rectangle())
            } else if vertical {
                VStack(spacing: 6) {
                    Image(systemName: action.systemImage).font(.title3.weight(.semibold))
                    Text(action.title)
                        .font(.caption.weight(.semibold))
                        .multilineTextAlignment(.center)
                        .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)
                        .minimumScaleFactor(0.85)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: fillsWidth ? .infinity : nil, minHeight: 60)
                .padding(.horizontal, 6)
                .contentShape(Rectangle())
            } else {
                Label(action.title, systemImage: action.systemImage)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
                    .minimumScaleFactor(0.85)
                    .frame(maxWidth: fillsWidth ? .infinity : nil,
                           minHeight: fillsWidth ? 48 : PizzaLayoutRules.minimumTouchTarget)
                    .padding(.horizontal, fillsWidth ? 8 : 2)
                    .contentShape(Rectangle())
            }
        }
        .foregroundStyle(foreground)
    }

    @ViewBuilder private var directDestination: some View {
        if selected.count == 2 {
            DirectComparisonView(first: selected[0], second: selected[1])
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
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Deine Angebote").font(.title2.bold())
                    Spacer()
                    Text(ranked.count == 1 ? "1 Angebot" : "\(ranked.count) Angebote").foregroundStyle(PizzaTheme.muted)
                }
                ratingSummaryLine()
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
            }
            .padding(14)
            .frame(maxWidth: 480)
            .frame(maxWidth: .infinity)
            .modifier(FloatingComparisonSurfaceModifier(usesNativeGlass: usesLiquidGlass))
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
            .background {
                if !usesLiquidGlass {
                    PizzaTheme.canvas
                }
            }
        }
    }
    @ViewBuilder private var selectionActions: some View {
        Text(selected.count == 1 ? "Noch 1 Angebot auswählen" : "2 Angebote ausgewählt")
            .font(.subheadline)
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
                Spacer(minLength: 8)
                proposalAction(fillsWidth: false)
            }
            VStack(alignment: .leading, spacing: 14) {
                Image("PizzaLogo").resizable().scaledToFit().frame(width: 60, height: 60).accessibilityHidden(true)
                headerTitle
                proposalAction(fillsWidth: true)
            }
        }
    }

    /// Ständig sichtbarer Einstieg oben in der Hauptansicht. Der bisherige
    /// Einstieg in „Daten & Hilfe“ bleibt zusätzlich erhalten.
    private func proposalAction(fillsWidth: Bool) -> some View {
        Button { showProposal = true } label: {
            Label("Preis vorschlagen", systemImage: "square.and.pencil")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(PizzaTheme.ink)
                .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
                .minimumScaleFactor(0.85)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: fillsWidth ? .infinity : nil,
                       minHeight: PizzaLayoutRules.minimumTouchTarget)
                .padding(.horizontal, 12)
                .contentShape(Rectangle())
        }
        .modifier(PizzaActionButtonModifier(role: .secondary, usesNativeGlass: usesLiquidGlass))
        .accessibilityLabel("Preis vorschlagen")
        .accessibilityHint("Öffnet ein Formular, um einen öffentlichen Preis als Vorschlag auf GitHub einzureichen.")
        .accessibilityIdentifier("publicPriceProposal")
    }

    private var emptyState: some View {
        VStack(spacing: 18) {
            Image("PizzaLogo").resizable().scaledToFit().frame(width: 128, height: 128).accessibilityHidden(true)
            Text("Was kostet deine Lieblingspizza?").font(.title2.bold())
            Text("Trag Sorte, Geschäft, Größe und Preis ein. Pizza² zeigt dir, wo du die meiste Fläche für dein Geld bekommst.")
                .multilineTextAlignment(.center).foregroundStyle(PizzaTheme.muted).frame(maxWidth: 420)
            Button("Erstes Angebot hinzufügen") { editorRequest = OfferEditorRequest() }.buttonStyle(.borderedProminent).foregroundStyle(PizzaTheme.onAccent)
            HStack(spacing: 4) {
                Button("Beleger zusammenstellen") { editorRequest = OfferEditorRequest(initialVariety: "Beleger") }
                builderInfoButton
            }
            Button("Öffentliche Preise ansehen", systemImage: "globe.europe.africa") { showPublicPrices = true }
            Button("Mit gespeicherten Beispielen ausprobieren") { store.addExamples() }
            Text("Beispiele sind keine aktuellen Preise und bleiben als solche gekennzeichnet.")
                .font(.footnote).foregroundStyle(PizzaTheme.muted)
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
        Toggle(isOn: $favoritesOnly) { Label("Nur Favoriten", systemImage: "heart.fill") }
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
                .font(.system(.largeTitle, design: .rounded).bold())
                .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
                .minimumScaleFactor(dynamicTypeSize.isAccessibilitySize ? 1 : 0.6)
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
                    Group { if let recipe = offer.recipe { RecipePizzaView(ingredients: recipe.toppings.map(\.name)) } else { PizzaArtworkView(variety: offer.variety, size: 64) } }.frame(width: 64, height: 64).accessibilityHidden(true)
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
                    .accessibilityAddTraits(selectedIDs.contains(offer.id) ? .isSelected : [])
                    .accessibilityHint(selectedIDs.contains(offer.id)
                                       ? "Entfernt dieses Angebot aus dem Direktvergleich."
                                       : "Fügt dieses Angebot zum Direktvergleich hinzu.")
                Spacer()
                Button { store.toggleFavorite(offer) } label: {
                    Image(systemName: offer.isFavorite ? "heart.fill" : "heart").font(.title3)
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
            ratingControl(offer)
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
    private func ratingSummaryLine() -> some View {
        let summary = PizzaRatings.summary(for: store.offers, shop: shop.isEmpty ? nil : shop)
        let hasRating = summary.average != nil
        let countText = summary.count == 1 ? "1 Pizza bewertet" : "\(summary.count) Pizzen bewertet"
        let text: String
        let accessibilityText: String
        if let average = summary.average {
            text = (shop.isEmpty ? "" : shop + ": ") + PizzaFormat.rating(average) + " ★ · " + countText
            accessibilityText = "Durchschnittliche Bewertung" + (shop.isEmpty ? "" : " für \(shop)") + ": " + PizzaFormat.rating(average) + " von 5 Sternen, " + countText
        } else {
            text = "Noch keine Bewertung"
            accessibilityText = "Noch keine Bewertung"
        }
        return HStack(spacing: 6) {
            Image(systemName: hasRating ? "star.fill" : "star")
                .font(.footnote)
                .foregroundStyle(hasRating ? PizzaTheme.tomato : PizzaTheme.muted)
                .accessibilityHidden(true)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(hasRating ? PizzaTheme.ink : PizzaTheme.muted)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityText)
    }

    private func ratingControl(_ offer: PizzaOffer) -> some View {
        let currentRating = offer.rating ?? 0
        return VStack(alignment: .leading, spacing: 2) {
            Text("Deine Bewertung")
                .font(.caption)
                .foregroundStyle(PizzaTheme.muted)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 0) {
                    ratingStars(offer, currentRating: currentRating, stars: 1...5)
                }
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 0) {
                        ratingStars(offer, currentRating: currentRating, stars: 1...3)
                    }
                    HStack(spacing: 0) {
                        ratingStars(offer, currentRating: currentRating, stars: 4...5)
                    }
                }
            }
            .accessibilityElement(children: .contain)
        }
    }

    private func ratingStars(_ offer: PizzaOffer, currentRating: Int, stars: ClosedRange<Int>) -> some View {
        ForEach(stars, id: \.self) { star in
            Button {
                setRating(offer, star: star)
            } label: {
                Image(systemName: star <= currentRating ? "star.fill" : "star")
                    .font(.title3)
                    .foregroundStyle(star <= currentRating ? PizzaTheme.tomato : PizzaTheme.muted)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(star == currentRating ? "Bewertung entfernen" : "Mit \(star) von 5 Sternen bewerten")
            .accessibilityValue(currentRating == 0 ? "Nicht bewertet" : "\(currentRating) von 5 Sternen")
            .accessibilityHint(star == currentRating
                               ? "Entfernt die Bewertung dieses Angebots."
                               : "Setzt die Bewertung auf \(star) von 5 Sternen.")
        }
    }

    private func setRating(_ offer: PizzaOffer, star: Int) {
        store.setRating(offer, to: offer.rating == star ? nil : star)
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
}
