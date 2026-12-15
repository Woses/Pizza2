# Änderungen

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
