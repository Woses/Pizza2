# Öffentliche Pizza-Preise

Die Apple-Apps lesen die öffentliche UTF-8-Datei [pizza-prices.txt](pizza-prices.txt) auf main (JSON, kein Server und keine Anmeldung). Sie laden beim Öffnen bzw. beim Zurückkehren in die App asynchron und zeigen bei Netzfehlern den letzten gültigen Download. Eigene Angebote, Backups, Favoriten und die Watch-Schnellvergleichswerte bleiben getrennt. GitHub erhält technisch notwendige Daten des Dateiabrufs (z. B. IP), aber keine Angebote aus der App.

## Preis vorschlagen

Auf iPhone, iPad und Mac: Steuerungsmenü **Daten & Hilfe → Öffentliche Preise → Preis vorschlagen**. Optional ein eigenes Angebot übernehmen, Stadt, Filiale und öffentliche HTTPS-Quelle ergänzen, dann als JSON exportieren. Die Datei selbst als [Issue](https://github.com/Woses/Pizza2/issues/new?template=pizza-price.yml) einreichen (JSON in den Text kopieren) oder als Grundlage für eine Änderung der Katalogdatei im Pull Request verwenden. Die App sendet nichts automatisch. Eine Korrektur aus einer vorhandenen Katalogkarte übernimmt ihre ID als replacesID. Ein privates Backup ist **kein** öffentlicher Import.

## Redaktion

- Nur öffentlich nachprüfbare Menüpreise, in EUR-Cent pro Pizza. Keine Privatadressen, Kontaktdaten oder individuell gültigen Gutscheine.
- Identität: normalisierte Stadt + Geschäft + Filiale + Sorte + Form/Maße + regulär oder Aktion. Ein eckiges Blech bleibt bei vertauschter Breite/Länge dasselbe. Stadt und Filiale unterscheiden Standorte; ein neuer Preis erzeugt keine neue ID. Eine reguläre Pizza und ihre Aktion dürfen nebeneinander stehen.
- Bei Korrektur bestehende ID und addedAt beibehalten, updatedAt setzen. Eine Folgemeldung anhand der Kennwerte und Quelle prüfen; keine automatische Zusammenführung. Eine Nachfolgeaktion kann den Aktionsdatensatz aktualisieren. Die App blendet eine Aktion ab expiresAt auch offline aus; veraltete Datensätze können redaktionell entfernt werden, Git behält die Historie.
- Zeitstempel im ISO-8601-Format mit Zeitzone, z. B. 2026-12-27T15:00:00Z. Aktionen benötigen expiresAt, reguläre Angebote nicht.
- Tests prüfen das Format, nicht die Richtigkeit des Preises. Freigabe und Merge bleiben beim Maintainer. In GitHub unter **Settings → Rules → Rulesets** bei weiteren Schreibberechtigten einen PR, Pflichtchecks und passende Merge-Berechtigungen für main konfigurieren. Die App allein erzwingt keine GitHub-Rechte.

### Beispielstruktur (kein echter Preis)

    {
      "id": "musterstadt-pizzeria-mitte-margherita-28",
      "pizza": {
        "variety": "Margherita",
        "shop": "Pizzeria Muster",
        "city": "Musterstadt",
        "branch": "Mitte",
        "size": { "shape": "round", "widthCM": 28, "heightCM": 0 },
        "priceCents": 850,
        "source": "https://example.org/speisekarte"
      },
      "addedAt": "2026-12-27T14:00:00Z",
      "updatedAt": "2026-12-27T15:00:00Z"
    }
