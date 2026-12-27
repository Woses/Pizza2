# Änderungen

## 1.5.2 – 27.12.2026

- **Katalog auf 56 Städte erweitert:** Der öffentliche Preiskatalog umfasst jetzt **10.393 Menüpreise aus 56 Städten** (230 Quellen). Damit sind alle Stadt-Bundles aus der Recherche vom 27.12.2026 eingearbeitet (z. B. Stuttgart 760, Leipzig 592, Potsdam 540, Mülheim an der Ruhr 470, Berlin 455, Köln 393 Einträge).
- **Kompaktes Schema v2:** Die Datei `catalog/pizza-prices-v2.txt` nutzt `schemaVersion: 2` mit String-/Datumstabellen und Positionszeilen (1.739.098 Bytes, unter dem 2-MB-Limit). Die App liest weiterhin Schema v1.
- **Duale Auslieferung:** `catalog/pizza-prices.txt` bleibt als eingefrorene v1-Fassung (2.873 Einträge, 21 Städte) unter der alten URL liegen, damit bereits installierte 1.5.1-Apps (streng `schemaVersion: 1`) weiter laden. Die 1.5.2-App und der Web-Build nutzen die neue v2-Datei.
- **Zutaten bis 125 Zeichen:** Der öffentliche Validator akzeptiert Zutaten bis 125 Zeichen (vorher 80), passend zur Vorgabe. Zu lange optionale Zutatenlisten werden beim Import weggelassen; der Preis bleibt erhalten.
- **Nicht übernommen:** 49 Rechteckangebote ohne `heightCM` (keine erfundene Höhe) und 5 ID-Kollisionen mit abweichendem Inhalt bleiben bewusst außen vor.

## 1.5.1 – 27.12.2026

- **Katalog erweitert:** 2.088 zusätzliche Menüpreise aus neun Städten (Darmstadt, Frankfurt am Main, Freiburg, Karlsruhe, Kassel, Mainz, Mannheim, Stuttgart, Wiesbaden) sind eingearbeitet; der Katalog umfasst damit **2.873 Einträge aus 21 Städten**. Die Datei bleibt im kompakten Ein-Zeile-pro-Eintrag-Format unter dem 2-MB-Limit der App.
- **Öffentliche Preise sortieren und per PLZ suchen:** Der öffentliche Katalog lässt sich nach **Preis pro dm²**, **Ort** oder **Pizza** sortieren. Die freie Suche (z. B. „Berlin Funghi“) bleibt erhalten. Optional filtert eine **PLZ-Suche** exakt oder im Umkreis (5–50 km) über einen gebündelten PLZ-Index Deutschlands (10.814 PLZ aus GeoNames DE, CC BY 4.0); PLZ über Bundeslandgrenzen werden zusammengeführt.
- **Preis vorschlagen oben erreichbar:** Der Einstieg für einen öffentlichen Preisvorschlag sitzt jetzt sichtbar oben in der Hauptansicht (Kopfbereich, responsiv für iPhone, iPad und Mac). Der bisherige Weg über **Daten & Hilfe** bleibt erhalten.
- **Beleger mit Info-Symbol als ein Element:** In der Aktionsleiste (unten und iPad-Rail) teilen sich „Beleger zusammenstellen“ und das Info-Symbol eine gemeinsame Fläche mit Trennlinie, sodass das Info-Symbol sichtbar zum Beleger gehört. Das Info-Symbol erklärt weiterhin, was ein Beleger ist.
- **Favorit als Herz:** Favoriten werden in App und Web mit einem Herz (♥) statt einem Stern markiert, damit sie nicht mit der Sterne-Bewertung verwechselt werden.
- **Sterne-Bewertung** für Angebote: Jede Pizza lässt sich zusätzlich zum Favoriten mit 1 bis 5 Sternen bewerten. Ein erneutes Antippen des gewählten Sterns entfernt die Bewertung wieder; Favorit und Bewertung bleiben unabhängig voneinander. Ungültige Werte (0, 6, Zwischenwerte, Text) werden abgelehnt, bestehende Angebote ohne Bewertung bleiben lesbar und gelten als „nicht bewertet“.
- **Laden- und Gesamtbewertung** als ungewichteter Durchschnitt über alle bewerteten Pizzen eines Geschäfts. Nicht bewertete Angebote zählen nicht mit. Die Anzeige nennt den Durchschnitt mit einer Nachkommastelle (z. B. 4,3 ★ · 15 Pizzen bewertet) und die Anzahl; ohne Bewertungen steht „Noch keine Bewertung“. Beispiel: 10×4★ + 5×5★ ergibt 65/15 = 4,3.
- **Beispieldaten mit Beispielbewertungen**: Die mitgelieferten Menübeispiele enthalten die neue Bewertung, damit Durchschnitt und Anzahl direkt sichtbar sind. Eigene Bewertungen und Favoriten bleiben beim Aktualisieren der Beispiele erhalten.
- **Editor-Sortenauswahl**: Die Auswahl der Pizzasorte nutzt die gebündelte Vorlagenliste (Standardsorten und über 60 Beleger-Vorschläge), nach Namen dedupliziert und alphabetisch sortiert. Jeder Eintrag zeigt Name und Zutaten; die Suche findet Name und Zutat. Ein Lupensymbol (SF Symbol) in der Zeile öffnet denselben wiederverwendeten Vorlagenpicker wie „Vorlage auswählen“; die bisherige doppelte Auswahl entfällt.
  - **Pull-to-Refresh**: „Pizza²“-Titel erscheint nicht mehr über dem Pizza-Logo, sondern nutzt die nativen SwiftUI-Mittel. Die untere Aktionsleiste auf iOS/iPadOS (auch quer) sitzt fest und bewegt sich beim Ziehen nicht mehr mit.
  - **Alle Targets auf Version 1.5.1** (Build 1.5.1): `Pizza2-iOS`, `Pizza2-Mac` und `Pizza2-Watch` teilen die Projektversion. iPhone und iPad nutzen dasselbe Target `Pizza2-iOS` (`TARGETED_DEVICE_FAMILY: "1,2"`), daher gelten alle Änderungen an den gemeinsamen SwiftUI-Quellen auch auf dem iPad.
- Bewertungen werden in JSON-Sicherungen mitgeführt und beim Zusammenführen samt Import-Deduplizierung berücksichtigt; die Web-Vorlage validiert, speichert und mittelt Bewertungen genauso wie die Apple-App.

## 1.5.0

- Die Pizzen werden anhand ihrer tatsächlich sichtbaren Bildfläche auf dieselbe Größe normiert. Im Editor sind Beleger- und Angebotsvorschau dadurch exakt gleich groß und gegenüber der ersten Angleichung noch einmal um 50 % vergrößert (210 pt in der Apple-App, 225 px im Web); Angebotskarten und Direktvergleich nutzen dieselbe Normierung.
- Die globale Bedienleiste der Apple-App zeigt „Angebot hinzufügen“ und „Beleger zusammenstellen“ jetzt direkt statt in einem Zwischenmenü. „Angebot hinzufügen“ bleibt die führende Tomatenaktion, „Beleger zusammenstellen“ eine klare Sekundäraktion; „Daten & Hilfe“ bleibt erhalten. Schmale Flächen nutzen zwei Zeilen, sehr große Dynamic-Type-Stufen drei vollständig beschriftete Zeilen, breite Flächen eine Reihe. In der rechten Leiste steht das Dock unter „Aktionen“; die Vergleichsauswahl bleibt eine schwebende Karte. Auswahl-, Fokus-, Dialog- und Scrollzustand bleiben beim Layoutwechsel erhalten. Der untere Abstand wurde auf 16 pt erhöht, damit „Beleger zusammenstellen“ und das Hilfe-/Einstellungssymbol an abgerundeten iPhone-Ecken nicht mehr angeschnitten werden.
- Native Liquid Glass unter iOS 26 und macOS 26 für die schwebenden Aktionsbuttons und die Auswahl-/Vergleichsleiste über `GlassEffectContainer`, `.buttonStyle(.glassProminent)`, `.buttonStyle(.glass)` und `.glassEffect`. Unter iOS 17 bis 25, macOS 14/15 sowie bei „Transparenz reduzieren“ oder „Kontrast erhöhen“ greift der opake Apple-Fallback. Es gibt keine Glasimitation und keine Glasflächen auf Inhaltskarten.
- Spinat, Champignons, Brokkoli, Ananas, Thunfisch, Hähnchenfilet, Zwiebeln und Schinken im bisherigen Illustrationsstil als eigenständige Vektormotive nachgezeichnet. Die Zutatenliste und Beleger-Vorschau zeigen dadurch transparente Konturen ohne gelbe Reste aus den Pizza-Ausschnitten.
- Direktvergleich mit dauerhaft sichtbarem „Zur Übersicht“-Button auf iPhone und Mac, auf dem Mac zusätzlich per Escape schließbar. Die Angebotsauswahl bleibt erhalten; das Mac-Fenster kann sich kleineren Bildschirmen anpassen.
- Im Browser heißt der Rückweg oben „Zurück“ und unten „Zur Übersicht“. Die Kopfzeile bleibt auch auf schmalen Displays bedienbar.
- **Öffentlicher Preiskatalog**, getrennt von eigenen Angeboten, Favoriten und Sicherungen: Die Apple-Apps und die Watch lesen `catalog/pizza-prices.txt` über GitHub Pages und zeigen offline die letzte gültige Kopie. Der Katalog enthält 785 Menüpreise aus 12 Städten mit nachvollziehbaren Quellen; abgelaufene Aktionen werden automatisch ausgeblendet. Über **Daten & Hilfe → Öffentliche Preise → Preis vorschlagen** lässt sich ein eigener Vorschlag als JSON exportieren und als GitHub-Issue einreichen. Die App sendet nichts automatisch, Freigabe und Merge bleiben beim Maintainer.
- **Öffentlicher Preiskatalog**, getrennt von eigenen Angeboten, Favoriten und Sicherungen: Die Apple-Apps und die Watch lesen `catalog/pizza-prices.txt` über GitHub Pages und zeigen offline die letzte gültige Kopie. Der Katalog enthält 785 Menüpreise aus 12 Städten mit nachvollziehbaren Quellen; abgelaufene Aktionen werden automatisch ausgeblendet. Über **Daten & Hilfe → Öffentliche Preise → Preis vorschlagen** lässt sich ein eigener Vorschlag als JSON exportieren und als GitHub-Issue einreichen. Die App sendet nichts automatisch, Freigabe und Merge bleiben beim Maintainer.
- Zwei weitere Standardsorten, **Cipolla** und **Tonno e Cipolla**, mit eigenen Illustrationen. Sie sind nur als Sorten aufgenommen, ohne eigene Preiszeilen.
- Die Apple-Navigation folgt den Systemmustern: SwiftUI-Navigationsziele mit System-Zurück, die iOS-Randgeste als zusätzlicher Rückweg, ein dauerhaft sichtbarer „Zur Übersicht“-Button im Direktvergleich und native macOS-Einstellungen. Die Watch gliedert den Schnellvergleich in Ergebnis, Pizzen und Katalog.
- **Alleinige Lizenz** (alle Rechte vorbehalten): private und nicht-kommerzielle Nutzung erlaubt, kommerzielle Nutzung nur durch den Urheber, Weitergabe und Bearbeitung nur mit Namensnennung. Das Repository ist öffentlich.
- 51 Swift-Tests und 33 Webtests grün; öffentliches Katalogformat und Katalog-UI werden von den Swift-Tests mitgeprüft.

## 1.4.2

- Mac-Installationsfenster mit dezent verteilten Zutatensymbolen dekoriert. README mit Pizza-Illustrationen, einer Zutatenleiste und kleinen Orientierungssymbolen ergänzt.
- 29 eigene Zutatenmotive im warmen Illustrationsstil ergänzt, darunter Dönerfleisch, Lachs, Artischocken und Basilikum. Alle 47 vorgeschlagenen Zutaten haben eine passende Darstellung in App und Web.
- Mozzarella als helle Kugel, Gorgonzola mit blaugrünen Adern, Feta als Würfel, Parmesan mit Rinde und Cheddar als orangefarbenes Käsestück dargestellt.
- Paprikaring mit transparenter Mitte neu gezeichnet. Die Motive erscheinen sowohl in der Zutatenliste als auch auf der zusammengestellten Pizza.
- Gemeinsame Vektorformen für SwiftUI und SVG, auch offline im Browser verfügbar. 35 Swift-Tests und 24 Webtests erfolgreich, iPhone-Simulator-Build geprüft.

## 1.4.1

- Dönerfleisch, Spiegelei und Basilikum ergänzt, jetzt 47 vorgeschlagene Zutaten. Lachs, Artischocken und die sechs Käseoptionen bleiben enthalten.
- Ei und Spiegelei bleiben getrennt auswählbar und erhalten unterschiedliche Symbole; Basilikum nutzt das vorhandene Blattsymbol.
- Gruppenzuordnung und gemeinsamer Katalog erneut mit 33 Swift-Tests und 22 Webtests geprüft.

## 1.4.0

- Gemeinsamen Zutatenkatalog für App und Web von 16 auf 44 Einträge erweitert, darunter Speck, Rinderhack, Lachs, Sardellen, Oliven, Artischocken, Rucola, Jalapeños, Feta, Cheddar und Ei.
- Tomaten-, Chili- und Joghurtsauce sowie Pesto mit eigener Farbe auf der Saucenebene ergänzt.
- Alle Zutaten bleiben auch nach Auswahl einer Preisvorlage verfügbar. Nicht recherchierte Aufpreise bleiben zur eigenen Eingabe offen.
- 33 Swift-Tests und 22 Webtests; vollständige Gruppenzuordnung und gemeinsamer Katalog zusätzlich geprüft.

## 1.3.0

- Lange Erklärungen im Beleger-Editor durch Info-Symbole rechts an Feld- und Abschnittstiteln ersetzt. Ein Klick zeigt eine kompakte Hilfe, ohne das Formular zu verlängern. Auf dem iPhone wird dabei die Tastatur ausgeblendet.
- Zutaten nach Fleisch, Fisch und Meeresfrüchten, Gemüse und Obst, Käse und weiteren tierischen Produkten, Saucen sowie weiteren Zutaten gruppiert. Innerhalb der Gruppen alphabetisch sortiert, bei ausreichender Breite weiterhin zweispaltig.
- Kurze Rückmeldungen zu erkannten Pizzanamen und Preiswarnungen bleiben im Formular sichtbar. Eingaben bleiben beim Öffnen und Schließen der Hilfe erhalten.
- Gemeinsame Hilfetexte und Gruppendefinitionen für Apple-App und Web. 32 Swift-Tests und 21 Webtests.

## 1.2.0

- Beleger haben einen eigenen Pizzanamen und lassen sich unter derselben Sorte wie fertige Menüangebote vergleichen. Die Kennzeichnung als selbst zusammengestellte Beleger bleibt auf Karten, im Direktvergleich und im geteilten Text erhalten.
- Namensvorschläge aus bekannten Sorten und gespeicherten Rezepten, mit Hinweis auf den lokalen Abgleich. Hawaii wählt Ananas und Schinken aus, Hähnchen Brokkoli Hollandaise die drei entsprechenden Zutaten. Häufige Schreibfehler und Anbieterbezeichnungen werden erkannt.
- Beim Vorlagenwechsel bleiben Zutaten erhalten. Unbekannte Aufpreise bleiben zur Eingabe offen, Preise werden nicht aus Rezeptvorschlägen übernommen.
- Zutaten-Symbole aus den vorhandenen Pizza-Illustrationen und eine dynamische Vorschau der zusammengestellten Pizza, auch auf Angebotskarten.
- Hollandaise, BBQ- und Knoblauchsauce als unregelmäßige Spuren auf einer eigenen Ebene über den Zutaten.
- Zweispaltige Zutatenlisten bei ausreichend Platz, einspaltig auf schmalen Displays. Aufpreisfelder erscheinen für ausgewählte Zutaten.
- 31 Swift-Tests und 20 Webtests, einschließlich Namensabgleich, Rezeptimport und Erhalt unbekannter Zutaten bei Vorlagenwechseln.

## 1.1.0

- Webversion mit derselben Preisrechnung, Beispielen, Filtern, Favoriten, Direktvergleich und JSON-Sicherungen. Bereitstellung über GitHub Pages, lokal gespeicherte Angebote und Offline-Unterstützung nach dem ersten Laden.
- Beleger-Baukasten mit Margherita-Basis, einzeln wählbaren Zutaten und Aufpreisen. Vier Größen- und Preisvorlagen aus zwei recherchierten Speisekarten, mit neutralen Geschäftsnamen und Quellenhinweisen.
- Zutaten und Basis bleiben beim Bearbeiten, Vergleichen und Übertragen zwischen Web und Apple-App erhalten.
- Erklärung des Maßstabs €/dm² und der nicht proportionalen Preisentwicklung verschiedener Größen ergänzt. README gestrafft und alte Release-Anleitungen entfernt.
- Größere tatsächliche Tippflächen in der iPhone-Oberfläche und mindestens 48 Pixel hohe Web-Steuerelemente.
- Eigenes Watch-Icon-Set mit passender Zielzuordnung und neuer Buildnummer.
- 29 Swift-Tests, 18 Webtests und zusätzlicher Importtest einer Web-Beleger-Sicherung im nativen Decoder.

## 1.0.0

- Direktvergleich für zwei Angebote, mit Stückzahlen, einmaligen Lieferkosten und Größenumrissen im selben Maßstab.
- Vergleichsergebnis als Text teilen. Beispiele bleiben im Vergleich als solche gekennzeichnet.
- JSON-Sicherungen exportieren und mit Vorschau importieren, einschließlich alter Angebotsdateien.
- Beim Zusammenführen bleiben vorhandene Angebote und Favoriten erhalten; doppelte und abweichende Einträge werden erkannt.
- Rückgängig für Listenänderungen, automatische Vorsicherung und Wiederherstellung. Unlesbare Originaldateien bleiben erhalten.
- Einklappbare Filter, Sortierung nach Flächenpreis, Gesamtpreis oder Fläche und verbesserte Anordnung auf schmalen Displays.
- Einstellbare helle, dunkle oder systemabhängige Darstellung sowie erkennbare Größen-Voreinstellungen.
- Watch-Schnellrechner mit Stückzahlen und einmaligen Lieferkosten.
- 25 automatisierte Rechen-, Daten- und Speichertests. CI kompiliert zusätzlich die Mac-, iPhone- und eingebettete Watch-App.

Die fertige Mac-App bleibt lokal signiert und nicht notarisiert. iPhone und Watch werden als unsignierte Entwicklerarchive verteilt. Automatische Synchronisierung und App-Store-Veröffentlichung gehören nicht zu dieser Version.

## 0.2.0-beta.1

Kontrastreiches Design, Suche, Favoriten, Preislimit, Angebotsvorlagen und 15 Sortenillustrationen. Hähnchen mit Brokkoli und Hollandaise samt drei recherchierten Beispielpreisen ergänzt.

## 0.1.0-beta.1 bis beta.3

Nativer Flächenpreisvergleich für Mac, iPhone und Watch. Öffentliche Menübeispiele mit neutralen Geschäftsnamen. Automatische GitHub-Releases und gestaltetes DMG mit Programme-Verknüpfung.
