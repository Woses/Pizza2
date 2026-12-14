# Verifikation der ersten Version

Stand: 14. Dezember 2026, Xcode 26.3, macOS Sequoia auf Intel.

| Prüfung | Ergebnis |
| --- | --- |
| `swift test` | 10 Tests, 0 Fehler |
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
