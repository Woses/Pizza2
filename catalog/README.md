# Öffentliche Pizza-Preise

Die Apple-Apps ab Version 1.5.2 lesen die öffentliche UTF-8-Datei [pizza-prices-v2.txt](pizza-prices-v2.txt) über GitHub Pages (`https://woses.github.io/Pizza2/catalog/pizza-prices-v2.txt`, JSON, kein Server und keine Anmeldung). [pizza-prices.txt](pizza-prices.txt) bleibt unverändert als Schema-v1-Fassung liegen, damit bereits installierte 1.5.1-Apps den Katalog weiter laden können. Sie laden beim Öffnen bzw. beim Zurückkehren in die App asynchron und zeigen bei Netzfehlern den letzten gültigen Download. Eigene Angebote, Backups, Favoriten, persönliche Sterne-Bewertungen und die Watch-Schnellvergleichswerte bleiben getrennt. GitHub erhält technisch notwendige Daten des Dateiabrufs (z. B. IP), aber keine Angebote aus der App.

## Sortierung und PLZ-Suche

In der App lässt sich der öffentliche Katalog nach **Preis pro dm²**, **Ort** oder **Pizza** sortieren. Die freie Suche bleibt in jeder Sortierung erhalten (z. B. „Berlin Funghi“ findet alle Berliner Einträge mit Funghi). Optional filtert eine **PLZ-Suche** exakt nach im `branch` genannter Postleitzahl oder im Umkreis um eine PLZ. Grundlage ist der gebündelte PLZ-Index `Sources/PizzaCore/Resources/postal-codes-de.json` (10.814 PLZ, Quelle GeoNames DE, CC BY 4.0). PLZ über Bundeslandgrenzen behalten alle Bundesländer; die Nähe wird aus PLZ-Zentren und Ortsnamen bestimmt, nicht aus geschätzten Koordinaten. Einträge ohne PLZ im `branch` erscheinen über den Ortsnamen, wenn er zur Umkreissuche passt.

## Preis vorschlagen

Auf iPhone, iPad und Mac: Steuerungsmenü **Daten & Hilfe → Öffentliche Preise → Preis vorschlagen**. Optional ein eigenes Angebot übernehmen, Stadt, Filiale und öffentliche HTTPS-Quelle ergänzen, dann als JSON exportieren. Die Datei selbst als [Issue](https://github.com/Woses/Pizza2/issues/new?template=pizza-price.yml) einreichen (JSON in den Text kopieren) oder als Grundlage für eine Änderung der Katalogdatei im Pull Request verwenden. Die App sendet nichts automatisch. Eine Korrektur aus einer vorhandenen Katalogkarte übernimmt ihre ID als replacesID. Ein privates Backup ist **kein** öffentlicher Import.

## Redaktion

- Nur öffentlich nachprüfbare Menüpreise, in EUR-Cent pro Pizza. Keine Privatadressen, Kontaktdaten oder individuell gültigen Gutscheine. Optional nennt das Feld  ingredients die für diesen Menüartikel ausdrücklich ausgewiesenen Zutaten. Es ist keine vollständige Rezeptur- oder Allergenauskunft.
- Identität: normalisierte Stadt + Geschäft + Filiale + Sorte + Form/Maße + regulär oder Aktion. Ein eckiges Blech bleibt bei vertauschter Breite/Länge dasselbe. Stadt und Filiale unterscheiden Standorte; ein neuer Preis erzeugt keine neue ID. Eine reguläre Pizza und ihre Aktion dürfen nebeneinander stehen.
- Bei Korrektur bestehende ID und addedAt beibehalten, updatedAt setzen. Eine Folgemeldung anhand der Kennwerte und Quelle prüfen; keine automatische Zusammenführung. Eine Nachfolgeaktion kann den Aktionsdatensatz aktualisieren. Die App blendet eine Aktion ab expiresAt auch offline aus; veraltete Datensätze können redaktionell entfernt werden, Git behält die Historie.
- Zeitstempel im ISO-8601-Format mit Zeitzone, z. B. 2026-12-27T15:00:00Z. Aktionen benötigen expiresAt, reguläre Angebote nicht.
- Tests prüfen das Format, nicht die Richtigkeit des Preises. Eine Zutat darf höchstens 125 Zeichen lang sein; längere optionale Zutatenlisten werden beim Import weggelassen, der Preis bleibt erhalten.
- **Format:** `pizza-prices-v2.txt` nutzt `schemaVersion: 2` mit String- und Datumstabellen und einer Positionszeile pro Eintrag (`[id, variety, shop, city, branch, shape, widthCM, heightCM, priceCents, source, addedAt, updatedAt, ingredients, expiresAt]`). Die App liest weiterhin auch `schemaVersion: 1`; das kompakte Format hält den vollen Katalog unter dem 2-MB-Limit. Die eingefrorene v1-Datei enthält 2.873 Einträge aus 21 Städten, die v2-Datei 10.393 Einträge aus 56 Städten. Freigabe und Merge bleiben beim Maintainer. In GitHub unter **Settings → Rules → Rulesets** bei weiteren Schreibberechtigten einen PR, Pflichtchecks und passende Merge-Berechtigungen für main konfigurieren. Die App allein erzwingt keine GitHub-Rechte.

## Neue Sorten und Recherche

Neue Standardsorten brauchen mindestens sechs unterschiedliche Betreiber mit demselben normalisierten Namen und derselben ausdrücklich ausgewiesenen Zutatenliste. Mehrere Größen, Filialen oder Spiegel derselben Karte zählen nicht mehrfach. Dokumentierte Schreibvarianten sind zulässig; „Käse“ wird nicht als Mozzarella interpretiert. Ein Preis kann unabhängig von diesem Standardstatus in den Katalog, wenn Größe, Filiale und Quelle überprüfbar sind. Beobachtungen ohne passende Größe sind nur Sortenbelege.


tools/audit-pizza-menu-facts.py prüft die Recherchedateien auf Format, Duplikate, widersprüchliche Preise und übereinstimmende Signaturen. Als Eingabe akzeptiert das Skript JSON-Dateien mit offers und optional observations; beide enthalten operator, city, variety, source und optional ingredients. Preiszeilen benötigen zusätzlich shop, branch, shape (round/rectangle), widthCM, heightCM, priceCents, observedOn (YYYY-MM-DD) und optional expiresAt. Das Audit bestätigt keine Webseite und publiziert nichts. Die redaktionelle Freigabe und Quellenprüfung bleiben erforderlich.

Die Testliste enthält einen neutral benannten Ausschnitt. Die 71 Beleger-Vorlagen sind auswählbare Rezeptideen, keine zusätzliche öffentliche Preisquelle; sie übernehmen keine Preise.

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
