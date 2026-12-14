import SwiftUI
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

    init(offer: PizzaOffer?) {
        original = offer
        _variety = State(initialValue: offer?.variety ?? "Margherita")
        _shop = State(initialValue: offer?.shop ?? "")
        _shape = State(initialValue: offer?.size.shape ?? .round)
        _width = State(initialValue: offer.map { String($0.size.widthCM) } ?? "30")
        _height = State(initialValue: offer.map { String($0.size.heightCM) } ?? "60")
        _price = State(initialValue: offer.map { String(format: "%.2f", $0.priceEUR).replacingOccurrences(of: ".", with: ",") } ?? "")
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
                Section("Was kommt auf den Tisch?") {
                    Menu("Klassische Pizzasorte auswählen") {
                        ForEach(PizzaCatalog.varieties, id: \.self) { name in
                            Button(name) { variety = name }
                        }
                    }
                    TextField("Sorte, z. B. Margherita oder Salami", text: $variety)
                    TextField("Geschäft", text: $shop)
                }
                Section("Größe in Zentimetern") {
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
                Section("Was kostet die ganze Pizza?") {
                    measurementField("Gesamtpreis in €", text: $price)
                    if let draft {
                        LabeledContent("Fläche", value: "\(PizzaFormat.number(draft.size.areaDM2, digits: 2)) dm²")
                        LabeledContent("Vergleichspreis", value: PizzaFormat.unitPrice(draft.eurosPerDM2))
                            .font(.headline).foregroundStyle(PizzaTheme.tomato)
                    } else if let inputError {
                        Text(inputError).font(.footnote).foregroundStyle(.red)
                    } else {
                        Text("Mit Sorte, Geschäft, Maßen und Preis erscheint hier dein Flächenpreis.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                }
                if original?.isExample == true {
                    Text("Dieses Angebot bleibt als Beispiel gekennzeichnet. Eigene Ladenpreise legst du als neues Angebot an.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                if let validationMessage { Text(validationMessage).foregroundStyle(.red) }
                if let message = store.errorMessage { Text(message).foregroundStyle(.red) }
            }
            .formStyle(.grouped)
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
            Button("\(value) cm") { width = String(value) }
                .buttonStyle(.bordered)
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
                                   priceCents: PizzaInput.cents(price), isExample: original?.isExample ?? false)
        if let original, original.variety == offer.variety, original.shop == offer.shop,
           original.size == offer.size, original.priceCents == offer.priceCents {
            return original
        }
        // Edited examples must not claim their changed values still match the source menu.
        return offer
    }
}
