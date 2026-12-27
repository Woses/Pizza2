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

## Apple-Abnahme (noch auf Simulator/Gerät auszuführen)

- iPhone: Katalog, Direktvergleich und Daten & Hilfe aufrufen, vom linken Rand nach rechts wischen und per Systempfeil zurückgehen. Zusätzlich die vertrauten Schaltflächen „Zur Übersicht“ und „Fertig“ testen. Root-Filter und Vergleichsauswahl müssen erhalten bleiben. Angebotsentwurf ändern, dann Abbrechen bzw. Sheet herunterziehen: kein stiller Datenverlust.
- iPhone/iPad: Hoch-/Querformat, Split View, größte Schriftstufe, VoiceOver und „Transparenz reduzieren“; im Steuerungsmenü müssen alle Ziele erreichbar bleiben.
- Mac: Menü, Vor-/Zurücknavigation, kleine Fenster, Tastaturfokus und natives Speichern eines Preisvorschlags prüfen.
- Watch: Ortsfilter auf kleinem Display, Umschalten zwischen Schnellvergleich und Katalog, Aktualisieren und Offline-Stand testen.
- Katalog: validen Stand laden, Netzwerk aus, erneut öffnen; letzter Stand bleibt sichtbar, abgelaufene Aktion nicht. Ungültige Datei darf den Cache nicht ersetzen.
- Vorschlag: eigenes Angebot auswählen, Stadt/Filiale/Quelle ergänzen, exportieren und Inhalt vor dem Einreichen prüfen. Kein Backup, keine private ID, keine Favoriten oder Rezeptpreise im Export.
