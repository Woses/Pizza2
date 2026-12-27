import SwiftUI
import PizzaStorage
import PizzaCore

private struct ToppingDraft: Identifiable {
    let id = UUID()
    var name: String
    var price: String
    var included: Bool
    var custom: Bool = false
}

struct OfferEditor: View {
    @EnvironmentObject private var store: OfferStore
    @Environment(\.dismiss) private var dismiss
    private let original: PizzaOffer?
    @State private var isBuilder: Bool
    @State private var variety: String
    @State private var shop: String
    @State private var shape: PizzaShape
    @State private var width: String
    @State private var height: String
    @State private var price: String
    @State private var toppings: [ToppingDraft]
    @State private var ingredientWidth: CGFloat = 0
    @State private var presetID = ""
    @State private var validationMessage: String?
    @State private var startingFields: [String]?
    @State private var confirmDiscard = false
    @State private var showRecipeIdeas = false

    private var currentFields: [String] {
        [String(isBuilder), variety, shop, shape.rawValue, width, height, price, presetID]
            + toppings.flatMap { [$0.name, $0.price, String($0.included)] }
    }
    private var hasChanges: Bool { startingFields.map { $0 != currentFields } ?? false }
    private var suggestions: [PizzaNameSuggestion] { PizzaIngredients.suggestions(offers: store.offers) }
    private var matchingName: PizzaNameSuggestion? { PizzaIngredients.match(variety, in: suggestions) }
    private var filteredSuggestions: [PizzaNameSuggestion] {
        let q = PizzaIngredients.folded(variety)
        return Array(suggestions.filter { !q.isEmpty && PizzaIngredients.folded($0.name).contains(q) }.prefix(3))
    }
    private var presets: [PizzaBuilderPreset] { (try? PizzaBuilderCatalog.presets()) ?? [] }
    private var preset: PizzaBuilderPreset? { presets.first { $0.id == presetID } }

    init(offer: PizzaOffer?, asTemplate: Bool = false, initialVariety: String? = nil) {
        original = asTemplate ? nil : offer
        let builder = offer?.recipe != nil || initialVariety == "Beleger" || offer?.variety == "Beleger"
        _isBuilder = State(initialValue: builder)
        let name = initialVariety ?? offer?.variety ?? "Margherita"
        _variety = State(initialValue: name == "Beleger" ? "" : name)
        _shop = State(initialValue: asTemplate ? "" : (offer?.shop ?? ""))
        _shape = State(initialValue: offer?.size.shape ?? .round)
        _width = State(initialValue: offer.map { String($0.size.widthCM) } ?? "30")
        _height = State(initialValue: offer.map { String($0.size.heightCM) } ?? "60")
        let base = offer?.recipe?.basePriceCents ?? offer?.priceCents
        _price = State(initialValue: base.map { Self.priceInput($0) } ?? "")
        let selected = offer?.recipe?.toppings ?? []
        let drafts = selected.map { ToppingDraft(name: $0.name, price: Self.priceInput($0.priceCents), included: true, custom: true) }
        _toppings = State(initialValue: drafts + PizzaBuilderCatalog.suggestedToppings.filter { name in !selected.contains { $0.name == name } }
            .map { ToppingDraft(name: $0, price: "", included: false) })
    }
    private static func priceInput(_ cents: Int) -> String { String(format: "%.2f", Double(cents) / 100).replacingOccurrences(of: ".", with: ",") }
    private func sizeValue() throws -> PizzaSize {
        try PizzaSize(shape: shape, widthCM: PizzaInput.dimension(width), heightCM: shape == .rectangle ? PizzaInput.dimension(height) : 0)
    }
    private func recipeValue() throws -> PizzaRecipe {
        try PizzaRecipe(basePriceCents: PizzaInput.cents(price), toppings: toppings.filter(\.included).map {
            try PizzaTopping(name: $0.name, priceCents: PizzaInput.nonnegativeCents($0.price))
        })
    }
    private var preview: (area: Double, cents: Int)? {
        guard let size = try? sizeValue(), let cents = try? (isBuilder ? recipeValue().priceCents : PizzaInput.cents(price)) else { return nil }
        return (size.areaDM2, cents)
    }
    private var draft: PizzaOffer? { try? makeOffer() }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Group {
                        if isBuilder { RecipePizzaView(ingredients: toppings.filter(\.included).map(\.name)) }
                        else { PizzaArtworkView(variety: variety, size: 210) }
                    }.frame(width: 210, height: 210).frame(maxWidth: .infinity).accessibilityHidden(true)
                    Toggle("Als Beleger zusammenstellen", isOn: $isBuilder)
                    HStack(spacing: 4) {
                        Menu {
                            ForEach(PizzaIngredients.sortedTemplateList) { item in
                                Button { applyTemplate(item) } label: {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(item.name)
                                        Text(PizzaIngredients.summary(for: item))
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .accessibilityLabel("\(item.name), \(PizzaIngredients.summary(for: item))")
                            }
                        } label: {
                            HStack {
                                Text("Pizzasorte auswählen")
                                Spacer(minLength: 0)
                            }
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                            .contentShape(Rectangle())
                        }
                        Button { showRecipeIdeas = true } label: {
                            Image(systemName: "magnifyingglass")
                                .font(.body.weight(.semibold))
                                .foregroundStyle(PizzaTheme.tomato)
                                .frame(width: 44, height: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Pizzasorte oder Vorlage suchen")
                    }
                    .frame(minHeight: 44)
                    VStack(alignment: .leading, spacing: 0) {
                        EditorInfoHeader(title: isBuilder ? "Name deiner Pizza" : "Pizzasorte", topic: "name")
                        TextField("Zum Beispiel Hawaii", text: $variety)
                    }
                    if isBuilder { nameSuggestions }
                    VStack(alignment: .leading, spacing: 0) {
                        EditorInfoHeader(title: "Geschäft", topic: "shop")
                        TextField("Name des Geschäfts", text: $shop)
                    }
                    if isBuilder {
                        VStack(alignment: .leading, spacing: 0) {
                            EditorInfoHeader(title: "Preisvorlage", topic: "preset", extra: preset?.note ?? "")
                            Picker("Preisvorlage", selection: $presetID) {
                                Text("Eigene Preise").tag("")
                                ForEach(presets) { Text("\($0.shop) · \($0.size.label)").tag($0.id) }
                            }.labelsHidden()
                        }
                    }
                } header: { EditorInfoHeader(title: "1 · Sorte und Geschäft", topic: "overview") }
                sizeSection
                priceSection
                if isBuilder { toppingSection }
                if shop.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text("Zum Speichern fehlt noch das Geschäft.").font(.footnote).foregroundStyle(PizzaTheme.muted)
                }
                if original?.isExample == true {
                    EditorInfoHeader(title: "Beispielangebot", topic: "example").font(.caption)
                }
                if let validationMessage { Text(validationMessage).foregroundStyle(PizzaTheme.tomato) }
                if let message = store.errorMessage { Text(message).foregroundStyle(PizzaTheme.tomato) }
            }.formStyle(.grouped).foregroundStyle(PizzaTheme.ink).scrollContentBackground(.hidden).background(PizzaTheme.canvas)
                .onChange(of: shape) { _, value in
                    if let preset, preset.size.shape == value { width = String(preset.size.widthCM); height = String(preset.size.heightCM) }
                    else { width = value == .round ? "30" : "40"; height = value == .round ? "0" : "60" }
                }
                .onChange(of: presetID) { _, id in if let preset = presets.first(where: { $0.id == id }) { apply(preset) } }
                .onChange(of: variety) { _, _ in
                    if isBuilder, !toppings.contains(where: \.included), let match = matchingName, match.hasRecipe {
                        selectIngredients(match.ingredients)
                    }
                }
                .onChange(of: isBuilder) { old, new in
                    if new, !toppings.contains(where: \.included), let match = matchingName, match.hasRecipe {
                        selectIngredients(match.ingredients)
                    }
                    if old && !new, let recipe = try? recipeValue() { price = Self.priceInput(recipe.priceCents); presetID = "" }
                }
                .navigationTitle(original == nil ? "Neues Angebot" : "Angebot bearbeiten")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Abbrechen") {
                            if hasChanges { confirmDiscard = true } else { dismiss() }
                        }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Speichern") {
                            do { if store.save(try makeOffer()) { dismiss() } }
                            catch { validationMessage = error.localizedDescription }
                        }.disabled(draft == nil)
                    }
                }
        }
        .onAppear { if startingFields == nil { startingFields = currentFields } }
        .interactiveDismissDisabled(hasChanges)
        .sheet(isPresented: $showRecipeIdeas) {
            BuilderRecipePicker { idea in applyTemplate(idea) }
        }
        .confirmationDialog("Änderungen verwerfen?", isPresented: $confirmDiscard, titleVisibility: .visible) {
            Button("Änderungen verwerfen", role: .destructive) { dismiss() }
            Button("Weiter bearbeiten", role: .cancel) {}
        }
        #if os(macOS)
        .frame(width: 600, height: 720)
        #endif
    }
    private var nameSuggestions: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(filteredSuggestions) { suggestion in
                Button { variety = suggestion.name; if suggestion.hasRecipe { selectIngredients(suggestion.ingredients) } } label: {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(suggestion.name)
                        Text(PizzaIngredients.summary(for: suggestion)).font(.caption).foregroundStyle(PizzaTheme.muted)
                    }.frame(maxWidth: .infinity, minHeight: 44, alignment: .leading).contentShape(Rectangle())
                }.buttonStyle(.plain)
            }
            if let match = matchingName {
                let count = store.offers.filter { PizzaIngredients.folded($0.variety) == PizzaIngredients.folded(match.name) }.count
                Text(match.hasRecipe ? "Rezeptvorschlag · \(count) passende Angebote" : "Name erkannt · Beläge selbst auswählen").font(.footnote).foregroundStyle(PizzaTheme.muted)
            }
        }
    }
    private func applyTemplate(_ idea: PizzaNameSuggestion) {
        variety = idea.name
        if isBuilder, idea.hasRecipe { selectIngredients(idea.ingredients) }
    }
    private func selectIngredients(_ names: [String]) {
        let old = toppings
        for index in toppings.indices { toppings[index].included = false }
        var selected = Set<String>()
        for name in names {
            let key = PizzaIngredients.key(name)
            guard selected.insert(key).inserted else { continue }
            let matches = old.indices.filter { PizzaIngredients.key(old[$0].name) == key }
            if let index = matches.first(where: { old[$0].included }) ?? matches.first(where: { !old[$0].price.isEmpty }) ?? matches.first {
                toppings[index].included = true
            } else { toppings.append(ToppingDraft(name: name, price: "", included: true, custom: true)) }
        }
    }
    private var sizeSection: some View {
        Section {
            Picker("Form", selection: $shape) { ForEach(PizzaShape.allCases) { Text($0.title).tag($0) } }.pickerStyle(.segmented)
            if shape == .round {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 84))], spacing: 8) { sizePresets }
                measurementField("Durchmesser (cm)", text: $width)
            } else {
                Button("Blech 33 × 46 cm") { width = "33"; height = "46" }
                Button("Blech 40 × 60 cm") { width = "40"; height = "60" }
                measurementField("Breite (cm)", text: $width); measurementField("Länge (cm)", text: $height)
            }
            if let preset, (try? sizeValue()) != preset.size {
                Text("Die Größe weicht von der Vorlage ab. Die Aufpreise wurden nicht hochgerechnet. Bitte prüfe sie anhand deiner Karte.").font(.footnote).foregroundStyle(PizzaTheme.tomato)
            }
        } header: { EditorInfoHeader(title: "2 · Größe in Zentimetern", topic: "size") }
    }
    private var priceSection: some View {
        Section {
            measurementField(isBuilder ? "Preis der Margherita-Basis (€)" : "Gesamtpreis in €", text: $price)
            if let preview {
                if isBuilder { LabeledContent("Basis + gewählte Beläge", value: PizzaFormat.money(Double(preview.cents) / 100)) }
                LabeledContent("Fläche", value: "\(PizzaFormat.number(preview.area, digits: 2)) dm²")
                LabeledContent("Vergleichspreis", value: PizzaFormat.unitPrice(Double(preview.cents) / 100 / preview.area)).font(.headline).foregroundStyle(PizzaTheme.tomato)
                if isBuilder, let recipe = try? recipeValue() { Text(recipe.summary).font(.footnote).foregroundStyle(PizzaTheme.muted) }
            }
        } header: { EditorInfoHeader(title: isBuilder ? "3 · Basis und Gesamtpreis" : "3 · Gesamtpreis und Ergebnis", topic: "price") }
    }
    private func toppingIndices(_ group: String) -> [Int] {
        toppings.indices.filter { PizzaIngredients.group(for: toppings[$0].name) == group }
            .sorted { toppings[$0].name.localizedStandardCompare(toppings[$1].name) == .orderedAscending }
    }
    private var toppingSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 18) {
                ForEach(PizzaIngredients.groups) { group in
                    let indices = toppingIndices(group.id)
                    if !indices.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(group.title).font(.subheadline.bold()).foregroundStyle(PizzaTheme.ink)
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), alignment: .top), count: ingredientWidth >= 500 ? 2 : 1), alignment: .leading, spacing: 12) {
                                ForEach(indices, id: \.self) { index in toppingRow($toppings[index]) }
                            }
                        }
                    }
                }
            }.background(GeometryReader { proxy in
                Color.clear.onAppear { ingredientWidth = proxy.size.width }.onChange(of: proxy.size.width) { _, value in ingredientWidth = value }
            })
            Button("Eigene Zutat hinzufügen", systemImage: "plus.circle") {
                toppings.append(ToppingDraft(name: "", price: "", included: true, custom: true))
            }.disabled(toppings.count >= 50)
        } header: { EditorInfoHeader(title: "4 · Beläge und Aufpreise", topic: "toppings") }
    }
    private func toppingRow(_ topping: Binding<ToppingDraft>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Toggle(isOn: topping.included) {
                HStack(spacing: 10) {
                    IngredientSymbol(name: topping.wrappedValue.name).frame(width: 30, height: 30).accessibilityHidden(true)
                    Text(topping.wrappedValue.name.isEmpty ? "Eigene Zutat" : topping.wrappedValue.name)
                }
            }
            if topping.wrappedValue.custom { TextField("Name der Zutat", text: topping.name) }
            if topping.wrappedValue.included { measurementField("Aufpreis (€)", text: topping.price) }
        }.padding(12).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(PizzaTheme.surface, in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(PizzaTheme.border.opacity(0.5)))
    }
    private var sizePresets: some View {
        ForEach(PizzaCatalog.diameters, id: \.self) { value in
            let selected = Double(width.replacingOccurrences(of: ",", with: ".")) == Double(value)
            Button { width = String(value) } label: {
                Text("\(selected ? "✓ " : "")\(value) cm").font(.subheadline.monospacedDigit())
                    .frame(maxWidth: .infinity, minHeight: 44).foregroundStyle(selected ? PizzaTheme.onAccent : PizzaTheme.ink)
                    .background(selected ? PizzaTheme.tomato : PizzaTheme.surface, in: RoundedRectangle(cornerRadius: 10))
                    .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(selected ? PizzaTheme.tomato : PizzaTheme.border)).contentShape(Rectangle())
            }.buttonStyle(.plain).accessibilityValue(selected ? "Ausgewählt" : "")
        }
    }
    private func measurementField(_ label: String, text: Binding<String>) -> some View {
        TextField(label, text: text)
            #if os(iOS)
            .keyboardType(.decimalPad)
            #endif
    }
    private func apply(_ preset: PizzaBuilderPreset) {
        let selected = toppings.filter(\.included).map(\.name)
        shape = preset.size.shape; width = String(preset.size.widthCM); height = String(preset.size.heightCM)
        shop = preset.shop; price = Self.priceInput(preset.basePriceCents)
        toppings = preset.toppings.map { topping in ToppingDraft(name: topping.name, price: Self.priceInput(topping.priceCents), included: selected.contains { PizzaIngredients.key($0) == PizzaIngredients.key(topping.name) }) }
        for name in PizzaBuilderCatalog.suggestedToppings where !toppings.contains(where: { PizzaIngredients.key($0.name) == PizzaIngredients.key(name) }) {
            toppings.append(ToppingDraft(name: name, price: "", included: selected.contains { PizzaIngredients.key($0) == PizzaIngredients.key(name) }))
        }
        for name in selected where !toppings.contains(where: { PizzaIngredients.key($0.name) == PizzaIngredients.key(name) }) {
            toppings.append(ToppingDraft(name: name, price: "", included: true, custom: true))
        }
    }
    private func makeOffer() throws -> PizzaOffer {
        let size = try sizeValue(), recipe = isBuilder ? try recipeValue() : nil
        let cents = try recipe?.priceCents ?? PizzaInput.cents(price)
        let offer = try PizzaOffer(id: original?.id ?? UUID(), variety: (isBuilder ? matchingName?.name : nil) ?? variety, shop: shop, size: size, priceCents: cents,
            isExample: original?.isExample == true && recipe == nil, exampleSnapshot: nil,
            isFavorite: original?.isFavorite ?? false, rating: original?.rating, recipe: recipe)
        if let original, original.variety == offer.variety, original.shop == offer.shop, original.size == offer.size,
           original.priceCents == offer.priceCents, original.rating == offer.rating, original.recipe == offer.recipe { return original }
        return offer
    }
}

private struct BuilderRecipePicker: View {
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""
    let select: (PizzaNameSuggestion) -> Void

    private var matches: [PizzaNameSuggestion] { PizzaIngredients.matchingTemplates(query) }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("Eine Vorlage wählt Name und Zutaten aus. Preise und Aufpreise legst du selbst fest.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                Section {
                    if matches.isEmpty { Text("Keine passenden Vorlagen.") }
                    ForEach(matches) { idea in
                        Button {
                            select(idea)
                            dismiss()
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(idea.name).font(.headline)
                                Text(PizzaIngredients.summary(for: idea))
                                    .font(.subheadline).foregroundStyle(.secondary)
                            }.frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        }
                    }
                }
            }
            .searchable(text: $query, prompt: "Pizza oder Zutat")
            .navigationTitle("Pizzasorte oder Vorlage")
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Abbrechen") { dismiss() } } }
        }
        #if os(macOS)
        .frame(minWidth: 450, minHeight: 510)
        #endif
    }
}
