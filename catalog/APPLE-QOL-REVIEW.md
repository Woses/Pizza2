# Pizza²: Apple-Bedienung und nächste Schritte

Review-Basis: c15082b. iPhone/iPad und Mac nutzen denselben Angebotseditor, Beleger, Direktvergleich und das adaptive Steuerungsmenü; die Watch hat bewusst einen eigenen Kurzvergleich. Der neue öffentliche Katalog wird auf allen drei Apple-Zielen getrennt vom lokalen Speicher gelesen. Einreichung und privater Export liegen auf iPhone/iPad und Mac; die Watch dient zum Nachschlagen.

## Reihenfolge für kleinere Verbesserungen

| Priorität | Beobachtung | Nächster kleiner Schritt |
| --- | --- | --- |
| Hoch | „€/dm²“ und „beste Pizza“ sind nicht selbsterklärend. | In den Ergebnissen „Preis für die gleiche Fläche“ ergänzen und direkt zur Rechnung verlinken; nicht suggerieren, dass Geschmack bewertet wird. |
| Hoch | Zwei Angebote markieren ist für Erstnutzer schwer zu entdecken. | Bei genau einem gewählten Angebot „Noch 1 Angebot auswählen“ anzeigen und die Markierung mit VoiceOver als ausgewählt ankündigen. |
| Mittel | Filter ohne Treffer sehen wie eine leere Sammlung aus. | Im Leerzustand für Suchergebnisse einen klaren Knopf „Filter zurücksetzen“ anbieten, ohne die Angebote zu verändern. |
| Mittel | Geteilter Direktvergleich enthält Geschäft und ggf. Beläge. | Vor dem System-Teilen den tatsächlichen Text zeigen und optional Geschäftsnamen weglassen. |
| Mittel | Preis und Lieferkosten auf der Watch brauchen mehrere Eingaben. | Kompakte Bedienung mit Digital Crown prüfen; die beiden Schnellvergleichsseiten müssen weiterhin lokal bleiben. |
| Später | Vorlagen und Preise werden leicht verwechselt. | Herkunft „Vorlage“, „Beispielpreis mit Abrufdatum“ und „öffentlicher Katalog“ sprachlich trennen und die Behandlung selbst zusammengestellter Beleger bei der Beispiel-Aktualisierung prüfen. |

## Native Navigation und Watch-Companion

- **Navigation:** Der Systempfeil und die iOS-Randgeste nutzen denselben SwiftUI-Navigationsstack wie die vertrauten Knöpfe „Zur Übersicht“ und „Fertig“. Modale Eingaben behalten „Abbrechen“ und „Speichern“. Auf dem Mac bleiben Tastatur und App-Menü zusätzliche Wege. Keine eigene Randgeste oder globale Wisch-Belegung. Siehe Apple [Gestures](https://developer.apple.com/design/human-interface-guidelines/gestures), [NavigationStack](https://developer.apple.com/documentation/swiftui/navigationstack) und [Settings](https://developer.apple.com/documentation/swiftui/settings).
- **watchOS:** Ergebnis zuerst, zwei klar beschriftete Pizza-Zeilen, anschließend Katalog und Hilfe. Listen und Auswahllisten überlassen Scrollen und Crown-Bedienung dem System. Siehe [Designing for watchOS](https://developer.apple.com/design/human-interface-guidelines/designing-for-watchos) und [Digital Crown](https://developer.apple.com/design/human-interface-guidelines/digital-crown).
- **Empfohlener Companion-Prototyp (nicht implementiert):** Im iPhone-Direktvergleich „An Watch senden“. Nur die gewählten Vergleichswerte übertragen, nicht die private Sammlung, Favoriten, Rezeptdetails oder Backups. Einen separat datierten Stand „Vom iPhone“ anzeigen und erst nach Bestätigung in den Watch-Schnellvergleich übernehmen. Offline bleibt dieser unverändert benutzbar. Apple [WatchConnectivity-Beispiel](https://developer.apple.com/documentation/watchconnectivity/transferring-data-with-watch-connectivity): updateApplicationContext liefert den letzten Stand bei Gelegenheit; sendMessage ist nur für sofortige Nachrichten bei erreichbarer Gegenstelle geeignet. Keine erfolgreiche Zustellung behaupten, solange sie nicht bestätigt wurde. Test auf tatsächlich gekoppelten Geräten inklusive Offline, Wiederverbindung und mehreren Watches.
- **Mac:** Die native Mac-App ist kein direkter WatchConnectivity-Partner. Wenn geräteübergreifende Synchronisation später ausdrücklich gewünscht ist, [private CloudKit-Datenbank](https://developer.apple.com/documentation/cloudkit/ckcontainer/privatedatabase) und [CKSyncEngine](https://developer.apple.com/documentation/cloudkit/cksyncengine) als getrennten Opt-in prüfen. Erfordert iCloud, signierte Targets mit Capabilities, eine Konflikt- und Abmeldestrategie sowie Tests mit dem derzeit lokalen Speicher. Nicht mit dem öffentlichen Katalog verbinden.

### Öffentliche Referenzen

- [Apple Food Truck](https://github.com/apple/sample-food-truck/tree/3954a769e99f3cc53297d94f2b960ceb2665b3d6): Systemnavigation zu Details, eigene „Done“-Aktion für abgeschlossene modale Aufgaben und kompaktere Listen bei wenig Platz.
- [DuckDuckGo für iOS](https://github.com/duckduckgo/iOS/blob/7b3f6010d27a3a69fe92a2ad698543f2e67c8900/DuckDuckGo/SettingsRootView.swift#L48-L62): explizites „Done“ am Einstellungs-Einstieg; Detailoptionen bleiben Teil der Navigation.
- [Home Assistant für iOS](https://github.com/home-assistant/iOS/blob/ba87dc3ea9dbafa99f7fe08e7899b79f7164433e/Sources/App/Frontend/NativeHome/NativeDashboardScreen.swift#L43-L66): zusätzlicher Chevron nur dort, wo kein System-Zurück vorhanden ist. Bei Pizza² bleiben die vertrauten Textaktionen aus Gründen der Bedienkontinuität erhalten, ohne den nativen Zurückpfeil zu ersetzen.
- Apple [Toolbars](https://developer.apple.com/design/human-interface-guidelines/toolbars) und [Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility): nächste sinnvolle Mac-Verbesserung sind zentrale Befehle auch in der Menüleiste. Vergleichsauswahl, große Preisschrift und gemeinsame VoiceOver-Ansage der Katalogzeilen sind umgesetzt; Geräteprüfung und tatsächliche Trefferflächen bleiben offen.

## Apple-Abnahme (noch auf Simulator/Gerät auszuführen)

- iPhone: Katalog, Direktvergleich und Daten & Hilfe aufrufen, vom linken Rand nach rechts wischen und per Systempfeil zurückgehen. Zusätzlich die vertrauten Schaltflächen „Zur Übersicht“ und „Fertig“ testen. Root-Filter und Vergleichsauswahl müssen erhalten bleiben. Angebotsentwurf ändern, dann Abbrechen bzw. Sheet herunterziehen: kein stiller Datenverlust.
- iPhone/iPad: Hoch-/Querformat, Split View, größte Schriftstufe, VoiceOver und „Transparenz reduzieren“; im Steuerungsmenü müssen alle Ziele erreichbar bleiben.
- Mac: Menü, Vor-/Zurücknavigation, kleine Fenster, Tastaturfokus und natives Speichern eines Preisvorschlags prüfen.
- Watch: Ortsfilter auf kleinem Display, Umschalten zwischen Schnellvergleich und Katalog, Aktualisieren und Offline-Stand testen.
- Katalog: validen Stand laden, Netzwerk aus, erneut öffnen; letzter Stand bleibt sichtbar, abgelaufene Aktion nicht. Ungültige Datei darf den Cache nicht ersetzen.
- Vorschlag: eigenes Angebot auswählen, Stadt/Filiale/Quelle ergänzen, exportieren und Inhalt vor dem Einreichen prüfen. Kein Backup, keine private ID, keine Favoriten oder Rezeptpreise im Export.
