import SwiftUI
import PizzaCore

@MainActor
final class PublicCatalogModel: ObservableObject {
    @Published private(set) var catalog = PublicPizzaDelivery.cached()
    @Published private(set) var lastDownload = PublicPizzaDelivery.cachedDownloadDate()
    @Published private(set) var refreshing = false
    @Published private(set) var failed = false

    func refresh() async {
        guard !refreshing else { return }
        refreshing = true
        defer { refreshing = false }
        do {
            catalog = try await PublicPizzaDelivery.refresh()
            lastDownload = .now
            failed = false
        } catch {
            if !Task.isCancelled { failed = true }
        }
    }
}

@MainActor
struct PublicCatalogProvider: ViewModifier {
    @StateObject private var model = PublicCatalogModel()
    @Environment(\.scenePhase) private var scenePhase

    func body(content: Content) -> some View {
        content.environmentObject(model)
            .task(id: scenePhase) {
                if scenePhase == .active { await model.refresh() }
            }
    }
}

struct PublicCatalogView: View {
    @EnvironmentObject private var model: PublicCatalogModel
    @State private var query = ""
    #if os(watchOS)
    @State private var city = ""
    init() {}
    #else
    let privateOffers: [PizzaOffer]
    init(privateOffers: [PizzaOffer] = []) { self.privateOffers = privateOffers }
    #endif

    var body: some View {
        TimelineView(.periodic(from: .now, by: 30)) { _ in
            let active = model.catalog?.visible(at: .now, matching: query) ?? []
            #if os(watchOS)
            let cities = Set(active.map { $0.pizza.city }).sorted()
            let entries = active.filter { !cities.contains(city) || $0.pizza.city == city }
            #else
            let entries = active
            #endif
            List {
                Section {
                    Text("Öffentlich gemeldete Preise. Deine eigenen Angebote bleiben getrennt.")
                        .font(.footnote).foregroundStyle(.secondary)
                    if model.failed {
                        if model.catalog != nil, let date = model.lastDownload {
                            Text("Offline · geladen am \(date.formatted(date: .abbreviated, time: .shortened))")
                                .font(.footnote).foregroundStyle(.secondary)
                        } else {
                            Text(model.catalog == nil ? "Katalog nicht erreichbar." : "Offline: letzter verfügbarer Stand.")
                                .font(.footnote).foregroundStyle(.secondary)
                        }
                        Button("Erneut laden", systemImage: "arrow.clockwise") { Task { await model.refresh() } }
                    }
                }
                #if os(watchOS)
                if cities.count > 1 {
                    Picker("Ort", selection: Binding(get: { cities.contains(city) ? city : "" }, set: { city = $0 })) {
                        Text("Alle Orte").tag("")
                        ForEach(cities, id: \.self) { Text($0).tag($0) }
                    }
                }
                #endif
                Section {
                    if entries.isEmpty {
                        if model.refreshing && model.catalog == nil { ProgressView("Preise laden …") }
                        else if model.catalog != nil { Text(query.isEmpty ? "Noch keine aktiven Preise." : "Keine passenden Preise.") }
                    }
                    ForEach(entries) { entry in
                        NavigationLink {
                            detail(entry)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(entry.pizza.variety).font(.headline)
                                Text("\(entry.pizza.shop) · \(entry.pizza.city)")
                                Text("\(entry.pizza.size.label) · \(PizzaFormat.money(Double(entry.pizza.priceCents) / 100))")
                                Text(PizzaFormat.unitPrice(entry.pizza.eurosPerDM2))
                                if let expiry = entry.pizza.expiresAt {
                                    Text("Bis \(expiry.formatted(date: .abbreviated, time: .shortened))")
                                }
                            }
                            .font(.caption)
                            .accessibilityElement(children: .combine)
                        }
                    }
                }
                #if !os(watchOS)
                Section {
                    NavigationLink {
                        PublicProposalView(offers: privateOffers)
                    } label: { Label("Preis vorschlagen", systemImage: "square.and.pencil") }
                } footer: {
                    Text("Erstelle einen Vorschlag für GitHub. Nichts wird automatisch veröffentlicht.")
                }
                #endif
            }
        }
        .navigationTitle("Öffentliche Preise")
        #if !os(watchOS)
        .searchable(text: $query, prompt: "Stadt, Geschäft oder Sorte")
        .refreshable { await model.refresh() }
        #else
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Preise aktualisieren", systemImage: "arrow.clockwise") { Task { await model.refresh() } }
                    .disabled(model.refreshing)
            }
        }
        #endif
    }

    private func detail(_ entry: PublicPizzaEntry) -> some View {
        TimelineView(.periodic(from: .now, by: 30)) { _ in
            List {
                if let expiry = entry.pizza.expiresAt, expiry <= .now {
                    Text("Dieses Angebot ist abgelaufen.")
                } else {
                    Section {
                        Text(entry.pizza.shop)
                        Text("\(entry.pizza.city) · \(entry.pizza.branch)")
                        Text("\(entry.pizza.size.label) · \(PizzaFormat.money(Double(entry.pizza.priceCents) / 100))")
                        Text(PizzaFormat.unitPrice(entry.pizza.eurosPerDM2))
                        if let ingredients = entry.pizza.ingredients {
                            LabeledContent("Beläge laut Karte", value: ingredients.joined(separator: ", "))
                        }
                        if let expiry = entry.pizza.expiresAt {
                            LabeledContent("Gültig bis", value: expiry.formatted(date: .abbreviated, time: .shortened))
                        }
                    }
                    Section {
                        LabeledContent("Hinzugefügt", value: entry.addedAt.formatted(date: .abbreviated, time: .omitted))
                        LabeledContent("Aktualisiert", value: entry.updatedAt.formatted(date: .abbreviated, time: .omitted))
                        #if !os(watchOS)
                        Link("Öffentliche Preisquelle", destination: entry.pizza.source)
                        NavigationLink("Korrektur vorschlagen") {
                            PublicProposalView(offers: privateOffers, entry: entry)
                        }
                        #endif
                    }
                }
            }
            .navigationTitle(entry.pizza.variety)
        }
    }
}

#if !os(watchOS)
import UniformTypeIdentifiers
#if os(macOS)
import AppKit
#else
private struct PublicProposalDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    var content: String
    init(_ content: String = "") { self.content = content }
    init(configuration: ReadConfiguration) throws {
        content = String(decoding: configuration.file.regularFileContents ?? Data(), as: UTF8.self)
    }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: Data(content.utf8))
    }
}
#endif

struct PublicProposalView: View {
    let offers: [PizzaOffer]
    let entry: PublicPizzaEntry?
    @State private var selectedID: UUID?
    @State private var variety: String
    @State private var shop: String
    @State private var city: String
    @State private var branch: String
    @State private var shape: PizzaShape
    @State private var width: String
    @State private var height: String
    @State private var price: String
    @State private var source: String
    @State private var promotion: Bool
    @State private var expiresAt: Date
    #if !os(macOS)
    @State private var document = PublicProposalDocument()
    @State private var exporting = false
    #endif
    @State private var error: String?

    init(offers: [PizzaOffer], entry: PublicPizzaEntry? = nil) {
        self.offers = offers.filter { !$0.isExample }
        self.entry = entry
        let pizza = entry?.pizza
        _variety = State(initialValue: pizza?.variety ?? "")
        _shop = State(initialValue: pizza?.shop ?? "")
        _city = State(initialValue: pizza?.city ?? "")
        _branch = State(initialValue: pizza?.branch ?? "")
        _shape = State(initialValue: pizza?.size.shape ?? .round)
        _width = State(initialValue: pizza.map { String($0.size.widthCM) } ?? "")
        _height = State(initialValue: pizza.map { String($0.size.heightCM) } ?? "")
        _price = State(initialValue: pizza.map { String(Double($0.priceCents) / 100) } ?? "")
        _source = State(initialValue: pizza?.source.absoluteString ?? "")
        _promotion = State(initialValue: pizza?.expiresAt != nil)
        _expiresAt = State(initialValue: pizza?.expiresAt ?? Date().addingTimeInterval(86_400))
    }

    var body: some View {
        Form {
            if entry == nil && !offers.isEmpty {
                Picker("Aus eigener Liste übernehmen", selection: $selectedID) {
                    Text("Manuell eingeben").tag(nil as UUID?)
                    ForEach(offers) { Text("\($0.variety) · \($0.shop) · \($0.size.label)").tag(Optional($0.id)) }
                }
                .onChange(of: selectedID) { _, id in
                    guard let offer = offers.first(where: { $0.id == id }) else { return }
                    variety = offer.variety
                    shop = offer.shop
                    shape = offer.size.shape
                    width = String(offer.size.widthCM)
                    height = String(offer.size.heightCM)
                    price = String(Double(offer.priceCents) / 100)
                }
            }
            Section("Öffentliche Angaben") {
                TextField("Pizzasorte", text: $variety)
                TextField("Pizzeria / Geschäft", text: $shop)
                TextField("Stadt oder Ort", text: $city)
                TextField("Filiale, z. B. Straße", text: $branch)
                Picker("Form", selection: $shape) { ForEach(PizzaShape.allCases) { Text($0.title).tag($0) } }
                TextField(shape == .round ? "Durchmesser in cm" : "Breite in cm", text: $width)
                if shape == .rectangle { TextField("Länge in cm", text: $height) }
                TextField("Einzelpreis in €", text: $price)
                TextField("Link zur öffentlichen Speisekarte (HTTPS)", text: $source)
                    .autocorrectionDisabled()
                Toggle("Zeitlich begrenztes Angebot", isOn: $promotion)
                if promotion { DatePicker("Gültig bis", selection: $expiresAt, in: Date()...) }
            }
            Section {
                Button("Vorschlag als JSON exportieren", systemImage: "square.and.arrow.up") { exportProposal() }
                Link("GitHub-Issue öffnen", destination: PublicPizzaCatalog.githubURL)
                Link("Anleitung für einen Pull Request", destination: PublicPizzaCatalog.guideURL)
            } footer: {
                Text("Kontrolliere die Angaben: Sie können auf GitHub öffentlich werden. Der Export enthält nur diese Felder, niemals dein Backup, Favoriten oder die private ID. Sende die Datei bzw. ihren Inhalt selbst als Issue oder Pull Request ein. Erst nach Freigabe erscheint der Preis im Katalog.")
            }
            if let error { Text(error).foregroundStyle(.red) }
        }
        .navigationTitle(entry == nil ? "Preis vorschlagen" : "Preis korrigieren")
        #if !os(macOS)
        .fileExporter(isPresented: $exporting, document: document, contentType: .json,
                      defaultFilename: "Pizza2-Preisvorschlag") { result in
            if case .failure(let failure) = result, (failure as NSError).code != NSUserCancelledError {
                error = failure.localizedDescription
            }
        }
        #endif
    }

    private func exportProposal() {
        do {
            let size = try PizzaSize(shape: shape, widthCM: PizzaInput.dimension(width),
                                     heightCM: shape == .rectangle ? PizzaInput.dimension(height) : 0)
            guard let url = URL(string: source.trimmingCharacters(in: .whitespacesAndNewlines)) else {
                throw PublicPizzaCatalogError.invalidDetails
            }
            if promotion && expiresAt <= .now {
                error = "Das Ablaufdatum muss in der Zukunft liegen."
                return
            }
            let pizza = PublicPizzaDetails(variety: variety, shop: shop, city: city, branch: branch, size: size,
                                           priceCents: try PizzaInput.cents(price), source: url,
                                           expiresAt: promotion ? expiresAt : nil)
            let json = try PublicPizzaCatalog.proposalJSON(for: pizza, replacesID: entry?.id)
            error = nil
            #if os(macOS)
            let panel = NSSavePanel()
            panel.allowedContentTypes = [.json]
            panel.canCreateDirectories = true
            panel.nameFieldStringValue = "Pizza2-Preisvorschlag.json"
            panel.title = "Öffentlichen Preisvorschlag exportieren"
            panel.begin { response in
                guard response == .OK, let url = panel.url else { return }
                do { try Data(json.utf8).write(to: url, options: .atomic) }
                catch { self.error = error.localizedDescription }
            }
            #else
            document = PublicProposalDocument(json)
            exporting = true
            #endif
        } catch {
            self.error = error.localizedDescription
        }
    }
}
#endif
