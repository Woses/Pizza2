import Foundation

public struct PizzaEditorHelpTopic: Encodable, Sendable {
    public let title: String
    public let text: String
}
public enum PizzaEditorHelp {
    public static let topics: [String: PizzaEditorHelpTopic] = [
        "builder": .init(title: "Beleger", text: "Ein Beleger ist eine Pizza, die du selbst aus einer Margherita-Basis und einzelnen Belägen zusammenstellst. Du trägst den Basispreis und die Aufpreise pro Belag ein. In der Liste ist sie als selbst zusammengestellt gekennzeichnet. Die Vorschau zeigt die Zutaten symbolisch."),
        "overview": .init(title: "Sorte und Geschäft", text: "Trag den Namen der Pizza und das Geschäft ein. Als Beleger stellst du die Pizza selbst aus einer Margherita-Basis und einzelnen Belägen zusammen. Im Vergleich bleibt sie als selbst zusammengestellt gekennzeichnet."),
        "name": .init(title: "Name deiner Pizza", text: "Der Name wird lokal mit bekannten Sorten und deinen Angeboten abgeglichen. Bekannte Rezepte wählen die Zutaten aus, etwa Ananas und Schinken für Hawaii. Aufpreise kommen aus der Vorlage oder von dir. Gleiche Namen lassen sich im Sortenfilter zusammen vergleichen."),
        "shop": .init(title: "Geschäft", text: "Trag ein, von welchem Geschäft der Preis stammt. Du kannst einen eigenen Namen verwenden. So erkennst du später, wo du das Angebot bekommst."),
        "preset": .init(title: "Preisvorlage", text: "Die Vorlagen enthalten recherchierte Basispreise und Zuschläge für eine bestimmte Größe. Sie sind Beispiele, keine Live-Angebote. Beim Wechsel bleiben gewählte Zutaten erhalten. Fehlt ein Aufpreis in der Vorlage, trägst du ihn selbst ein."),
        "size": .init(title: "Größe in Zentimetern", text: "Bei einer runden Pizza zählt der Durchmesser, beim Blech Breite und Länge. Eigene Maße sind möglich. Eine doppelt so breite runde Pizza hat die vierfache Fläche. Wechselst du die Größe, prüfe die Preise und Zuschläge anhand der Speisekarte, sie werden nicht automatisch hochgerechnet."),
        "price": .init(title: "Basis und Gesamtpreis", text: "Bei einem Beleger gibst du den Preis der Margherita-Basis ein. Die gewählten Aufpreise werden addiert. Bei einer fertigen Pizza trägst du den vollständigen Preis ein. Der Vergleichspreis ist Gesamtpreis ÷ Fläche in dm². Er wird sofort berechnet, auch bevor du ein Geschäft eingibst."),
        "toppings": .init(title: "Beläge und Aufpreise", text: "Wähle die Zutaten und trage jeweils den Aufpreis pro Pizza ein. 0 € ist bei kostenlosen Zutaten erlaubt. Bei mehreren Pizzen wird der vollständige Preis später mit der Stückzahl multipliziert. Die Vorschau zeigt Zutaten symbolisch und Saucen obenauf, keine Mengen oder Qualität. Eigene Zutaten kannst du ergänzen."),
        "example": .init(title: "Beispiel bearbeiten", text: "Dieses Angebot bleibt ein Beispiel. Ändert sich ein Quellenpreis, entfällt das Abrufdatum. Für einen eigenen Ladenpreis kannst du das Angebot als Vorlage verwenden.")
    ]
}
