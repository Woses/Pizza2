# Pizza²

<p align="center">
  <img src="Branding/Pizza2-Logo-transparent.png" width="160" alt="Pizza², eine in acht Stücke geschnittene Pizza mit hochgestellter Zwei">
</p>

**Mehr Pizza fürs Geld.** Vergleiche runde Pizzen und Bleche anhand von **Euro pro Quadratdezimeter (€/dm²)**, auf iPhone und iPad, Apple Watch, Mac und im Browser.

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
- **Sterne-Bewertung:** Jede Pizza lässt sich zusätzlich zum Favoriten mit 1 bis 5 Sternen bewerten. Die Laden- bzw. Gesamtbewertung ist der ungewichtete Durchschnitt über alle bewerteten Pizzen eines Geschäfts, mit einer Nachkommastelle und der Anzahl (z. B. `4,3 ★ · 15 Pizzen bewertet`); ohne Bewertungen steht „Noch keine Bewertung“. Die Bewertung ist eine persönliche Einschätzung, keine objektive Qualitätsprüfung.
- Direktvergleich für zwei Angebote, mit Stückzahlen und einmaligen Lieferkosten.
- Lokale Sicherungen mit Importvorschau, Rückgängig und Wiederherstellung. JSON-Dateien können zwischen Web, iPhone und Mac ausgetauscht werden.
- Helles, dunkles oder systemabhängiges Design mit symbolischen Pizza-Illustrationen.

<p align="center">
  <img src="Branding/Readme/ingredients.svg" width="720" alt="Zutaten im Pizza²-Stil, von Basilikum und Paprika über Lachs und Dönerfleisch bis zu verschiedenen Käsesorten">
</p>

**Deine Pizza, deine Beläge.** Die Zutatenliste und die Pizzavorschau verwenden dieselben kleinen Motive. Mozzarella, Gorgonzola, Feta, Parmesan und Cheddar haben jeweils ein eigenes Symbol. Saucen werden zum Schluss über den Belägen verteilt.

Die mitgelieferten Menübeispiele haben neutrale Geschäftsnamen und ein Abrufdatum. Sie sind keine Live-Angebote. Beleger-Kombinationen werden aus Basispreis und ausgewählten Zuschlägen berechnet; sie sind keine unveränderten Menüartikel. Alle Quellen und Grenzen stehen in [EXAMPLE_SOURCES.md](EXAMPLE_SOURCES.md).

Belagmenge, Dicke, Rand, Geschmack und Qualität werden nicht objektiv bewertet. Eigene Sterne-Bewertungen sind persönliche Eindrücke und gehen nicht in den €/dm²-Preis ein. Mindestbestellwert, Rabatte und gemischte Warenkörbe sind nicht enthalten. Die Watch hat einen eigenständigen Schnellvergleich ohne privaten Sync; beim Beleger wird dort der vollständige Preis einschließlich Zutaten eingetragen.

### Öffentliche Preise (Apple-Apps)

**Daten & Hilfe → Öffentliche Preise** auf iPhone/iPad und Mac, bzw. **Öffentlicher Katalog** auf der Watch. Der getrennte Katalog liest eine Textdatei von GitHub und zeigt offline die letzte gültige Kopie. Preise aus zeitlich begrenzten Angeboten werden nach Ablauf ausgeblendet. Auf iPhone/iPad und Mac kannst du einen öffentlichen Vorschlag gezielt als JSON exportieren und ihn selbst auf GitHub einreichen – über **Preis vorschlagen** oben in der Hauptansicht oder über **Daten & Hilfe → Öffentlichen Preisvorschlag exportieren**. Die Liste lässt sich nach **Preis pro dm²**, **Ort** oder **Pizza** sortieren; die freie Suche (z. B. „Berlin Funghi“) bleibt erhalten. Optional sucht eine **PLZ-Suche** nach exakter Postleitzahl oder im eingestellten Umkreis. Dafür sind die GeoNames-Postleitzahlen Deutschlands (`CC BY 4.0`) als Ressource `Sources/PizzaCore/Resources/postal-codes-de.json` gebündelt; die Umkreissuche nutzt die PLZ-Zentren (Haversine) und Ortsnamen, ohne Koordinaten zu schätzen. [Katalog und Redaktionsregeln](catalog/README.md).

Der Beleger bietet **71 Rezeptideen**. Die Rezeptauswahl übernimmt nur Zutaten; Grundpreis und Aufpreise bleiben getrennte Eingaben. Die Sortenauswahl im Editor verwendet dieselbe gebündelte Vorlagenliste (über 60 Beleger-Vorschläge plus Standardsorten), alphabetisch sortiert, mit Name und Zutaten; die Suche findet Name und Zutat. Das Lupensymbol öffnet denselben Vorlagenpicker.

Katalog, Direktvergleich und Hilfe sind normale SwiftUI-Navigationsziele mit System-Zurück. Auf iOS kommt die systemeigene Randgeste als zusätzlicher Rückweg hinzu. Im Direktvergleich bleibt „Zur Übersicht“ sichtbar; in Daten & Hilfe und der Rechnung gibt es weiterhin „Fertig“. Der Angebotseditor bleibt ein modales Formular und schützt ungespeicherte Eingaben vor versehentlichem Schließen. Die Watch gliedert den Schnellvergleich in Ergebnis, Pizzen und Katalog; ihre Eingaben bleiben lokal.

## 💡 Wie die Idee entstanden ist

An meiner Berufsschule haben wir damals oft Pizza gegessen. Ich wollte wissen, welche Größe sich bei welchem Laden am meisten lohnt. 2018/2019 habe ich dafür ein simples Programm in Java geschrieben. 2019 wurde daraus eine Android-App für mich selbst.

Etwa 2021 funktionierte die App nach Änderungen rund um Android Studio ohne zusätzliche Überarbeitung nicht mehr. Die Zeit dafür habe ich damals nicht mehr reingesteckt. Bei Pizzabestellungen kam deshalb wieder der Taschenrechner zum Einsatz. Das dauerte aber jedes Mal zu lange. Bei einer weiteren Bestellung war klar: Ich brauche wieder eine App dafür.

So bekommt Pizza² einen neuen Anlauf für Apple-Geräte und das Web.

## 📱 Plattformen und Targets

| Plattform | Xcode-Scheme | Abgedeckt |
| --- | --- | --- |
| iPhone | `Pizza2-iOS` | alle Funktionen |
| iPad | `Pizza2-iOS` (dasselbe Target) | alle Funktionen; Hoch- und Querformat sowie Split View. `TARGETED_DEVICE_FAMILY` ist `"1,2"`, daher entstehen iPad- und iPhone-Variante aus denselben Quellen und werden gemeinsam gebaut. |
| Mac | `Pizza2-Mac` | alle Funktionen |
| Apple Watch | `Pizza2-Watch` | eigenständiger Schnellvergleich mit eigenem Speicherstand |
| Web | `tools/build-web.mjs` / Pages | Browser-Rechner, ohne Installation |

Ein iPad ist kein eigenes Xcode-Scheme: Es gibt nur `Pizza2-iOS` für iPhone und iPad. Alle Features (Sterne-Bewertung, Laden-/Gesamtbewertung, Editor mit über 60 Sorten samt Lupe, Beleger-Info, Titelfix) liegen in gemeinsamen Quellen und gelten damit auch auf dem iPad. Für das iPad-Querformat ist die Aktionsleiste noch in Arbeit (eigener Branch); ein eigener iPad-Simulator- bzw. Gerätetest steht aus (siehe [BUILD_STATUS.md](BUILD_STATUS.md)).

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

Die Apple-Apps speichern lokal auf dem jeweiligen Gerät, die Web-Version im lokalen Browserspeicher. Es gibt keine automatische Synchronisierung. Unter **Daten & Hilfe** lässt sich eine JSON-Sicherung exportieren und auf einem anderen Gerät importieren. Vorhandene Angebote, Favoriten und Bewertungen werden beim Zusammenführen nicht überschrieben. Die Beispieldaten haben eigene Beispielbewertungen, eigene Bewertungen bleiben beim Aktualisieren der Beispiele erhalten.

Sichere wichtige Listen zusätzlich als Datei. Das Löschen von Browserdaten, ein privates Browserfenster oder Geräteverlust können lokale Daten entfernen. Beschädigte Angebotsdateien werden nicht still durch eine leere Liste ersetzt.

- [Installation und Gerätesignierung](INSTALLATION.md)
- [Testergebnisse und offene Prüfungen](BUILD_STATUS.md)
- [Beispielquellen](EXAMPLE_SOURCES.md)
- [Änderungen](CHANGELOG.md)
- [Logo und Illustrationen](Branding/README.md)
- [Lizenz](LICENSE) – alle Rechte beim Urheber; kommerzielle Nutzung nur mit seiner Erlaubnis, Weitergabe nur mit Namensnennung

Das Repository heißt technisch `Pizza2`, die App **Pizza²**.

## 📱 Direkte Aktionen, responsive Navigation und Liquid Glass

In der nativen SwiftUI-App sind die beiden vorhandenen Angebotsfunktionen jetzt direkt in der globalen Bedienleiste sichtbar und mit einem Tipp auswählbar: **Angebot hinzufügen** bleibt als gefüllte Tomaten-Hauptaktion visuell führend, **Beleger zusammenstellen** ist eine klare Sekundäraktion und **Daten & Hilfe** bleibt erhalten. Das bisherige Zwischenmenü entfällt; Labels, Ziele, Editor-Zustände, `⌘N` und die bisherigen Accessibility-IDs bleiben erhalten (`addOffer`; neu `assembleBuilder`; weiterhin `dataHelp`). Es wurden keine Tabs oder zusätzlichen Hauptbereiche eingeführt. Das Web behält seine bestehende Aktionsanordnung und Gewichtung.

Die Aktionsleiste ist genau einmal vorhanden und wechselt ihre Position: **unten** auf schmalen oder zu kurzen Flächen (z. B. 320 × 640, 390 × 844, 768 × 339), **rechts** auf breiten, niedrigen Flächen (768 × 500, 768 × 340) sowie bei zwei nutzbaren Segmenten (Inhalt links, Navigation rechts, Scharnier frei). Die native Aktionsleiste passt sich zusätzlich ohne Abhängigkeit von Liquid Glass an:

- Standardbreite ab 680 pt: alle drei Aktionen mit vollständigen Labels nebeneinander; `ViewThatFits` fällt bei tatsächlich zu breitem Text auf die zweizeilige Anordnung zurück.
- Schmale untere Leiste: „Angebot hinzufügen“ über die volle Breite, darunter „Beleger zusammenstellen“ neben einem 48-pt-Hilfssymbol. Beide Angebotsaktionen bleiben direkt sichtbar.
- Sehr große Dynamic-Type-Stufen: auf ausreichend hohen Flächen drei vollständig beschriftete Aktionen untereinander, auf niedrigen Flächen die kompakte zweizeilige Anordnung; in der rechten Leiste bleiben die Aktionen scrollbar. Keine der beiden Angebotsaktionen wird durch ein Menü ersetzt.
- Alle Aktionen haben mindestens 44 pt Touchfläche (die Angebotsaktionen 48 bis 60 pt), zugängliche Labels/Hinweise/Werte, sichtbaren Fokus und `⌘N` für „Angebot hinzufügen“. Die untere Aktionsreihe hält 16 pt Abstand zur Safe-Area-Kante, damit die abgerundeten iPhone-Ecken die Schaltflächen nicht anschneiden; der Abstand zwischen Aktionen bleibt einheitlich 8 pt.

Der Inhaltsbereich bleibt als stabiler SwiftUI-Teilbaum in einem `ZStack` erhalten; nur sichere Einfügungen und die optionale rechte Leiste wechseln. Auswahl, Filter, Fokus, offene Sheets und die Scroll-View-Identität bleiben dadurch beim Wechsel zwischen unterer Leiste, rechter Leiste und Segmenten erhalten. Die Segmente werden exakt in `contentRegion` und `railRegion` positioniert, statt über das Scharnier zu laufen.

Die Schwellen stehen zentral in `web/layout.mjs` (`LAYOUT_RULES`) und `Sources/PizzaCore/PizzaLayout.swift` (`PizzaLayoutRules`) und werden in `web/style.css` über `html[data-layout]` gespiegelt: Inhaltsmindestbreite 520 px (plus 2 × 24 px Innenabstand), Leistenbreite 168 px, Abstand 20 px, Leistenmindesthöhe 340 px. Die reine Mindestbreite aus diesen Werten ist 756 px; wirksam ist wegen `wideMinWidth` jedoch **768 px**: 767 × 500 fällt nach unten, 768 × 500 nutzt die rechte Leiste; 768 × 339 bleibt unten, 768 × 340 nutzt die Leiste. Segmentdaten werden nur optional gelesen (`window.viewportSegments` oder `window.getWindowSegments()`); ohne sie gilt die Einzelfläche. Getestet ist das in `web/tests/layout.test.mjs`, `Tests/PizzaCoreTests/PizzaLayoutTests.swift` und den neuen Aktionsleisten-Tests.

### Liquid Glass und Fallback

Unter iOS 26 und macOS 26 verwendet die Apple-App ausschließlich die nativen Liquid-Glass-APIs: `GlassEffectContainer` für die schwebenden Aktionsbuttons, `.buttonStyle(.glassProminent)` für „Angebot hinzufügen“, `.buttonStyle(.glass)` für die Sekundäraktionen und `.glassEffect(.regular.interactive(), in:)` für die schwebende Auswahl-/Vergleichsleiste. Inhaltskarten und Textflächen bleiben unverändert und erhalten keine Glasfläche; es gibt keine handgebaute Glasimitation. Bei „Transparenz reduzieren“ oder „Kontrast erhöhen“ sowie unter iOS 17 bis 25 und macOS 14/15 wird automatisch der opake Apple-Fallback aus `Surface`, `Canvas`, Rahmen und Schatten verwendet. Reduce Motion nutzt die Systemdarstellung; die App fügt keine eigenen Animationen hinzu. Die Mindestversionen bleiben iOS 17, macOS 14 und watchOS 10.

### Apple-Quellen und iPhone-Duo-Einordnung

Geprüft wurden die lokalen offiziellen Xcode-26.3-Dokumente (`SwiftUI-Implementing-Liquid-Glass-Design.md`) sowie die SwiftUI-/SwiftUICore-Interfaces des iOS-26.2-SDK. Die vom Auftrag genannten öffentlichen Apple-Seiten waren in der Ausführungsumgebung ohne Netzwerk nicht abrufbar; die Entscheidung stützt sich daher auf die lokal verfügbaren offiziellen Apple-Dokumente und die allgemeinen Apple-HIG-Grundsätze. Maßgeblich waren: [Layout](https://developer.apple.com/design/human-interface-guidelines/layout), [Buttons](https://developer.apple.com/design/human-interface-guidelines/buttons), [Menus](https://developer.apple.com/design/human-interface-guidelines/menus), [Toolbars](https://developer.apple.com/design/human-interface-guidelines/toolbars), [Materials](https://developer.apple.com/design/human-interface-guidelines/materials), [Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility), [Apple Design Resources](https://developer.apple.com/design/resources/), [Adopting Liquid Glass](https://developer.apple.com/documentation/technologyoverviews/adopting-liquid-glass) sowie die SwiftUI-Dokumentation zu [Button](https://developer.apple.com/documentation/swiftui/button), [Menu](https://developer.apple.com/documentation/swiftui/menu) und [ViewThatFits](https://developer.apple.com/documentation/swiftui/viewthatfits).

In den verfügbaren offiziellen Quellen wurde **keine spezielle Apple-Dokumentation für ein „iPhone Duo“ oder faltbare Apple-Geräte und kein offizielles Duo-Designbeispiel** gefunden. Es gibt daher auch keinen Nachweis, dass eine bestimmte Komponente auf einem solchen Gerät tatsächlich verwendet wird. „Duo“ bezeichnet hier eine Layoutanforderung; die Umsetzung beruht ausschließlich auf allgemeinen Apple-HIG-Regeln, den SwiftUI-API-Dokumenten und den vorhandenen Layoutregeln. Die native Segment-/Faltenerkennung bleibt optional über `ComparisonView(segments:)`; eine Geräte-API dafür ist nicht angebunden.

Start/Prüfung:

```sh
node --test web/tests/*.test.mjs
node tools/build-web.mjs
node tools/check-web-native.mjs          # braucht Swift (macOS oder Linux-Container)
python3 -m http.server 8765 --directory build/web --bind 127.0.0.1
# manuell: Entwicklertools/Response-Modus bei 320×640, 390×844, 844×390, 767×500, 768×500, 768×339, 768×340
# native: swift test --disable-sandbox; Xcode-Simulator/Device: Hoch-/Querformat, Split View, 320/390 pt,
# 768×340, Dynamic Type, hell/dunkel, Transparenz reduzieren, Kontrast erhöhen, Bewegung reduzieren
```

Zusätzlicher Browser-Regressionstest (optional, nicht Teil der macOS-CI): `tools/check-responsive-browser.mjs` prüft mit Playwright/Chromium und WebKit die sieben Viewports, genau eine `nav#app-actions`, keinen horizontalen Überlauf, Touch-Ziele, `aria-expanded`, Auswahl-/Scroll-Erhalt beim Layoutwechsel sowie die optionale Segment-API. Beispiel im offiziellen Playwright-Container:

```sh
docker run --rm -e PLAYWRIGHT_BROWSERS_PATH=/ms-playwright \
  -v "$PWD/build/web":/workspace/build/web:ro -v "$PWD/tools/check-responsive-browser.mjs":/check.mjs:ro \
  -w /tmp mcr.microsoft.com/playwright:v1.55.0-jammy \
  bash -lc 'mkdir -p pw && cd pw && npm init -y >/dev/null 2>&1 && npm install playwright@1.55.0 --no-audit --no-fund >/dev/null 2>&1 && cp /check.mjs ./check.mjs && WEB_ROOT=/workspace/build/web node check.mjs'
```

Linux-Swift: Das Paket baut und testet auch außerhalb von macOS (`swift:6.0`-Container; `swift run PizzaWebExport` erzeugt denselben `catalog.json`). Dafür sind bedingte `canImport`-Zweige in `PizzaLayout.swift`, `OfferStore.swift` und `WebExport/main.swift`; Apple-Plattformen nutzen weiterhin `CoreGraphics`, `Combine` und `CryptoKit`. Die SwiftPM-Tests decken auch das öffentliche Katalogformat ab; die Apple-Ziele werden separat in CI gebaut.

Grenzen: Echte Faltgeräte-Segmente hängen vom Browser/System ab und wurden hier nicht auf Hardware geprüft; ein WebKit- oder Playwright-Lauf ist kein iPhone-Test. Die native Segment-/Faltenerkennung ist weiterhin nicht an eine Geräte-API angebunden (`ComparisonView(segments:)` ist optional). Automatisiert geprüft sind Layoutentscheidungen, direkte Aktionsverträge und Touchziele; den Zustandserhalt beim Layoutwechsel sichern die stabile `mainScroll`-Identität, der zentrale `@State`-Besitz sowie die außenliegenden Sheets und der `@FocusState`. Eine interaktive Sichtprüfung von Liquid Glass, Rotation, Split View, VoiceOver und sehr großen Systemschriftstufen auf Simulator und physischem iPhone steht in dieser Umgebung aus. Sichtbare Auswahl ist nicht nur Farbe (`aria-expanded`, Unterstreichung, Rahmen; native Labels/Werte), Ziele sind mindestens 44 × 44 CSS-Pixel/px, Safe Areas und Tastatur-Abstand werden über `env(safe-area-inset-*)` und `--keyboard-inset` berücksichtigt.
