# Verifikation von Pizza²

Stand: 14. Dezember 2026, Xcode 26.3, macOS Sequoia auf Intel.

| Prüfung | Ergebnis |
| --- | --- |
| `swift test` | 12 Tests, 0 Fehler |
| Native Mac-App | Build erfolgreich, lokal signiert und gestartet |
| iPhone-App einschließlich eingebetteter Watch-App | Device-Build ohne Signierung erfolgreich |
| Eigenständiges Watch-Scheme | Device-Build ohne Signierung erfolgreich |
| Mac-Eingabe, 30 cm, 9 € | 7,07 dm² und 1,27 €/dm² korrekt angezeigt |
| Mac-Wechsel zum Blech | Voreinstellung 40 × 60 cm, 24 dm² korrekt angezeigt |
| Mac-Preis 0 € | Speichern deaktiviert |
| Release-Skript, Mac | Universelles Archiv für arm64 und x86_64, lokale Signatur geprüft |
| Release-Skript, iPhone | Unsigniertes Xcode-Archiv mit eingebetteter Watch-App erfolgreich |
| Release-Skript, Watch | Eigenständiges unsigniertes Xcode-Archiv erfolgreich |
| Logo-Export | Transparenter Alphakanal für Logo/Mac, deckendes 1024-px-Icon für iPhone/Watch |
| Mac-DMG-Paketierung | Image-Prüfsumme gültig; schreibgeschützt eingehängt, Pizza².app, Programme-Verknüpfung und Installationshinweise geprüft |
| App im DMG und ZIP | Signatur nach Paketierung geprüft; Mac-ZIP mit Apples `ditto` erfolgreich entpackt |
| Gestaltetes Finder-Fenster | Hintergrund mit Retina-Auflösung, Fenstergrenzen, 144-Punkt-Symbole und feste Positionen geprüft; Vorschau im Finder geöffnet |

Die Rechentests prüfen Kreis- und Rechteckflächen, den Faktor vier bei doppeltem Durchmesser, die Sortierung nach Flächenpreis, Sorten- und Geschäftsfilter, deutsche und englische Dezimaleingaben, ungültige Werte sowie die JSON-Speicherung einschließlich fehlerhafter Bestandsdaten.
Zusätzlich prüfen sie den recherchierten Beispielsatz, das Erhalten eigener Angebote bei einer Beispiel-Aktualisierung und die Kompatibilität älterer gespeicherter Angebote ohne Quellenmarkierung.

Verwendete Plattformpakete: iOS 26.2 und watchOS 26.2. Die Laufzeit-Mindestversionen bleiben iOS 17, watchOS 10 und macOS 14.

Noch ausstehend sind Bedienungstests auf echten iPhones und Apple Watches, eine vollständige VoiceOver-Prüfung und die App-Store-Vorbereitung. Erfolgreiche Builds ohne Signierung ersetzen keine Geräte-Provisionierung. iPhone, Watch und Mac synchronisieren in dieser Version keine Angebotslisten.

## Erweiterungen in 0.2.0

Die neuen Core-Tests prüfen die Kombination aus Suche (einschließlich Umlaut-/Akzentvarianten), Favoriten, Quellenfilter und Preislimit. Sie prüfen außerdem das Speichern von Favoriten und deren Erhalt beim Aktualisieren der Beispiele. Ältere JSON-Dateien ohne Favoritenfeld werden mit `false` geladen. Bestehende eigene Angebote werden nicht automatisch durch Beispieldaten ersetzt.

Mac-Vorschau mit eigener Bundle-ID geprüft: Suche nach Hähnchen liefert drei Beispiele; Preislimit 10 € und Favoriten ergeben zwei Angebote. „Als Vorlage verwenden“ übernimmt Sorte, Größe und Preis, lässt das Geschäft leer und speichert nach Ergänzung ein eigenes Angebot ohne Beispielmarkierung. Live-Berechnung ohne Geschäft: 30 cm und 9 € ergeben 7,07 dm² und 1,27 €/dm².

Die Farbpaare Ink, MutedInk und Tomato auf Canvas und Surface wurden aus den sRGB-Assetwerten nach der WCAG-Kontrastformel geprüft: mindestens 6,35:1, jeweils hell und dunkel. Das ist eine Messung dieser Farbpaare, keine vollständige Barrierefreiheitszertifizierung. Die dunkle Mac-Oberfläche wurde visuell geprüft.
