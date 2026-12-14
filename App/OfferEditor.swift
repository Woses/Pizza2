import SwiftUI
import PizzaStorage
import PizzaCore

struct OfferEditor: View {
    @EnvironmentObject private var store: OfferStore
    @Environment(\.dismiss) private var dismiss
    private let original: PizzaOffer?
    @State private var variety: String
    @State private var shop: String
    @State private var shape: PizzaShape
    @State private var width: String
    @State private var height: String
    @State private var price: String
    @State private var validationMessage: String?

    init(offer: PizzaOffer?, asTemplate: Bool = false) {
        original = asTemplate ? nil : offer
        _variety = State(initialValue: offer?.variety ?? "Margherita")
        _shop = State(initialValue: asTemplate ? "" : (offer?.shop ?? ""))
        _shape = State(initialValue: offer?.size.shape ?? .round)
        _width = State(initialValue: offer.map { String($0.size.widthCM) } ?? "30")
        _height = State(initialValue: offer.map { String($0.size.heightCM) } ?? "60")
        _price = State(initialValue: offer.map { String(format: "%.2f", $0.priceEUR).replacingOccurrences(of: ".", with: ",") } ?? "")
    }

    private var preview: (area: Double, unit: Double)? {
        guard let size = try? PizzaSize(shape: shape, widthCM: PizzaInput.dimension(width),
                                       heightCM: shape == .rectangle ? PizzaInput.dimension(height) : 0),
              let cents = try? PizzaInput.cents(price) else { return nil }
        return (size.areaDM2, Double(cents) / 100 / size.areaDM2)
    }

    private var draft: PizzaOffer? { try? makeOffer() }
    private var inputError: String? {
        guard !shop.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !variety.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !price.trimmingCharacters(in: .whitespaces).isEmpty else { return nil }
        do { _ = try makeOffer(); return nil }
        catch { return error.localizedDescription }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("1 · Sorte und Geschäft") {
                    Image(PizzaCatalog.artwork(for: variety)).resizable().scaledToFit().frame(height: 100).frame(maxWidth: .infinity).accessibilityHidden(true)
                    Menu("Pizzasorte auswählen") {
                        ForEach(PizzaCatalog.varieties, id: \.self) { name in
                            Button(name) { variety = name }
                        }
                    }
                    TextField("Sorte, z. B. Margherita oder Salami", text: $variety)
                    TextField("Geschäft (Pflichtfeld)", text: $shop)
                }
                Section("2 · Größe in Zentimetern") {
                    Picker("Form", selection: $shape) {
                        ForEach(PizzaShape.allCases) { Text($0.title).tag($0) }
                    }.pickerStyle(.segmented)
                    if shape == .round {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 72))], spacing: 8) { presets }
                        measurementField("Durchmesser (cm)", text: $width)
                    } else {
                        Button("Blech 33 × 46 cm") { width = "33"; height = "46" }
                        Button("Blech 40 × 60 cm") { width = "40"; height = "60" }
                        measurementField("Breite (cm)", text: $width)
                        measurementField("Länge (cm)", text: $height)
                    }
                }
                Section("3 · Gesamtpreis und Ergebnis") {
                    measurementField("Gesamtpreis in €", text: $price)
                    if let preview {
                        LabeledContent("Fläche", value: "\(PizzaFormat.number(preview.area, digits: 2)) dm²")
                        LabeledContent("Vergleichspreis", value: PizzaFormat.unitPrice(preview.unit))
                            .font(.headline).foregroundStyle(PizzaTheme.tomato)
                    } else if let inputError {
                        Text(inputError).font(.footnote).foregroundStyle(.red)
                    } else {
                        Text("Gib Maße und Gesamtpreis ein. Der Flächenpreis erscheint sofort, auch ohne Geschäft.")
                            .font(.footnote).foregroundStyle(PizzaTheme.muted)
                    }
                }
                if shop.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text("Zum Speichern fehlt noch das Geschäft.").font(.footnote).foregroundStyle(PizzaTheme.muted)
                }
                if original?.isExample == true {
                    Text("Dieses Angebot bleibt als Beispiel gekennzeichnet. Eigene Ladenpreise legst du als neues Angebot an.")
                        .font(.footnote).foregroundStyle(PizzaTheme.muted)
                }
                if let validationMessage { Text(validationMessage).foregroundStyle(.red) }
                if let message = store.errorMessage { Text(message).foregroundStyle(.red) }
            }
            .formStyle(.grouped)
            .foregroundStyle(PizzaTheme.ink)
            .scrollContentBackground(.hidden)
            .background(PizzaTheme.canvas)
            .onChange(of: shape) { _, value in
                width = value == .round ? "30" : "40"
                height = value == .round ? "0" : "60"
            }
            .navigationTitle(original == nil ? "Neues Angebot" : "Angebot bearbeiten")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Abbrechen") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Speichern") {
                        do {
                            let offer = try makeOffer()
                            if store.save(offer) { dismiss() }
                        } catch { validationMessage = error.localizedDescription }
                    }.disabled(draft == nil)
                }
            }
        }
        #if os(macOS)
        .frame(width: 560, height: 650)
        #endif
    }

    private var presets: some View {
        ForEach(PizzaCatalog.diameters, id: \.self) { value in
            Button { width = String(value) } label: {
                let selected = Double(width.replacingOccurrences(of: ",", with: ".")) == Double(value)
                Text("\(selected ? "✓ " : "")\(value) cm")
            }
                .buttonStyle(.bordered).frame(minHeight: 44)
                .tint((Double(width.replacingOccurrences(of: ",", with: ".")) == Double(value)) ? PizzaTheme.tomato : .secondary)
        }
    }

    private func measurementField(_ label: String, text: Binding<String>) -> some View {
        TextField(label, text: text)
            #if os(iOS)
            .keyboardType(.decimalPad)
            #endif
    }

    private func makeOffer() throws -> PizzaOffer {
        let size = try PizzaSize(shape: shape, widthCM: PizzaInput.dimension(width),
                                 heightCM: shape == .rectangle ? PizzaInput.dimension(height) : 0)
        let offer = try PizzaOffer(id: original?.id ?? UUID(), variety: variety, shop: shop, size: size,
                                   priceCents: PizzaInput.cents(price), isExample: original?.isExample ?? false, isFavorite: original?.isFavorite ?? false)
        if let original, original.variety == offer.variety, original.shop == offer.shop,
           original.size == offer.size, original.priceCents == offer.priceCents {
            return original
        }
        // Edited examples must not claim their changed values still match the source menu.
        return offer
    }
}
