# Verifikation für Version 1.5.2

Stand: 27. Dezember 2026. Alle Targets teilen `MARKETING_VERSION 1.5.2` und `CURRENT_PROJECT_VERSION 1.5.2` (`project.yml`, `Pizza2.xcodeproj/project.pbxproj`); der Release-Workflow setzt die Buildnummer zusätzlich über `PIZZA_BUILD_NUMBER` bzw. standardmäßig gleich der Version.

## Prüfungen für 1.5.2 (Linux)

| Prüfung | Ergebnis |
| --- | --- |
| Swift-Paket | `swift test --disable-sandbox` im Container `swift:6.0`: **94 Tests, 0 Fehler** |
| Web | `node --test web/tests/*.test.mjs`: **56 Tests, 0 Fehler**; `node tools/build-web.mjs` baut `build/web` mit beiden Katalogen (Offline-Cache erzeugt) |
| Katalog v2 | `catalog/pizza-prices-v2.txt`: **10.393 Einträge aus 56 Städten**, 230 Quellen, **1.739.098 Bytes** (Limit 2.000.000); Schema `schemaVersion: 2` |
| Katalog v1 | `catalog/pizza-prices.txt` unverändert eingefroren: 2.873 Einträge aus 21 Städten, 1.400.773 Bytes, Schema 1 (Kompatibilität für 1.5.1-Apps) |
| Apple-Builds | auf dem Mac (`xcodebuild`, Xcode 26.3, `CODE_SIGNING_ALLOWED=NO`): `Pizza2-Mac`, `Pizza2-Watch`, `Pizza2-iOS` je **BUILD SUCCEEDED** (27.12.2026) |
| Version | Alle Targets `MARKETING_VERSION 1.5.2`, `CURRENT_PROJECT_VERSION 1.5.2`; im Release-Bundle `Pizza².app` `CFBundleShortVersionString`/`CFBundleVersion` = 1.5.2 |
| Release | Tag `v1.5.2` (annotiert) auf `ebb1a6e`; GitHub-Release [Pizza² v1.5.2](https://github.com/Woses/Pizza2/releases/tag/v1.5.2) mit iOS-/watchOS-Archiv, macOS-DMG, macOS-ZIP, `SHA256SUMS.txt`; alle Prüfsummen stimmen mit den GitHub-Asset-Digests überein |
| GitHub Pages | `Tests and build checks` und `Publish Pizza² web app` für `ebb1a6e` grün; `…/catalog/pizza-prices-v2.txt` HTTP 200 (10.393/56, Schema 2), `…/catalog/pizza-prices.txt` HTTP 200 (2.873/21, Schema 1), identisch mit `build/web/catalog/` |
| iPhone-1.5.2 | IPA aus `main` @ `7a4e642` (Release, arm64, unsigniert): `Pizza2-iPhone-1.5.2-unsigned.ipa` (34.825.191 B, SHA-256 `78a5e5bb3c1daf757f7d2c746ab802230e178e55fc4471cb7e18f14b74161ee6`), `CFBundleShortVersionString`/`CFBundleVersion` = 1.5.2. Per Sideloadly (Account `wosesfeld@gmail.com`, Team `N8XQ7SQLYJ`; freier Account entfernt Watch-App) auf `Pyrrhon of Elis` (`iPhone19,4`, iOS 27.3, UDID `00008160-000C31DA3CD0000A`) installiert: Protokoll `InstallComplete`/`Done.`, DB-ID 7, Bundle `de.woses.pizza2.N8XQ7SQLYJ`, `last_error` leer, `failures_count` 0. IPA dauerhaft unter `~/Downloads/Pizza2-iPhone-1.5.2-unsigned.ipa`. Start auf dem Gerät nicht per `devicectl` prüfbar (DDI `0xE800010F`, Xcode 26.3 ohne iOS-27-SDK); Sichtprüfung am iPhone offen |
| Offen | Physische Gerätetests (iPhone-Touch/Overscroll, iPad quer, Watch), iPhone-Duo-Installation (Intel-Mac, Xcode 26.3; iOS 27/Xcode 27.1 fehlen) |

# Verifikation für Version 1.5.1

Stand: 27. Dezember 2026. Alle Targets teilen `MARKETING_VERSION 1.5.1` und `CURRENT_PROJECT_VERSION 1.5.1` (`project.yml`, `Pizza2.xcodeproj/project.pbxproj`); der Release-Workflow setzt die Buildnummer zusätzlich über `PIZZA_BUILD_NUMBER` bzw. standardmäßig gleich der Version.

## Prüfungen für 1.5.1 (Linux)

| Prüfung | Ergebnis |
| --- | --- |
| Swift-Paket | `swift test --disable-sandbox` im Container `swift:6.0`: **90 Tests, 0 Fehler** |
| Web | `node --test web/tests/*.test.mjs`: **56 Tests, 0 Fehler**; `node tools/build-web.mjs` baut `build/web` mit Katalog (Offline-Cache erzeugt) |
| Katalog | `catalog/pizza-prices.txt`: **2.873 Einträge aus 21 Städten**, 1.400.773 Bytes (Limit 2.000.000) |
| Apple-Builds | auf dem Mac (`xcodebuild`, Xcode 26.3): Mac, Watch und iOS/iPadOS **BUILD SUCCEEDED**, jeweils `CFBundleShortVersionString`/`CFBundleVersion` = `1.5.1` |
| Version | Alle Targets `MARKETING_VERSION 1.5.1`, `CURRENT_PROJECT_VERSION 1.5.1` |
| Release | Tag `v1.5.1` gesetzt; CI `Tests and build checks` und `Build and release` grün; Release `Pizza² v1.5.1` mit DMG, macOS-ZIP, iOS- und watchOS-Archiv, `SHA256SUMS.txt` veröffentlicht; Pages liefert den Katalog mit 2.873 Einträgen (HTTP 200) |
| Simulator | iOS-Simulator-Build (`Debug-iphonesimulator`) erfolgreich; iPhone-Simulator startet die App (`de.woses.pizza2`, PID 59972), Screenshot `/tmp/p2-iphone.png` |
| Offen | Physische Gerätetests (iPhone-Touch/Overscroll, iPad quer, Watch), iPhone-Duo-Installation (Intel-Mac, Xcode 26.3; iOS 27/Xcode 27.1 fehlen) |

# Verifikation für Version 1.5.0

Stand: 27. Dezember 2026, Xcode 26.3 / macOS, Linux-Container `swift:6.0`.

## Arbeitsstand nach 1.5.0

| Prüfung | Ergebnis |
| --- | --- |
| Swift-Paket | `swift test --disable-sandbox`: **86 Tests, 0 Fehler** (Sterne-Bewertung, Laden-/Gesamtdurchschnitt, 60+ Sorten, Beleger-Vorlagen, Layout) |
| Web | `node --test web/tests/*.test.mjs`: **56 Tests, 0 Fehler**; Pages-URL `https://woses.github.io/Pizza2/` geprüft (200, enthält `rating-overview` und Bewertungslogik) |
| iOS/iPadOS | `Pizza2-iOS` baut für iPhone **und iPad** (`TARGETED_DEVICE_FAMILY: "1,2"`); CI-Build grün; kein eigener iPad-Simulator-/Gerätetest |
| Mac | CI-Build (`Pizza2-Mac`, generic/platform=macOS) grün |
| Apple Watch | Watch-App nachgezogen (Sterne-Bewertung, Beleger-Vorschläge); Build in PR #6. Ein watchOS-Simulatorlauf auf dem Mac steht aus |
| Version | Alle Targets `MARKETING_VERSION 1.5.0`, `CURRENT_PROJECT_VERSION 8` |
| Offen | Aktionsleiste am unteren Rand im iPad-Querformat (`feature/qol-actionbar`), Watch-CI/PR #6, iPad-Test, Geräte-Touch-Test |

Der Titelfix beim Pull-to-Refresh und die iOS/iPadOS-Aktionsleiste sind in eigenen Branches umgesetzt worden; der Titelfix ist auf `main`, der Aktionsleisten-Fix folgt separat.

# Verifikation für Version 1.4.2

Stand: 15. Dezember 2026, Xcode 26.3, macOS Sequoia auf Intel.

## Direkte Aktionen und Liquid Glass (Arbeitsstand nach 1.4.2)

Die globale Bedienleiste der nativen Apple-App zeigt „Angebot hinzufügen“ und „Beleger zusammenstellen“ direkt statt über ein Zwischenmenü. Die Aktionsleiste wählt ihre Anordnung unabhängig von Liquid Glass anhand von Breite, Höhe und Dynamic Type. Native Liquid-Glass-APIs werden erst unter iOS 26 beziehungsweise macOS 26 und nur ohne „Transparenz reduzieren“ oder „Kontrast erhöhen“ aktiviert; andernfalls greift der opake Fallback.

| Prüfung | Nachweis |
| --- | --- |
| Swift-Paket | `swift test --disable-sandbox`: 44 Tests, 0 Fehler; neue Tests für direkte Aktionen, Labels/IDs, 320/390 pt, 680-pt-Schwelle, Dynamic Type, 768 × 339, 768 × 340, 768 × 500, 844 × 390, Segmentwechsel und 16-pt-Unterabstand |
| macOS-SwiftUI | Typgeprüft mit Deploymentziel macOS 14.0 |
| iOS-SwiftUI | Typgeprüft und als arm64-Executable für iOS 17.0 gelinkt; SDK 26.2, `LC_BUILD_VERSION` bestätigt `minos 17.0`; Liquid-Glass-Symbole sind schwach importiert |
| Unsigned iPhone-IPA | `~/Downloads/Pizza2-iPhone-actions-glass-spacing-unsigned.ipa`, Version 1.4.2 (Build 7), arm64, Mindestversion iOS 17.0, SHA-256 `f6b30b3632d9d3069c92bf6377b9705463f2e9107e3656dd45992a16222a85fb`; der vorherige Stand bleibt als `Pizza2-iPhone-direct-actions-glass-unsigned.ipa` erhalten |
| Quellenlage | Lokale offizielle Xcode-26.3-Liquid-Glass-Anleitung und iOS-26.2-SDK-Interfaces geprüft; öffentliche Apple-Seiten ohne Netzwerk nicht abrufbar; keine spezielle Apple-„iPhone Duo“-/Foldable-Doku gefunden |

Nicht in dieser Umgebung ausführbar: Xcode-Simulator, physisches iPhone, CoreSimulator-VoiceOver-Lauf und visuelle Prüfung der nativen Liquid-Glass-Darstellung. Die direkte Auswahl, die Layoutwechsel, der Zustandserhalt der SwiftUI-Struktur und die Touchziele sind daher noch interaktiv auf Simulator/Gerät gegenzuprüfen; ein Versuch mit `ImageRenderer` auf dem Host konnte Asset-/Symbolauflösung außerhalb einer vollständigen App-Sitzung nicht abbilden und wurde nicht als visueller Nachweis gewertet.

## Navigationskorrektur nach 1.4.2

Rückweg im Direktvergleich direkt an den Präsentationszustand der Angebotsübersicht angebunden. Ein feststehender Button bleibt beim Scrollen sichtbar; Escape schließt den Vergleich auf dem Mac. Auch bei inzwischen entfernten Vergleichsangeboten gibt es einen Rückweg. Der Browser zeigt beschriftete Schließen-Buttons und eine für schmale Displays umbrechende Kopfzeile.

iPhone-Simulator-Build, Universal-Mac-Build, Web-Syntaxprüfung und statischer Web-Build erfolgreich. Der Rückweg wurde anschließend interaktiv im iPhone-16e-Simulator geprüft: zwei Angebote ausgewählt, Direktvergleich geöffnet, „Zur Übersicht“ betätigt und beide ausgewählten Angebote unverändert in der Hauptansicht bestätigt. Eine erneute interaktive Escape-Prüfung auf dem Mac steht noch aus.

## Saubere Zutatenkonturen nach 1.4.2

Acht bisherige Bitmap-Ausschnitte durch eigenständige Vektormotive ersetzt. Alle acht wurden mit dem tatsächlichen SwiftUI-Renderer groß und in 30-Punkt-Listengröße auf dunklem und pizzagelbem Hintergrund geprüft. Die gemeinsamen Formen sind über den Katalog auch im Web verfügbar. Die vorhandenen Pfad- und Abdeckungstests prüfen die ergänzten Motive mit.

## Neu geprüft für 1.4.2

| Prüfung | Nachweis |
| --- | --- |
| Swift-Paket | 35 Tests, 0 Fehler; vollständige Zutatenabdeckung, unterschiedliche Käsemotive und gültige Vektorpfade geprüft |
| Web-Rechnung und Speicherung | 24 Node-Tests, 0 Fehler; Zutatenabdeckung, transparente Aussparungen und eindeutige SVG-Verläufe geprüft |
| iPhone-App mit eingebetteter Watch-App | Simulator-Build erfolgreich |
| Native Mac-App | Release-Build für Intel und Apple Silicon erfolgreich, lokale Signatur geprüft |
| Zutatensymbole | 29 neue Motive mit dem tatsächlichen SwiftUI-Renderer in großer und kleiner Darstellung geprüft, Paprikamitte auf vier Hintergründen transparent |
| Mac-Installer | Dekorierter Hintergrund in einfacher und Retina-Auflösung erzeugt; Test-DMG schreibgeschützt eingehängt, Hintergrund, Applications-Link, Symbolpositionen und App-Signatur geprüft, DMG-Prüfsumme gültig |
| README | Alle sechs lokalen Bildreferenzen geprüft; eigenständige SVG-Zutatenleiste mit zwölf Motiven und gültigen Farbverläufen |

Die neuen Motive wurden als gerenderte Vorschaugrafik geprüft. Eine erneute interaktive Sichtprüfung der gesamten App mit diesen Motiven steht noch aus. Der Entwicklungsstand auf Basis von Pizza² 1.4.2 einschließlich Navigationskorrektur wurde auf dem angeschlossenen iPhone installiert, das Sideloadly-Protokoll bestätigte „InstallComplete“ und „Done“. Die danach nachgezeichneten acht Zutaten sind auf dem physischen iPhone noch nicht installiert. Die Veröffentlichungspakete für 1.4.2 wurden vom Release-Workflow separat gebaut und geprüft.

## Weitere Prüfungen aus 1.4.1

| Prüfung | Nachweis |
| --- | --- |
| `swift test` | 33 Tests, 0 Fehler |
| iPhone-Hilfe bei Tastatureingabe | Während der Eingabe „Hawaii“ Info geöffnet, Tastatur ausgeblendet und anschließend unveränderte Eingabe und Zutatenauswahl bestätigt |
| Kompakte Web-Hilfe | Info-Symbole neben Feld- und Abschnittstiteln, separates Hilfefenster und unveränderte Formularposition in Safari geprüft |
| Erweiterter Zutatenkatalog | 47 eindeutige Einträge, alle einer Gruppe zugeordnet; sieben Saucenstile; gemeinsamer Swift-Export für App und Web geprüft |
| Zutatengruppen | Gruppen und alphabetische Reihenfolge in Safari visuell geprüft; Klassifikation einschließlich unbekannter Zutaten und Saucen automatisiert geprüft |
| Neue iPhone-Vorschau | Hawaii, Hähnchen/Brokkoli mit Saucenebene und automatische Namensauswahl visuell geprüft; zwei Zutatenspalten im Querformat bestätigt |
| Neue Web-Vorschau | Hawaii mit Ananas und Schinken sowie Hähnchen/Brokkoli mit darüber verteilter Hollandaise visuell geprüft; zwei Zutatenspalten mit Symbolen und automatischer Auswahl bestätigt |
| Web-Beleger im Safari | 28 cm, 6,90 € Basis + 1 € Brokkoli + 2 € Hähnchen = 9,90 €, 1,61 €/dm², erfolgreich gespeichert |
| Schmales Weblayout | Bei 390 CSS-Pixeln visuell geprüft, einspaltig und ohne seitlichen Inhaltsüberlauf |
| Web-Rechnung und Speicherung | 22 Node-Tests, 0 Fehler |
| Web-zu-Swift-Import | Beleger mit Basis und zwei Zutaten als JSON exportiert und vom nativen Decoder mit 990 Cent bestätigt |
| Watch-Icon | Auf Watch SE 3, 40 mm, in der App-Liste sichtbar bestätigt; Version 1.4.1.0, Build 2 |
| iPhone-Beleger | Auf iPhone 16e, iOS 26.2, Einstieg, Preisvorlage, Größenwahl und zwei Zutaten bedient; Ergebnis 9,90 € und 1,61 €/dm² visuell bestätigt |
| iPhone-Kontrast | Beschriftung der Akzentschaltflächen nach Korrektur des Alpha-Werts sichtbar geprüft |
| Native Mac-App | Lokal signierter Build erfolgreich |
| iPhone-App mit eingebetteter Watch-App | Simulator-Build erfolgreich, iOS 26.2 |
| Mac-Direktvergleich | Zwei Angebote gewählt, Stückzahl und Lieferkosten geändert, Gesamtpreis und geänderte Empfehlung geprüft |
| Mac-Sicherungsexport | JSON-Datei über den nativen Speicherdialog nach Downloads exportiert |
| Mac-Rückimport | Dieselbe Datei erkennt 51 vorhandene Angebote und erzeugt keine Duplikate |
| Mac-Import in leere Testliste | Vorschau zeigt 51 neue Angebote, Import übernimmt sie erfolgreich |
| Mac-Rückgängig | Beispiel-Liste entfernt und vollständig zurückgeholt |
| Helle und dunkle Darstellung | In der Mac-Test-App visuell geprüft |
| Mac-Installer und Gerätearchive | Release-Workflow baut Universal-Mac, iOS mit Watch und eigenständige Watch, prüft Signatur und Paket-Prüfsummen vor Veröffentlichung |

Die UI-Tests liefen in separaten Test-Apps mit eigenen Bundle-IDs und App-Containern. Bestehende Benutzerdaten der installierten App wurden nicht ersetzt.

Die Tests prüfen Flächen und Einheitenumrechnung, Sortierungen, kombinierte Filter, Cent-Eingaben, Bestellmengen und Lieferkosten, JSON-Kompatibilität, Favoriten, Beispielaktualisierung, Sicherungsformate, Größenbegrenzung, doppelte Kennungen, Importkonflikte, Rückgängig und Wiederherstellung beschädigter Hauptdaten. Bei fehlgeschlagenem Speichern bleiben der Arbeitsspeicher und die vorhandene Datei geschützt.

Die Farbpaare Ink, MutedInk und Tomato auf Canvas und Surface erreichen in beiden Darstellungen mindestens 6,35:1 nach der WCAG-sRGB-Kontrastformel. Die Beschriftung auf der Akzentfarbe verwendet eine passende helle beziehungsweise dunkle Farbe. Das ist keine vollständige Barrierefreiheitszertifizierung.

## Offene Plattformprüfungen

iPhone und Watch wurden gestartet und die aktuelle App installiert. Der Beleger-Rechenweg auf dem iPhone und das Watch-Icon wurden sichtbar geprüft. Eine vollständige Prüfung aller mobilen Bedienungswege bleibt offen. Tests auf echten iPhones und Apple Watches, eine vollständige VoiceOver-Prüfung sowie die abschließende Prüfung von sehr großen Systemschriftgrößen auf mobilen Geräten bleiben offen.

Die Mac-App wird als fertige App lokal signiert, ohne Apple-Notarisierung, verteilt. iOS- und Watch-Archive benötigen weiterhin eine eigene Gerätesignierung. Die Version ist keine App-Store-Freigabe. Daten bleiben lokal; JSON-Export und -Import ersetzen keine automatische Synchronisierung.

Alle endgültigen Archive werden unter [GitHub Actions](https://github.com/Woses/Pizza2/actions) aus dem jeweiligen Versions-Tag gebaut. Der Release-Workflow veröffentlicht nur nach erfolgreichen Tests, allen Builds und geprüften Paket-Prüfsummen. Mindestversionen: macOS 14, iOS 17 und watchOS 10.
