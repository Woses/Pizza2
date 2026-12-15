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
    private var suggestions: [PizzaNameSuggestion] { PizzaIngredients.suggestions(offers: store.offers) }
    private var matchingName: PizzaNameSuggestion? { PizzaIngredients.match(variety, in: suggestions) }
    private var filteredSuggestions: [PizzaNameSuggestion] {
        let q = PizzaIngredients.folded(variety)
        return Array(suggestions.filter { q.isEmpty || PizzaIngredients.folded($0.name).contains(q) }.prefix(5))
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
                Section("1 · Sorte und Geschäft") {
                    Group {
                        if isBuilder { RecipePizzaView(ingredients: toppings.filter(\.included).map(\.name)).frame(width: 150, height: 150) }
                        else { Image(PizzaCatalog.artwork(for: variety)).resizable().scaledToFit().frame(height: 90) }
                    }.frame(maxWidth: .infinity).accessibilityHidden(true)
                    Toggle("Als Beleger zusammenstellen", isOn: $isBuilder)
                    Menu("Pizzasorte auswählen") {
                        ForEach(PizzaCatalog.varieties, id: \.self) { name in Button(name) { variety = name } }
                    }
                    TextField(isBuilder ? "Name deiner Pizza, z. B. Hawaii" : "Sorte, z. B. Margherita", text: $variety)
                    if isBuilder { nameSuggestions }
                    TextField("Geschäft (Pflichtfeld)", text: $shop)
                    if isBuilder {
                        Text("Ein Beleger startet mit einer Margherita. Wähle die Zutaten und trage die jeweiligen Aufpreise ein.").font(.footnote).foregroundStyle(PizzaTheme.muted)
                        Picker("Preisvorlage", selection: $presetID) {
                            Text("Eigene Preise").tag("")
                            ForEach(presets) { Text("\($0.shop) · \($0.size.label)").tag($0.id) }
                        }
                        if let preset { Text(preset.note).font(.footnote).foregroundStyle(PizzaTheme.muted) }
                    }
                }
                sizeSection
                priceSection
                if isBuilder { toppingSection }
                if shop.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text("Zum Speichern fehlt noch das Geschäft.").font(.footnote).foregroundStyle(PizzaTheme.muted)
                }
                if original?.isExample == true {
                    Text("Dieses Angebot bleibt als Beispiel gekennzeichnet. Bei Änderungen entfällt das Abrufdatum.").font(.footnote).foregroundStyle(PizzaTheme.muted)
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
                    if isBuilder, let match = matchingName, match.hasRecipe { selectIngredients(match.ingredients) }
                }
                .onChange(of: isBuilder) { old, new in
                    if new, let match = matchingName, match.hasRecipe { selectIngredients(match.ingredients) }
                    if old && !new, let recipe = try? recipeValue() { price = Self.priceInput(recipe.priceCents); presetID = "" }
                }
                .navigationTitle(original == nil ? "Neues Angebot" : "Angebot bearbeiten")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Abbrechen") { dismiss() } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Speichern") {
                            do { if store.save(try makeOffer()) { dismiss() } }
                            catch { validationMessage = error.localizedDescription }
                        }.disabled(draft == nil)
                    }
                }
        }
        #if os(macOS)
        .frame(width: 600, height: 720)
        #endif
    }
    private var nameSuggestions: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Der Name wird mit bekannten Sorten und deinen gespeicherten Rezepten abgeglichen. Bei einem Treffer werden die passenden Beläge ausgewählt. Die Aufpreise stammen weiter vom gewählten Anbieter oder von dir.").font(.footnote).foregroundStyle(PizzaTheme.muted)
            ForEach(filteredSuggestions) { suggestion in
                Button { variety = suggestion.name; if suggestion.hasRecipe { selectIngredients(suggestion.ingredients) } } label: {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(suggestion.name)
                        Text(!suggestion.hasRecipe ? "Name vorhanden, Beläge selbst auswählen" : suggestion.ingredients.isEmpty ? "Margherita-Basis" : suggestion.ingredients.joined(separator: ", ")).font(.caption).foregroundStyle(PizzaTheme.muted)
                    }.frame(maxWidth: .infinity, minHeight: 44, alignment: .leading).contentShape(Rectangle())
                }.buttonStyle(.plain)
            }
            if let match = matchingName {
                let count = store.offers.filter { PizzaIngredients.folded($0.variety) == PizzaIngredients.folded(match.name) }.count
                Text("Passend zu \(match.name), \(count) gespeicherte Angebote mit diesem Namen. Im Sortenfilter kannst du sie zusammen vergleichen. Beläge bitte mit der Speisekarte abgleichen.").font(.footnote).foregroundStyle(PizzaTheme.muted)
            }
            Text("Beleger bleiben als selbst zusammengestellt gekennzeichnet. Die Vorschau zeigt die gewählten Zutaten symbolisch. Saucen werden obenauf verteilt. Mengen und Qualität werden nicht bewertet.").font(.caption).foregroundStyle(PizzaTheme.muted)
        }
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
        Section("2 · Größe in Zentimetern") {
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
        }
    }
    private var priceSection: some View {
        Section(isBuilder ? "3 · Margherita-Basis und Gesamtpreis" : "3 · Gesamtpreis und Ergebnis") {
            measurementField(isBuilder ? "Preis der Margherita-Basis (€)" : "Gesamtpreis in €", text: $price)
            if let preview {
                if isBuilder { LabeledContent("Basis + gewählte Beläge", value: PizzaFormat.money(Double(preview.cents) / 100)) }
                LabeledContent("Fläche", value: "\(PizzaFormat.number(preview.area, digits: 2)) dm²")
                LabeledContent("Vergleichspreis", value: PizzaFormat.unitPrice(Double(preview.cents) / 100 / preview.area)).font(.headline).foregroundStyle(PizzaTheme.tomato)
                if isBuilder, let recipe = try? recipeValue() { Text(recipe.summary).font(.footnote).foregroundStyle(PizzaTheme.muted) }
            } else {
                Text(isBuilder ? "Gib den Basispreis und den Aufpreis jeder gewählten Zutat ein. 0 € ist bei kostenlosen Zutaten erlaubt." : "Gib Maße und Gesamtpreis ein. Der Flächenpreis erscheint sofort, auch ohne Geschäft.").font(.footnote).foregroundStyle(PizzaTheme.muted)
            }
        }
    }
    private var toppingSection: some View {
        Section("4 · Beläge und Aufpreise") {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), alignment: .top), count: ingredientWidth >= 500 ? 2 : 1), alignment: .leading, spacing: 12) {
              ForEach($toppings) { $topping in
                VStack(alignment: .leading, spacing: 8) {
                    Toggle(isOn: $topping.included) {
                        HStack(spacing: 10) {
                            IngredientSymbol(name: topping.name).frame(width: 30, height: 30).accessibilityHidden(true)
                            Text(topping.name.isEmpty ? "Eigene Zutat" : topping.name)
                        }
                    }
                    if topping.custom { TextField("Name der Zutat", text: $topping.name) }
                    if topping.included { measurementField("Aufpreis (€)", text: $topping.price) }
                }.padding(12).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .background(PizzaTheme.surface, in: RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(PizzaTheme.border.opacity(0.5)))
              }
            }.background(GeometryReader { proxy in
                Color.clear.onAppear { ingredientWidth = proxy.size.width }.onChange(of: proxy.size.width) { _, value in ingredientWidth = value }
            })
            Button("Eigene Zutat hinzufügen", systemImage: "plus.circle") {
                toppings.append(ToppingDraft(name: "", price: "", included: true, custom: true))
            }.disabled(toppings.count >= 50)
            Text("Pro Zutat gilt der eingegebene Aufpreis einmal pro Pizza. Die Summe wird später mit der Stückzahl multipliziert. Vorlagen verwenden Menüpreise, Kombinationen werden daraus berechnet. Beim Vorlagenwechsel bleiben die gewählten Zutaten erhalten. Fehlt eine Zutat in der Vorlage, trägst du ihren Aufpreis selbst ein.").font(.footnote).foregroundStyle(PizzaTheme.muted)
        }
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
        for name in selected where !toppings.contains(where: { PizzaIngredients.key($0.name) == PizzaIngredients.key(name) }) {
            toppings.append(ToppingDraft(name: name, price: "", included: true, custom: true))
        }
    }
    private func makeOffer() throws -> PizzaOffer {
        let size = try sizeValue(), recipe = isBuilder ? try recipeValue() : nil
        let cents = try recipe?.priceCents ?? PizzaInput.cents(price)
        let sourced = isBuilder && preset?.shop == shop
        let unchangedSource = sourced && size == preset?.size && recipe?.basePriceCents == preset?.basePriceCents
            && (recipe?.toppings.allSatisfy { topping in preset?.toppings.contains(topping) == true } ?? false)
        let offer = try PizzaOffer(id: original?.id ?? UUID(), variety: (isBuilder ? matchingName?.name : nil) ?? variety, shop: shop, size: size, priceCents: cents,
            isExample: original?.isExample == true || sourced, exampleSnapshot: unchangedSource ? PizzaBuilderCatalog.snapshotDate : nil,
            isFavorite: original?.isFavorite ?? false, recipe: recipe)
        if let original, original.variety == offer.variety, original.shop == offer.shop, original.size == offer.size,
           original.priceCents == offer.priceCents, original.recipe == offer.recipe { return original }
        return offer
    }
}
