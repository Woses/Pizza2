# Pizza², Logo und App-Icons

- `Pizza2-Logo-transparent.png`: Logo mit echtem Alphakanal, acht Pizzastücken und größerer weißer „²“ im roten Kreis. Wird in der App und für Mac-Icons verwendet.
- `Pizza2-Icon-opaque.png`: Variante für iPhone und Watch mit deckendem cremefarbenem Hintergrund.
- `../tools/GenerateIcon.swift`: exportiert nur die Apple-Icon-Größen und das Logo-Imageset aus diesen beiden Originaldateien. Es verändert die Gestaltung nicht.

Beide PNGs wurden mit dem integrierten Bildgenerierungswerkzeug erzeugt, ohne externen CLI-/API-Aufruf. Die deckende Variante ist für Apples Icon-Anforderungen vorgesehen; das separate Logo bleibt transparent. Die finalen Originale liegen direkt im Repository.

## Verwendete Prompts

### Transparentes Logo, Bearbeitung des ersten Pizza²-Icons

> Edit target: the attached existing Pizza² app logo. Preserve its warm, friendly, clean flat vector-like illustration, top-down circular pizza with dark-brown outline, golden crust, yellow cheese, red salami rounds and green basil, and the red circular badge at upper right. Requested changes only: remove the entire cream square background so the area outside the pizza and badge is genuinely transparent alpha, not a checkerboard drawing. Clearly cut the pizza into eight equal slices, with crisp fine dark-brown radial cuts through cheese and crust, slight transparent gaps between wedges, still forming a whole round pizza with no missing slice. Increase the white superscript numeral '²' within the upper-right red badge by about 35 percent so it is boldly legible, centered without clipping. Retain the identity and palette of the reference. Professional small-scale app logo, sharp edges, strong silhouette, square 1024x1024 composition with comfortable transparent margin around all edges. No words, no other digits, no mockup, no shadows, no watermark.

### Deckende App-Icon-Variante, Bearbeitung des transparenten Logos

> Edit target: this exact Pizza² logo. Create its iPhone and Apple Watch app icon variant. Change ONLY the transparent background to a perfectly flat, opaque warm cream (#FFF4DD) square canvas, and make any transparent slice gaps that same cream color. Preserve the exact cut pizza silhouette, all eight pizza wedges, toppings, large white 2 in the upper-right red badge, colors, layout, and proportions. No new elements, no rounded square border, no scene, no lettering, no shadow. The icon must be entirely opaque including corners, with comfortable margin, crisp edges suitable for a native Apple app. Square 1024x1024 output.

## Sortenillustrationen, 14.12.2026

15 einzelne transparente Illustrationen, erstellt mit dem eingebauten Imagegen-Tool. Stilreferenz: Pizza2-Logo-transparent.png. Prompt pro Sorte: „Single centered round pizza directly from above, flat warm outlined style matching reference, golden crust, cheese, eight clearly cut slices, toppings matching variety, transparent background, 85 percent canvas, no text, number, badge or plate.“ Beläge entsprechen den Katalogsorten, Chicken verwendet Hähnchen, Brokkoli und Hollandaise. Assets liegen in Assets.xcassets/Pizza*.imageset. Illustrationen sind symbolisch und kein Nachweis der genauen Restaurantbeläge.

## Sortenillustrationen Cipolla und Tonno e Cipolla, 27.12.2026

`PizzaCipolla` und `PizzaTonnoECipolla` ergänzen die Sorten um zwei eigene transparente Illustrationen im gleichen Stil (1254 × 1254, Web-Export 320 × 320). Sie wurden nicht per Bildgenerierung erzeugt (das Imagegen-Tool meldete am 27.12.2026 ein OpenAI-Nutzungslimit), sondern mit `scripts/render-pizza-variety.mjs` aus den vorhandenen Zutaten-Vektormotiven (`PizzaIngredientGlyphs`, Zwiebel beziehungsweise Thunfisch und Zwiebel) auf Kruste, Tomatensauce und Käse gerendert. Die Darstellung ist symbolisch: Cipolla mit Zwiebeln, Tonno e Cipolla mit Thunfisch und Zwiebeln, jeweils ohne weitere Beläge.

Für watchOS wird ein separates App-Icon-Set `WatchAppIcon` aus dem vorhandenen deckenden Logo erzeugt. Web-PNGs sind verkleinerte Exporte derselben Illustrationen, keine neuen Motive.

Die Beleger-Vorschau verwendet Ausschnitte der bestehenden Pizza-Illustrationen. Die Quellbilder bleiben unverändert. Masken und Ausschnitte stehen in `PizzaIngredientArtwork.swift` und werden für das Web exportiert. Teig, Schnittlinien und Saucenspuren werden in SwiftUI beziehungsweise CSS/SVG gezeichnet. Die Darstellung zeigt die Auswahl symbolisch, keine Zutatenmengen.

Die Zutaten verwenden 37 eigene Vektormotive aus `Sources/PizzaCore/PizzaIngredientGlyphs.swift`. Warme Farbverläufe, kräftige Konturen und einfache Formen schließen an die bestehenden Illustrationen an. Käsearten haben unterschiedliche Silhouetten und Details. Der Paprikaring sowie Oliven, Jalapeños und Calamari verwenden transparente Aussparungen statt einer fest eingefärbten Mitte. Spinat, Champignons, Brokkoli, Ananas, Thunfisch, Hähnchenfilet, Zwiebeln und Schinken wurden anhand der bisherigen Motive nachgezeichnet und ersetzen die entsprechenden Bitmap-Ausschnitte, damit keine gelben Reste des Pizzabodens an den Rändern bleiben. SwiftUI und `web/ingredient-art.mjs` zeichnen dieselben exportierten Pfade, Farben und Konturen. Die Vektormotive wurden direkt im Projekt entworfen, ohne neue Bildgenerierung.

`Readme/ingredients.svg` zeigt eine Auswahl dieser Zutaten als transparente, eigenständige SVG-Grafik für GitHub. Nach Änderungen am Zutatenkatalog lässt sie sich mit `node tools/export-readme-art.mjs` neu erstellen. Die Pizzen in der README stammen aus den vorhandenen Web-Illustrationen.

Der DMG-Hintergrund wird mit `tools/RenderInstallerBackground.swift` in einfacher und Retina-Auflösung erzeugt. Er liest dieselben Zutatenpfade aus `web/data/catalog.json` und verteilt sie klein, gedreht und dezent am Rand des Installationsfensters. Text, Ziehpfeil und die beiden echten Finder-Symbole bleiben frei.
