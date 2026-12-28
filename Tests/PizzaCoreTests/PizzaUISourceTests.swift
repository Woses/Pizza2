import XCTest
@testable import PizzaCore

/// Quelltextnahe Prüfungen der iOS-Oberflächenkorrekturen (v1.5.2).
/// Die Ansichten selbst liegen im App-/Shared-Target und nicht im SwiftPM-Paket;
/// deshalb prüfen diese Tests gezielt die Struktur der SwiftUI-Quellen.
final class PizzaUISourceTests: XCTestCase {
    private var root: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    }

    private func source(_ path: String) throws -> String {
        try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    /// 1) Der Beleger-Button soll kompakt sein: Die Trennlinie zum Info-Symbol
    /// darf im horizontalen Layout die volle Resthöhe nicht mehr füllen.
    func testBelegerInfoDividerHasBoundedHeight() throws {
        let comparison = try source("App/ComparisonView.swift")
        XCTAssertNotNil(comparison.range(of: ".frame(width: 1, height: 24)"))
        XCTAssertNil(comparison.range(of: "Rectangle()\n                        .fill(PizzaTheme.border)\n                        .frame(width: 1)\n                        .padding(.vertical, 6)"))
        // Info-Symbol und gemeinsame Fläche bleiben erhalten.
        XCTAssertNotNil(comparison.range(of: "private struct BelegerActionSurfaceModifier"))
        XCTAssertNotNil(comparison.range(of: "private var builderInfoButton: some View"))
        XCTAssertNotNil(comparison.range(of: "EditorInfoButton(topic: \"builder\")"))
    }

    /// 2) „Preis vorschlagen“ ist aus dem Hauptmenü entfernt.
    func testMainMenuNoLongerOffersPriceProposal() throws {
        let comparison = try source("App/ComparisonView.swift")
        XCTAssertNil(comparison.range(of: "Preis vorschlagen"))
        XCTAssertNil(comparison.range(of: "showProposal"))
        XCTAssertNil(comparison.range(of: "proposalAction"))
        XCTAssertNil(comparison.range(of: "publicPriceProposal"))
        // Der Einstieg über „Daten & Hilfe“ bleibt unberührt.
        let data = try source("App/DataManagementView.swift")
        XCTAssertNotNil(data.range(of: "PublicProposalView(offers: store.offers)"))
    }

    /// 3) In „Öffentliche Preise“ steht der Vorschlags-Einstieg oben vor der Suche,
    /// und der bisherige Eintrag am unteren Ende der Liste ist entfernt.
    func testPublicPricesShowsProposalAtTopOnly() throws {
        let publicCatalog = try source("Shared/PublicCatalogView.swift")
        let listStart = try XCTUnwrap(publicCatalog.range(of: "List {\n                #if !os(watchOS)\n                Section {\n                    NavigationLink {\n                        PublicProposalView(offers: privateOffers)\n                    } label: {\n                        Label(\"Preis vorschlagen\""))
        let search = try XCTUnwrap(publicCatalog.range(of: ".searchable(text: $query"))
        XCTAssertLessThan(listStart.lowerBound, search.lowerBound)
        let proposals = publicCatalog.components(separatedBy: "Label(\"Preis vorschlagen\"").count - 1
        XCTAssertEqual(proposals, 1, "Nur ein Vorschlags-Button in der Liste")
        // Der frühere untere Eintrag direkt nach dem Ergebnisabschnitt existiert nicht mehr.
        let listEnd = try XCTUnwrap(publicCatalog.range(of: ".navigationTitle(\"Öffentliche Preise\")"))
        let listBody = String(publicCatalog[listStart.lowerBound..<listEnd.lowerBound])
        let links = listBody.components(separatedBy: "PublicProposalView(offers: privateOffers)").count - 1
        XCTAssertEqual(links, 1, "Kein zweiter Vorschlags-Einstieg am Listenende")
        // Korrektur-Vorschläge aus Detailansichten bleiben unverändert.
        XCTAssertNotNil(publicCatalog.range(of: "PublicProposalView(offers: privateOffers, entry: entry)"))
        XCTAssertNil(publicCatalog.range(of: "Label(\"Preis vorschlagen\", systemImage: \"square.and.pencil\") }"))
    }

    /// 4) Die iOS-PLZ-Eingabe schließt die Tastatur nach fünf Ziffern, ohne die
    /// freie Suche oder den Wiedereinstieg in das Feld einzuschränken.
    func testPostalCodeFieldClosesKeyboardAfterFiveDigits() throws {
        let publicCatalog = try source("Shared/PublicCatalogView.swift")
        XCTAssertNotNil(publicCatalog.range(of: "@FocusState private var postalCodeFocused: Bool"))
        XCTAssertNotNil(publicCatalog.range(of: ".focused($postalCodeFocused)"))
        XCTAssertNotNil(publicCatalog.range(of: ".keyboardType(.numberPad)"))
        XCTAssertNotNil(publicCatalog.range(of: "if digits.count == 5 && postalCodeFocused { postalCodeFocused = false }"))
        // Eingabe bleibt auf fünf Ziffern begrenzt und die freie Suche bleibt erhalten.
        XCTAssertNotNil(publicCatalog.range(of: "let digits = String(value.filter(\\.isNumber).prefix(5))"))
        XCTAssertNotNil(publicCatalog.range(of: ".searchable(text: $query, prompt: \"Stadt, Geschäft oder Sorte\")"))
        // Kein bedingungsloses Verstecken des Feldes oder Deaktivieren der Tastatur.
        XCTAssertNil(publicCatalog.range(of: "disabled(postalCode.count == 5)"))
        XCTAssertNil(publicCatalog.range(of: "allowsHitTesting(postalCode.count == 5)"))
    }

    /// 5) Das echte WatchAppIcon-Set liefert Inhalt für watchOS und für den
    /// iOS-SDK-Build des eingebetteten Watch-Targets (Simulator/Device).
    func testWatchAppIconProvidesRealContentForWatchAndEmbeddedIOSBuilds() throws {
        let assetFolder = root.appendingPathComponent("Assets.xcassets/WatchAppIcon.appiconset")
        let data = try Data(contentsOf: assetFolder.appendingPathComponent("Contents.json"))
        let json = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        let images = try XCTUnwrap(json["images"] as? [[String: Any]])
        for platform in ["watchos", "ios"] {
            let entries = images.filter { ($0["platform"] as? String) == platform }
            XCTAssertFalse(entries.isEmpty, "WatchAppIcon braucht einen \(platform)-Eintrag")
            for entry in entries {
                XCTAssertEqual(entry["idiom"] as? String, "universal")
                XCTAssertEqual(entry["size"] as? String, "1024x1024")
                let filename = try XCTUnwrap(entry["filename"] as? String)
                let file = assetFolder.appendingPathComponent(filename)
                XCTAssertTrue(FileManager.default.fileExists(atPath: file.path), "\(filename) muss vorhanden sein")
                let png = try Data(contentsOf: file)
                XCTAssertEqual(Array(png.prefix(8)), [137, 80, 78, 71, 13, 10, 26, 10], "WatchIcon muss ein echtes PNG sein")
            }
        }
        // Kein Abschalten der Einbettung oder Entfernen des Icons als Abkürzung.
        let project = try source("project.yml")
        XCTAssertNotNil(project.range(of: "ASSETCATALOG_COMPILER_APPICON_NAME: WatchAppIcon"))
        XCTAssertNotNil(project.range(of: "target: Pizza2-Watch\n        embed: true"))
    }
}
