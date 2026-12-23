# Pizza²

<p align="center">
  <img src="Branding/Pizza2-Logo-transparent.png" width="160" alt="Pizza², eine in acht Stücke geschnittene Pizza mit hochgestellter Zwei">
</p>

**Mehr Pizza fürs Geld.** Vergleiche runde Pizzen und Bleche anhand von **Euro pro Quadratdezimeter (€/dm²)**, auf iPhone, Apple Watch, Mac und im Browser.

**[Web-Rechner öffnen](https://woses.github.io/Pizza2/)**

<p align="center">
  <img src="web/assets/PizzaSalami.png" width="108" alt="Pizza Salami">
  &nbsp;
  <img src="web/assets/PizzaVegetariana.png" width="108" alt="Pizza Vegetariana mit Brokkoli, Pilzen und Paprika">
  &nbsp;
  <img src="web/assets/PizzaChicken.png" width="108" alt="Pizza mit Hähnchen, Brokkoli und Hollandaise">
  &nbsp;
  <img src="web/assets/PizzaQuattroFormaggi.png" width="108" alt="Pizza Quattro Formaggi">
</p>

## 📐 Warum €/dm²?

Der Durchmesser allein sagt wenig darüber aus, wie viel Pizza man bekommt. Verdoppelt sich der Durchmesser, vervierfacht sich die Fläche. Die Preise werden bei größeren Pizzen aber oft nicht im gleichen Verhältnis hochgerechnet.

Ein Preis pro cm² wäre zwar mathematisch möglich, ergibt aber oft nur kleine Beträge wie 0,01 oder 0,02 €. Mit zum Beispiel **1 bis 2 € pro dm²** lassen sich Unterschiede viel leichter einordnen. Genau dafür ist dieser gemeinsame Maßstab gedacht: Welche Größe und welcher Laden bieten mehr Pizza fürs Geld?

```text
Runde Pizza:   Fläche in dm² = π × (Durchmesser in cm / 2)² / 100
Blech:         Fläche in dm² = Breite in cm × Länge in cm / 100
Flächenpreis:  Gesamtpreis in Euro / Fläche in dm²
```

Eine Pizza mit 30 cm Durchmesser hat etwa 7,07 dm². Bei 9 € ergibt das **1,27 €/dm²**. Die Rangfolge verwendet ungerundete Werte, die Anzeige rundet auf zwei Nachkommastellen.

## 🍕 Was du vergleichen kannst

- Runde Pizzen und rechteckige Bleche mit Voreinstellungen und eigenen Maßen.
- Klassische Sorten, Hähnchen mit Brokkoli und Hollandaise sowie eigene Sorten und Geschäfte.
- **Beleger:** Margherita als Basis, Zutaten auswählen, Aufpreise eingeben und den Gesamtpreis vergleichen. Recherchierte Vorlagen zeigen unterschiedliche Preise nach Anbieter und Größe. 47 vorgeschlagene Zutaten, eigene Zutaten und kostenlose Extras sind möglich. Namen wie Hawaii oder Hähnchen Brokkoli Hollandaise wählen passende Zutaten aus; eigene gespeicherte Rezepte liefern weitere Vorschläge. Der Name bleibt mit fertigen Angeboten vergleichbar, die Kennzeichnung „Beleger, selbst zusammengestellt“ bleibt sichtbar. Eine dynamische Vorschau zeigt Zutaten und obenauf verteilte Saucen. Die Zutaten sind nach Gruppen sortiert, bei ausreichender Breite stehen zwei nebeneinander. Kleine Info-Symbole erklären die Felder bei Bedarf.
- Suche, Favoriten, Preislimit und Sortierung nach Flächenpreis, Gesamtpreis oder Fläche.
- Direktvergleich für zwei Angebote, mit Stückzahlen und einmaligen Lieferkosten.
- Lokale Sicherungen mit Importvorschau, Rückgängig und Wiederherstellung. JSON-Dateien können zwischen Web, iPhone und Mac ausgetauscht werden.
- Helles, dunkles oder systemabhängiges Design mit symbolischen Pizza-Illustrationen.

<p align="center">
  <img src="Branding/Readme/ingredients.svg" width="720" alt="Zutaten im Pizza²-Stil, von Basilikum und Paprika über Lachs und Dönerfleisch bis zu verschiedenen Käsesorten">
</p>

**Deine Pizza, deine Beläge.** Die Zutatenliste und die Pizzavorschau verwenden dieselben kleinen Motive. Mozzarella, Gorgonzola, Feta, Parmesan und Cheddar haben jeweils ein eigenes Symbol. Saucen werden zum Schluss über den Belägen verteilt.

Die mitgelieferten Menübeispiele haben neutrale Geschäftsnamen und ein Abrufdatum. Sie sind keine Live-Angebote. Beleger-Kombinationen werden aus Basispreis und ausgewählten Zuschlägen berechnet; sie sind keine unveränderten Menüartikel. Alle Quellen und Grenzen stehen in [EXAMPLE_SOURCES.md](EXAMPLE_SOURCES.md).

Belagmenge, Dicke, Rand, Geschmack und Qualität werden nicht bewertet. Mindestbestellwert, Rabatte und gemischte Warenkörbe sind nicht enthalten. Die Watch hat einen eigenständigen Schnellvergleich; beim Beleger wird dort der vollständige Preis einschließlich Zutaten eingetragen.

## 💡 Wie die Idee entstanden ist

An meiner Berufsschule haben wir damals oft Pizza gegessen. Ich wollte wissen, welche Größe sich bei welchem Laden am meisten lohnt. 2018/2019 habe ich dafür ein simples Programm in Java geschrieben. 2019 wurde daraus eine Android-App für mich selbst.

Etwa 2021 funktionierte die App nach Änderungen rund um Android Studio ohne zusätzliche Überarbeitung nicht mehr. Die Zeit dafür habe ich damals nicht mehr reingesteckt. Bei Pizzabestellungen kam deshalb wieder der Taschenrechner zum Einsatz. Das dauerte aber jedes Mal zu lange. Bei einer weiteren Bestellung war klar: Ich brauche wieder eine App dafür.

So bekommt Pizza² einen neuen Anlauf für Apple-Geräte und das Web.

## 🛠️ Starten und entwickeln

Für die Apple-Apps `Pizza2.xcodeproj` in Xcode öffnen und das Scheme `Pizza2-iOS`, `Pizza2-Mac` oder `Pizza2-Watch` auswählen. Mindestversionen sind iOS 17, macOS 14 und watchOS 10. Das eingecheckte Projekt lässt sich direkt öffnen; nach Änderungen an `project.yml` wird es mit XcodeGen neu erzeugt.

```sh
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
swift test
swift run PizzaWebExport web/data/catalog.json
node --test web/tests/*.test.mjs
node tools/build-web.mjs
python3 -m http.server 8765 --directory build/web --bind 127.0.0.1
```

Der Web-Build benötigt Node 26. Der Swift-Export hält Sorten, Preisvorlagen und Rechenreferenzen für App und Web gemeinsam. Die Website wird über den [Pages-Workflow](.github/workflows/pages.yml) gebaut und veröffentlicht.

## 💾 Daten und weitere Hinweise

Die Apple-Apps speichern lokal auf dem jeweiligen Gerät, die Web-Version im lokalen Browserspeicher. Es gibt keine automatische Synchronisierung. Unter **Daten & Hilfe** lässt sich eine JSON-Sicherung exportieren und auf einem anderen Gerät importieren. Vorhandene Angebote und Favoriten werden beim Zusammenführen nicht überschrieben.

Sichere wichtige Listen zusätzlich als Datei. Das Löschen von Browserdaten, ein privates Browserfenster oder Geräteverlust können lokale Daten entfernen. Beschädigte Angebotsdateien werden nicht still durch eine leere Liste ersetzt.

- [Installation und Gerätesignierung](INSTALLATION.md)
- [Testergebnisse und offene Prüfungen](BUILD_STATUS.md)
- [Beispielquellen](EXAMPLE_SOURCES.md)
- [Änderungen](CHANGELOG.md)
- [Logo und Illustrationen](Branding/README.md)

Das Repository heißt technisch `Pizza2`, die App **Pizza²**.

## 📱 Responsive Navigation für iPhone, Duo und Foldables

Die globale Aktionsnavigation (`Daten & Hilfe`, `Angebot hinzufügen`) ist genau einmal vorhanden und wechselt nur ihre Position: **unten** auf schmalen oder zu kurzen Flächen (z. B. 320 × 640, 390 × 844, 768 × 339), **rechts** auf breiten, niedrigen Flächen (erster Web-Prüfpunkt 768 × 500 CSS-Pixel) sowie bei zwei nutzbaren Segmenten (Inhalt links, Leiste rechts, Scharnier frei). Filter, „Zurücksetzen“, Direktvergleich und andere kontextbezogene Aktionen bleiben im Inhalt. Die Apple-App hat nur einen Hauptbereich; deshalb wurden ihre zwei vorhandenen globalen Aktionen adaptiv angeordnet, ohne erfundene Tabs.

Die Schwellen stehen zentral in `web/layout.mjs` (`LAYOUT_RULES`) und `Sources/PizzaCore/PizzaLayout.swift` (`PizzaLayoutRules`) und werden in `web/style.css` über `html[data-layout]` gespiegelt: Inhaltsmindestbreite 520 px (plus 2 × 24 px Innenabstand), Leistenbreite 168 px, Abstand 20 px, Leistenmindesthöhe 340 px. Die reine Mindestbreite aus diesen Werten ist 756 px; wirksam ist wegen `wideMinWidth` jedoch **768 px**: 767 × 500 fällt nach unten, 768 × 500 nutzt die rechte Leiste; 768 × 339 bleibt unten, 768 × 340 nutzt die Leiste. Segmentdaten werden nur optional gelesen (`window.viewportSegments` oder `window.getWindowSegments()`); ohne sie gilt die Einzelfläche. Getestet ist das in `web/tests/layout.test.mjs` (Entscheidung, Schwellen, Segmente, Rückfall) und `Tests/PizzaCoreTests/PizzaLayoutTests.swift` (gleiche Regeln nativ). Die SwiftUI-Ansicht kann optionale Segmente über `ComparisonView(segments:)` erhalten; eine Geräte-API dafür ist derzeit nicht angebunden.

Start/Prüfung:

```sh
node --test web/tests/*.test.mjs
node tools/build-web.mjs
node tools/check-web-native.mjs          # braucht Swift (macOS oder Linux-Container)
python3 -m http.server 8765 --directory build/web --bind 127.0.0.1
# manuell: Entwicklertools/Response-Modus bei 320×640, 390×844, 844×390, 767×500, 768×500, 768×339, 768×340
# native: swift test; Xcode-Simulator/Device: compare view im Hoch-/Querformat und im Split View
```

Zusätzlicher Browser-Regressionstest (optional, nicht Teil der macOS-CI): `tools/check-responsive-browser.mjs` prüft mit Playwright/Chromium und WebKit die sieben Viewports, genau eine `nav#app-actions`, keinen horizontalen Überlauf, Touch-Ziele, `aria-expanded`, Auswahl-/Scroll-Erhalt beim Layoutwechsel sowie die optionale Segment-API. Beispiel im offiziellen Playwright-Container:

```sh
docker run --rm -e PLAYWRIGHT_BROWSERS_PATH=/ms-playwright \
  -v "$PWD/build/web":/workspace/build/web:ro -v "$PWD/tools/check-responsive-browser.mjs":/check.mjs:ro \
  -w /tmp mcr.microsoft.com/playwright:v1.55.0-jammy \
  bash -lc 'mkdir -p pw && cd pw && npm init -y >/dev/null 2>&1 && npm install playwright@1.55.0 --no-audit --no-fund >/dev/null 2>&1 && cp /check.mjs ./check.mjs && WEB_ROOT=/workspace/build/web node check.mjs'
```

Linux-Swift: Das Paket baut und testet auch außerhalb von macOS (`swift:6.0`-Container, `swift test`: 39 Tests, 0 Fehler; `swift run PizzaWebExport` erzeugt denselben `catalog.json`). Dafür sind bedingte `canImport`-Zweige in `PizzaLayout.swift`, `OfferStore.swift` und `WebExport/main.swift`; Apple-Plattformen nutzen weiterhin `CoreGraphics`, `Combine` und `CryptoKit`. Der aktuelle Linux-Container belegt nur die Swift-Paketebene, nicht die SwiftUI-/Xcode-App.

Grenzen: Echte Faltgeräte-Segmente hängen vom Browser/System ab und wurden hier nicht auf Hardware geprüft; ein WebKit- oder Playwright-Lauf ist kein iPhone-Test. Die native Segment-/Faltenerkennung ist weiterhin nicht an eine Geräte-API angebunden (`ComparisonView(segments:)` ist optional); physische iPhone-/Duo-Tests und der Xcode-Simulator stehen aus. CI prüft die native App auf macOS. Sichtbare Auswahl ist nicht nur Farbe (`aria-expanded`, Unterstreichung, Rahmen; native Labels/Werte), Ziele sind mindestens 44 × 44 CSS-Pixel/px, Safe Areas und Tastatur-Abstand werden über `env(safe-area-inset-*)` und `--keyboard-inset` berücksichtigt.
