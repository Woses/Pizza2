# Pizza² installieren, ohne kostenpflichtiges Entwicklerkonto

## Mac: fertige App im DMG

1. Unter [Releases](https://github.com/Woses/Pizza2/releases) die Datei `Pizza2-macOS-universal-VERSION.dmg` herunterladen.
2. Im gestalteten DMG-Fenster **Pizza² links auf Applications / Programme rechts ziehen**. Der Pfeil zeigt die Richtung.
3. Das DMG auswerfen und Pizza² im Ordner Programme starten.

Die App unterstützt Intel und Apple Silicon ab macOS 14. Alternativ lässt sich die Mac-ZIP entpacken und die darin enthaltene Pizza².app nach Programme kopieren.

Diese Version hat eine lokale Ad-hoc-Signatur. Dafür ist weder ein Apple-Account noch ein kostenpflichtiges Zertifikat erforderlich. Sie ist nicht von Apple notarisiert. macOS kann deshalb den ersten Start nach einem Download blockieren. Wenn du der aus diesem Repository geladenen App vertraust, beschreibt [Apple die Freigabe einer einzelnen App unter Datenschutz & Sicherheit → Dennoch öffnen](https://support.apple.com/102445). Diese Bestätigung führst du selbst durch.

Im Installer-Fenster stehen die wichtigsten Schritte und ein Hinweis zur Freigabe beim ersten Start. Die vollständige `Installation.txt` wird als versteckte Hilfsdatei mitgeliefert. Das DMG verändert keine systemweiten Sicherheitseinstellungen. Es verpackt die fertige App; seine Erstellung verleiht ihr keine Apple-Entwickleridentität.

## Eigenes iPhone oder iPad: kostenlos über Xcode

Ein kostenloser Apple-Account reicht für Tests auf eigenen Geräten. Apple nennt diese Xcode-Umgebung **Personal Team**.

1. Dieses Repository klonen und `Pizza2.xcodeproj` in Xcode öffnen.
2. Unter **Xcode → Settings → Accounts** deinen Apple-Account hinzufügen.
3. Im Projekt die Targets `Pizza2-iOS` und `Pizza2-Watch` öffnen. Unter **Signing & Capabilities** dein **Personal Team** auswählen und **Automatically manage signing** aktivieren.
4. Falls die Bundle-IDs bereits belegt sind, eigene eindeutige IDs vergeben. Die Watch-ID muss unterhalb der iOS-ID liegen; `WKCompanionAppBundleIdentifier` muss auf die neue iOS-ID zeigen. Xcodes [Anleitung zu Bundle-IDs](https://developer.apple.com/documentation/xcode/changing-the-bundle-identifier) beschreibt die zusammengehörigen Werte.
5. Dein iPhone verbinden und den von Xcode beziehungsweise dem Gerät angezeigten Vertrauens- und Entwicklermodus-Schritten folgen.
6. Scheme `Pizza2-iOS`, das eigene iPhone als Ziel auswählen und **Run** starten. Xcode erstellt das kostenlose Entwicklungszertifikat und die Bereitstellungsprofile für dein Team.

**Die kostenlosen Bereitstellungsprofile laufen nach sieben Tagen ab.** Anschließend musst du die App erneut mit Xcode auf das Gerät übertragen. Apple begrenzt beim Personal Team außerdem die Zahl der App-IDs und Geräte. Die aktuellen Grenzen stehen in [Apples Entwicklerkonto-Übersicht](https://developer.apple.com/help/account/basics/about-your-developer-account).

Die iOS-Archive aus den Releases enthalten keinen auf beliebigen Geräten gültigen Signierschlüssel. Sie lassen sich deshalb nicht einfach wie ein Mac-DMG installieren. Für das kostenlose Personal Team ist der beschriebene lokale Xcode-Weg vorgesehen; GitHub erhält dabei weder dein Apple-Passwort noch private Zertifikatsschlüssel.

## Eigene Apple Watch

Für die gekoppelte Watch wird dasselbe Personal Team für `Pizza2-iOS` und `Pizza2-Watch` verwendet. Zuerst muss die iPhone-App korrekt signiert sein. Anschließend die gekoppelte Watch als Xcode-Ziel für `Pizza2-Watch` auswählen und die erforderlichen Entwickler- und Vertrauensschritte auf beiden Geräten bestätigen. Auch hier gelten die zeitlich begrenzten kostenlosen Entwicklungsprofile.

## Wofür Apple eine bezahlte Mitgliedschaft verlangt

Die Gebühr hängt nicht davon ab, ob eine App Geld kostet. Für öffentliche Verteilung über App Store oder TestFlight beziehungsweise für Mac-Developer-ID-Zertifikate und Notarisierung ist normalerweise das Apple Developer Program erforderlich. Apple nennt **99 USD pro Mitgliedschaftsjahr beziehungsweise den lokalen Preis**. Für diesen privaten, kostenlosen Installationsweg ist ein Beitritt nicht vorgesehen.

Wenn später eine reguläre Verteilung gewünscht ist, lassen sich Zertifikate in Xcode oder im Entwicklerkonto erstellen:

- Mac außerhalb des Stores: **Developer ID Application**, danach Hardened Runtime und Notarisierung mit Apples `notarytool`.
- iPhone/Watch zur Verteilung: **Apple Distribution** und die zum Verteilungsweg passenden Profile. Ad-hoc-Verteilung benötigt zuvor registrierte Geräte; App Store/TestFlight laufen über App Store Connect.

Eine selbst erzeugte Signatur ersetzt diese Apple-Identität und die Geräteprofile nicht. Der jetzige GitHub-Workflow bleibt bewusst ohne kostenpflichtige Apple-Dienste und ohne Apple-Signier-Secrets.

Offizielle Grundlagen: [Mitgliedschaft](https://developer.apple.com/help/account/membership/program-enrollment/), [Zertifikate](https://developer.apple.com/help/account/certificates/certificates-overview/), [Notarisierung](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution), [Profile für registrierte Geräte](https://developer.apple.com/help/account/provisioning-profiles/create-an-ad-hoc-provisioning-profile/).

## Angebote nach einem Update erhalten und übertragen

Beim Ersetzen der Mac-App im Ordner Programme bleiben die Daten im App-Container erhalten. Vor einem Update kannst du unter **Daten & Hilfe → Sicherung exportieren** zusätzlich eine JSON-Datei speichern. Auf iPhone und Mac importierst du diese Datei über dieselbe Datenverwaltung. Die Importvorschau zeigt neue Angebote und Konflikte, bevor etwas gespeichert wird.

Wenn eine Angebotsdatei nicht mehr lesbar ist, überschreibt die App sie nicht. Über **Daten & Hilfe** lässt sich der vorherige lokale Speicherstand wiederherstellen oder eine exportierte Sicherung importieren. Dabei bleibt die ursprüngliche Hauptdatei als zusätzliche Wiederherstellungskopie erhalten.
