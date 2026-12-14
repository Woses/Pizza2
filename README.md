# Pizza²

<img src="Branding/Pizza2-Logo-transparent.png" width="160" alt="Pizza², eine in acht Stücke geschnittene Pizza mit hochgestellter Zwei">

**Mehr Pizza fürs Geld.** Ein nativer Flächenpreisvergleich für iPhone, iPad, Apple Watch und Mac, geschrieben in Swift und SwiftUI.

Vergleiche Pizzagrößen, Sorten und Geschäfte anhand von **Euro pro Quadratdezimeter (€/dm²)**. Eine günstige kleine Pizza ist nicht automatisch das beste Angebot.

## Wie die Idee entstanden ist

An meiner Berufsschule haben wir damals oft Pizza gegessen. Dabei wollte ich wissen, welche Größe sich bei welchem Laden eigentlich am meisten lohnt. 2018/2019 habe ich dafür ein simples Programm in Java geschrieben. 2019 wurde daraus eine Android-App, die ich für mich selbst entwickelt habe.

Etwa 2021 führten Änderungen rund um Android Studio dazu, dass die App ohne zusätzliche Überarbeitung nicht mehr wie gewohnt funktionierte. Die Zeit dafür habe ich damals nicht mehr reingesteckt. Seitdem kam bei Pizzabestellungen immer wieder der Taschenrechner zum Einsatz. Das ging zwar, dauerte aber jedes Mal wieder zu lange.

Bei einer weiteren Pizzabestellung kam schließlich der Gedanke: Ich brauche wieder eine App dafür. So bekommt **Pizza²** jetzt einen neuen Anlauf für iPhone, Apple Watch und Mac.

## Version 1.0

- Runde Pizzen mit 24, 26, 28, 29, 30, 32, 34, 36, 40, 45 und 48 cm als Voreinstellung, frei eingebbare Durchmesser.
- Rechteckige Bleche mit 33 × 46 oder 40 × 60 cm als Voreinstellung und frei eingebbaren Maßen.
- 15 auswählbare Pizzasorten, darunter Margherita, Salami, Prosciutto, Funghi, Tonno, Hawaii und Quattro Formaggi sowie Hähnchen mit Brokkoli und Sauce Hollandaise. Eigene Sorten und Geschäfte bleiben möglich.
- Angebote hinzufügen, bearbeiten, entfernen und nach Sorte oder Geschäft filtern.
- Sortierung nach ungerundetem Flächenpreis, Gesamtpreis oder größter Fläche. Die Empfehlung bleibt immer der günstigste Flächenpreis in der Auswahl.
- Centgenaue Eingabe mit deutschem Komma oder Dezimalpunkt.
- Lokale, atomare Speicherung als JSON, ohne Anmeldung, Werbung oder Tracking.
- Suche nach Sorte oder Geschäft, Favoriten mit Stern und einklappbare Filter für eigene Angebote oder Beispiele.
- Zwei Angebote direkt vergleichen, mit 1 bis 100 Pizzen je Bestellung und einmaligen Lieferkosten. Größenumrisse verwenden denselben Maßstab; ein Ergebnis lässt sich als Text teilen.
- JSON-Sicherungen mit Importvorschau, Prüfung von Format und Werten, Erkennung doppelter Angebote und Schutz vorhandener Einträge.
- Rückgängig für Löschen, Beispiel-Aktualisierung und Import. Zusätzlich bleibt vor dem Speichern der vorherige gültige Datenstand erhalten.
- Wiederherstellung aus dem vorherigen Stand oder einer exportierten Sicherung, wobei die bisherige Datei separat erhalten bleibt.
- Optionaler maximaler Gesamtpreis: Es werden nur Angebote bis zu diesem Betrag verglichen.
- „Als Vorlage verwenden“ übernimmt Sorte, Größe und Preis in ein neues eigenes Angebot. Den tatsächlichen Geschäftsnamen trägst du selbst ein.
- Eingabe in drei Schritten mit sofortigem Flächenpreis, auch bevor ein Geschäft eingegeben wurde.
- Kontrastreiches Design mit System-, Hell- oder Dunkel-Einstellung sowie 15 symbolische Sortenillustrationen im Stil des Logos.
- 51 optionale Preisbeispiele aus sechs öffentlichen Speisekarten, mit neutralen Geschäftsnamen und Abrufdatum. Quellen: [EXAMPLE_SOURCES.md](EXAMPLE_SOURCES.md).
- Eigenständiger Watch-Schnellvergleich für zwei Pizzen mit Rundgrößen von 10 bis 100 cm oder einem 40 × 60 cm großen Blech, mit centgenau einstellbaren Preisen, Stückzahlen und einmaligen Lieferkosten.

Die Watch arbeitet unabhängig. Die Angebotsliste wird **noch nicht zwischen iPhone, Watch und Mac synchronisiert**. Auf iPhone und Mac werden die Angebote jeweils auf dem eigenen Gerät gespeichert. Auf der Watch werden die beiden Rechenwerte lokal gespeichert.

## Mathematik

Maße werden in Zentimetern eingegeben. **1 dm² = 100 cm².**

```text
Runde Pizza:   A = π × (Durchmesser / 2)² / 100
Blech:         A = Breite × Länge / 100
Flächenpreis:  Preis in Euro / A
```

30 cm Durchmesser ergeben etwa 7,0686 dm². Bei 9 € kostet die Pizza etwa **1,27 €/dm²**. Ein Blech mit 40 × 60 cm hat **24 dm²**.

Die Anzeige rundet auf zwei Nachkommastellen, die Rangfolge verwendet ungerundete Werte. Bei gleichem Flächenpreis wird zuerst der kleinere Gesamtpreis einsortiert. Belag, Dicke, Rand und Geschmack werden nicht bewertet. Die Angebotsliste verwendet den Pizza-Einzelpreis; im Direktvergleich kannst du Lieferkosten ergänzen. Für vergleichbare Angebote am besten dieselbe Sorte auswählen.

## In Xcode öffnen

1. `Pizza2.xcodeproj` öffnen.
2. Scheme `Pizza2-iOS`, `Pizza2-Mac` oder `Pizza2-Watch` auswählen.
3. Für echte iPhones und Watches unter **Signing & Capabilities** dein Apple-Entwicklerteam einstellen. Bei Bedarf die Bundle-IDs gemeinsam auf eine eigene eindeutige Kennung ändern; die Watch-Companion-ID muss zur iOS-App passen.
4. Zielgerät oder Simulator auswählen und starten.

Entwicklungsumgebung: Xcode 26.3. Die Apps benötigen iOS 17+, watchOS 10+ beziehungsweise macOS 14+. Mac unterstützt Intel und Apple Silicon. Die App ist ein neues Apple-Projekt auf Basis der früheren Android-Idee, keine Übernahme eines vorhandenen Android-Quellcodes.

Das eingecheckte Xcode-Projekt kann ohne XcodeGen geöffnet werden. Nach Änderungen an `project.yml` lässt es sich mit [XcodeGen](https://github.com/yonaskolb/XcodeGen) neu erzeugen:

```sh
xcodegen generate
```

Das transparente Logo und die deckende iPhone-/Watch-Variante liegen in [Branding](Branding/README.md). Die Pizza ist in acht Stücke geschnitten. Das Exportscript erzeugt daraus die nötigen Icon-Größen ohne zusätzliche Grafikprogramme:

```sh
swift tools/GenerateIcon.swift
```

## Tests und Builds

Der unabhängige Swift-Package-Kern testet Flächen, Einheitenumrechnung, Preisvalidierung, Rangfolge und Speicherung.
Die Ergebnisse der Prüfungen stehen in [BUILD_STATUS.md](BUILD_STATUS.md).

```sh
swift test
xcodebuild -project Pizza2.xcodeproj -scheme Pizza2-Mac -destination 'platform=macOS' CODE_SIGNING_ALLOWED=NO build
xcodebuild -project Pizza2.xcodeproj -scheme Pizza2-iOS -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO build
xcodebuild -project Pizza2.xcodeproj -scheme Pizza2-Watch -destination 'generic/platform=watchOS' CODE_SIGNING_ALLOWED=NO build
```

Wenn `xcode-select` auf die separaten Command Line Tools zeigt, vorher `export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer` setzen. Die Buildbefehle ohne Signierung erzeugen keine auf echten iPhones oder Watches installierbaren Versionen. Dafür ist die eigene Signierung erforderlich.

Falls Xcode fehlende Plattformen meldet, unter **Xcode → Settings → Components** die zum SDK passenden iOS- und watchOS-Pakete installieren. Das Icon-Werkzeug benötigt auch bei einem generischen Geräte-Build nutzbare Simulatorpakete. Geprüft wurde mit iOS 26.2 und watchOS 26.2.

## Daten

iPhone und Mac speichern `Pizza2/offers.json` im jeweiligen Application-Support-Verzeichnis innerhalb ihres App-Containers. Fehlerhafte vorhandene Dateien werden nicht mit einer leeren Liste überschrieben. Benutzerdaten und Signierdateien gehören nicht ins Git-Repository.

Beim Laden oder Aktualisieren der Beispiele bleiben eigene Angebote erhalten. Bereits vorhandene Beispiele werden nur auf ausdrücklichen Klick ersetzt. Werden recherchierte Beispielpreise bearbeitet, entfällt ihre Kennzeichnung als unveränderter Quellenwert.

## GitHub-Releases

Der [Release-Workflow](.github/workflows/release.yml) testet und baut alle drei Plattformen mit Xcode 26.3. Ein gepushter Versions-Tag startet den Ablauf:

```sh
git tag v0.1.0
git push origin v0.1.0
```

Tags wie `v0.1.0-beta.1` werden als Vorabversion veröffentlicht. Alternativ lässt sich der Workflow über **Actions → Build and release → Run workflow** mit einem bereits vorhandenen Versions-Tag starten. Veröffentlichung erfolgt erst, wenn Tests, Builds und Verpackung erfolgreich waren. Bereits veröffentlichte Releases werden nicht überschrieben; ein nach einem Fehler übrig gebliebener Entwurf kann erneut befüllt werden.

Die Release enthält ein **DMG mit fertiger Pizza².app und Programme-Verknüpfung**, dieselbe universelle Mac-App als ZIP, unsignierte Xcode-Archive für iPhone und Watch sowie SHA-256-Prüfsummen. Die Mac-App ist lokal signiert, aber nicht notarisiert. iPhone- und Watch-Archive sind Entwicklerartefakte und benötigen für echte Geräte deine eigene Signierung. Es gibt keine automatische Veröffentlichung im App Store und keine kostenpflichtige Voraussetzung für die Nutzung am eigenen Mac.

Das DMG öffnet ein gestaltetes Finder-Fenster mit großen Symbolen, einem Pfeil zum Programme-Ordner und den wichtigsten Installationshinweisen. Hintergrund und Fensterlayout werden im Workflow reproduzierbar erzeugt. Eine Layout-Prüfung verändert keine globalen Finder- oder Sicherheitseinstellungen.

**[Installation und kostenlose Gerätesignierung](INSTALLATION.md)** erklärt den Mac-Installer, den ersten Start sowie Xcodes kostenloses Personal Team für eigene iPhones und Watches. Für diesen kostenlosen Weg werden keine Apple-Account-Zugangsdaten auf GitHub hinterlegt.

Für lokale Release-Builds:

```sh
python3.13 -m venv build/dmg-venv
build/dmg-venv/bin/python -m pip install --require-hashes -r tools/dmg-requirements.txt
PIZZA_DMG_PYTHON="$PWD/build/dmg-venv/bin/python" DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer bash tools/build-release.sh 0.1.0
```

Die DMG-Gestaltung benötigt Python 3.11 oder neuer; das Beispiel verwendet 3.13. Der GitHub-Workflow richtet die isolierte Umgebung selbst ein. Die `.DS_Store`-Layoutdatei wird ausschließlich im erzeugten DMG geschrieben und gehört nicht ins Repository.

## Verteilung und Grenzen

Die Mac-App wird als fertige, lokal signierte App verteilt. Die kostenlose Verteilung bleibt ohne Developer-ID-Notarisierung. iOS- und Watch-Downloads sind unsignierte Entwicklerarchive für die eigene Xcode-Signierung, keine App-Store-Pakete. Echte Geräte und eine vollständige VoiceOver-Prüfung sind weiterhin gesondert zu prüfen. Aktuelle Testergebnisse und offene Freigabepunkte stehen in [BUILD_STATUS.md](BUILD_STATUS.md).

Weitere mögliche Ausbauschritte sind WatchConnectivity und iCloud-Synchronisierung. Sie sind nicht Teil dieser lokalen Version.

Das Repository verwendet den technischen Namen `Pizza2`, die App den Anzeigenamen **Pizza²**.

Bei bereits gespeicherten Beispielen lädt „Beispielangebote aktualisieren“ die zusätzlichen Hähnchen-Angebote. Eigene Angebote und vorhandene Favoriten bleiben dabei erhalten. Neue Hähnchen-Beispiele sind anfangs als Favorit markiert, der Stern lässt sich jederzeit ändern.

## Sicherungen und Direktvergleich

Unter **Daten & Hilfe** exportierst du eine JSON-Datei mit den Angeboten und Favoriten. Auf einem anderen Mac oder iPhone wählst du **Sicherung importieren**. Die Vorschau nennt neue Angebote, bereits vorhandene Einträge und Konflikte. Vorhandene Angebote und Favoriten werden beim Zusammenführen nicht überschrieben; abweichende Einträge mit derselben Kennung bleiben bestehen. Auch ältere `offers.json`-Listen können importiert werden. Dateien dürfen höchstens 5 MB und 5.000 Angebote enthalten.

Die automatische Datei `offers.previous.json` liegt neben der Hauptdatei im App-Container und enthält den letzten gültigen Stand vor einer Änderung. Wiederherstellungen sichern die bisherige Hauptdatei zuerst unter einer eigenen `offers.recovery-UUID.json`. Bei beschädigten Hauptdaten bleibt das Bearbeiten gesperrt, bis du einen gültigen Stand wiederherstellst. Eine lokale Vorsicherung ersetzt kein exportiertes Backup gegen Geräteverlust. Rückgängig ist eine einzelne Listenänderung innerhalb der laufenden Sitzung; ein späteres Speichern setzt diese Möglichkeit zurück.

Für einen Direktvergleich markierst du zwei Karten, auch über verschiedene Suchergebnisse hinweg. Die Leiste unten öffnet den Vergleich. Die Formel lautet `(Stückzahl × Einzelpreis + einmalige Lieferkosten) ÷ (Stückzahl × Fläche)`. Die Prozentangabe vergleicht den Preis je dm². Die Umrisse zeigen jeweils eine Pizza im gemeinsamen Maßstab, auch wenn du mehrere Stück bestellst. Mindestbestellwert, Rabatte und gemischte Warenkörbe sind nicht enthalten.
