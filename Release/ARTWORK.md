# Dierenillustraties

De acht dieren hebben afzonderlijke, originele digitaal gegenereerde illustraties in dezelfde eenvoudige cartoonstijl als de dieren op de boerderijkaart. Op expliciet verzoek van de gebruiker zijn de eerdere gedetailleerde prentenboekdieren vervangen door ronde vormen, vlakke warme kleuren, vriendelijke gezichten en donkere contouren. Gemaakt met OpenAI Image Generation op 15 november 2026, met de boerderijkaart als stijlreferentie. De gegenereerde originelen zijn behouden; het project bevat kopieën in de assetcatalogus.

Kenmerken:

- Koe: crème met bruine vlekken, kleine hoorns, hoeven en een roze snuit, zoals de koe op de kaart.
- Varken: roze huid, driehoekige oren, brede snuit, gespleten hoeven en krulstaart.
- Schaap: wolkachtige crèmekleurige wol, een lichtbruin gezicht en korte hoefjes, zoals het schaap op de kaart.
- Kip: veren, rode kam en lellen, gele snavel en twee vogelpoten.
- Paard: kastanjebruin, donkere manen en staart, lange snuit en vier hoeven.
- Konijn: lange oren, snorharen, grote achterpoten en een pluizige staart.
- Geit: kleine naar achteren gebogen hoorns, baardje en korte opstaande staart.
- Eend: geel met een brede oranje snavel, korte vleugels en oranje zwemvliezen.

Het vogeltje is eveneens vervangen door een blauw-geel cartoondiertje in dezelfde stijl (`FarmBird`). Het staat op het startscherm en is aantikbaar in het veld en de moestuin. De bestaande echte dieropnamen zijn behouden.

## Eieren zoeken

`WickerBasket` is een originele, digitaal gegenereerde transparante illustratie van een rieten mand met hengsel, gemaakt met OpenAI Image Generation op 15 november 2026 met de boerderijkaart als stijlreferentie. Het gegenereerde origineel blijft behouden; een kopie staat in `Assets.xcassets/WickerBasket.imageset`. Verzamelde eieren verschijnen in de opening van de mand, met een afzonderlijke teller ernaast.

De witte en bruine eieren worden als eivorm met donkere contour en lichte glans getekend door `EggGameArtwork`; beide kleuren zijn echte eivormen. Het voorbeeld naast de kleurvraag gebruikt dezelfde vorm en kleur. De kip die af en toe door het hok loopt, gebruikt de bestaande `chicken`-illustratie uit de gedeelde dierenatlas en blijft achter de mand en de sleepbare eieren.

## Integratie

`Assets.xcassets/FarmAnimals.imageset/FarmAnimals.png` is een transparante atlas van 1774 × 887 pixels met vier kolommen en twee rijen. Bovenste rij: koe, varken, schaap, kip. Onderste rij: paard, konijn, geit, eend.

`Content/animal-artwork.json` koppelt de illustratiereferenties uit `animals.json` aan een atlasvak. De oorsprong van de metadata is linksboven; `AnimalArtworkCatalog` vertaalt naar SpriteKit-textuurcoördinaten. De renderer heeft geen lijst met dier-ID's nodig. Een nieuwe illustratie kan via content en de atlas worden toegevoegd.

`AnimalArtworkStore` deelt één atlas en bewaart de acht textuurfragmenten in een cache. Het startscherm gebruikt dezelfde afbeeldingen als de SpriteKit-activiteiten. `AnimalRenderer` voegt een zachte grondschaduw, een rustige ademanimatie en ruime aanraakvlakken toe. De scene verzorgt beweging, voeren en succesreacties.

De dieren worden groter getoond: 260 canvaspunten bij voeren, 300 bij verzorgen en 210 bij de geluidsquiz. Ze blijven binnen de bestaande speelgebieden. Er zijn geen nieuwe downloads, frameworks of netwerkverzoeken in de app nodig.

## Visuele controle

De bestaande navigatie-UI-test bewaart nu tijdens het doorlopen van alle acht dieren screenshots met de naam `Dierenillustratie - <dier>`. Deze zijn vanuit het Xcode-testresultaat te bekijken en te exporteren met `xcresulttool export attachments`.

Op 15 november 2026 zijn alle acht screenshots op de iPhone 17-simulator visueel gecontroleerd. Er zijn geen afgesneden dieren of zichtbare achtergronden rond de sprites aangetroffen. De build en alle twaalf bestaande tests zijn geslaagd. Voorbeeld in de echte app: `Release/Previews/animal-feeding.png`.

Beoordeel ook op echte apparaten de herkenbaarheid, schaal, details en verzorgingsactiviteit. De illustraties zijn productassets; de overige omgevingsiconen zijn deels nog systeememoji.

## Boerderijkaart

De achtergrond van ‘Kom je spelen op de boerderij?’ is een bewerkte variant van het door de gebruiker aangeleverde `grafics-examples/boederij.webp`. De bewerking is gemaakt met OpenAI Image Generation op 15 november 2026, met behoud van de kleurrijke tekenstijl, rode stal, tractor, zon en appelboom.

De liggende compositie bevat vier duidelijk gescheiden locaties, van links naar rechts: de stal, het veld met tractor en hooibalen, de moestuin met wortels/pompoenen/tomaten en het kippenhok met kippen en eieren. Het origineel is behouden; de aangepaste PNG staat in `Assets.xcassets/FarmMapBackground.imageset`.

De kaart schaalt met behoud van beeldverhouding. De gebouwen en terreindelen hebben ruime transparante tikgebieden, met naamplaatjes onderaan. De titel heeft een lichte achtergrond voor leesbaarheid.

## Vier locatieachtergronden

Vanuit dezelfde kaartillustratie zijn vier aparte liggende achtergronden gemaakt met OpenAI Image Generation op 15 november 2026. De originele tekenstijl, kleuren en gebouwen zijn aangehouden. Alle PNG-bestanden zijn lokaal gebundeld en worden zonder vervorming geschaald.

| Locatie | Asset | Gebruik |
| --- | --- | --- |
| De stal | `BarnBackground` | Stalmenu, dieren voeren, verzorgen en dierengeluiden |
| Het veld | `FieldBackground` | Tractor rijden, met een vrij pad en de schuur als afleverpunt |
| De moestuin | `GardenBackground` | Vier zichtbare grondbedden waarop de interactieve planten verschijnen |
| Het kippenhok | `CoopBackground` | Vijf lege nesten waarin het spel de verzamelbare eieren legt |

De afbeeldingen bevatten geen vaste speelbare dieren, eieren of planten. Zo blijven echte spelobjecten herkenbaar. De transparante plantvakken sluiten aan op de vier getekende grondbedden. De dubbele emoji-nesten, schuur en effen rijstrook zijn verwijderd; de achtergrond levert die omgeving nu. De tractor en het hooi staan op het getekende pad.

Alle locaties gebruiken een lichte titelbalk voor leesbaarheid. Het veld en de moestuin behouden een aantikbaar vogeltje met een echte lokale opname. De bestaande navigatietest bewaart screenshots van de vier spelachtergronden voor visuele controle.

## Appicoon en appelveld — 17 november 2026

Het nieuwe ondoorzichtige RGB-appicoon (1024 × 1024) is gemaakt met OpenAI Image Generation, met `FarmMapBackground.png` als referentie. Het toont de rode hooischuur, de vriendelijke koe in de deuropening en een hooiberg. `Scripts/make_icon.py` valideert de definitieve illustratie en schrijft de catalogusmetadata; het oude tijdelijke icoon wordt niet meer gegenereerd.

Het appelveld krijgt kleinere bosjes langs het hek, gras met perspectiefschaling en een brede zachte grondschaduw. Het vogeltje landt met zijn voeten op de hekpunten, rekening houdend met de transparante marge van de sprite. Een plaatselijke shader laat de arm van de boer op de kaart af en toe zwaaien.

## Aanvullende previews

De screenshots zijn vernieuwd vanuit de simulator bij de aanvullende verbeteringen. `animal-feeding.png` toont de willekeurige voeractiviteit zonder wisselpijl; `animal-care.png` toont verzorgen zonder tekstbalk. `farm-map.png` en `farm-map-after-opening.png` tonen de kaart met vogel nadat de titel is vervaagd, respectievelijk na terugkeer en bij openen. De eierpreview toont de willekeurige kleurverdeling, een vraag met aantal en uitsluitend de compacte teller bij de mand.

## Vier aanvullende dieren — 17 november 2026

Gans, ezel, hond en kat zijn opnieuw getekend met OpenAI Image Generation, met de bestaande `FarmAnimals`-atlas als stijlreferentie en `grafics-examples/gans.avif`, `ezel.avif`, `hond.webp` en `kat.png` als vorm-/houdingsreferenties. De nieuwe illustraties hebben dezelfde afgeronde donkerbruine contouren, warme kleuren, roze wangen, glanzende ogen en zachte schaduwen als de bestaande dieren. De gans staat rechtop met licht geheven vleugels; ezel, hond en kat zitten en kijken naar voren.

De oorspronkelijke gegenereerde 2×2-sheet is bewaard in `grafics-examples/companion-animals-generated.png`; het origineel in de Codex-afbeeldingenmap is behouden. `Scripts/import_companion_artwork.swift` verdeelt de sheet zonder vervorming over vier transparante 512×512 PNG-assets (`Animal-goose`, `Animal-donkey`, `Animal-dog`, `Animal-cat`). Een transparante goot voorkomt pixels van de bovenste rij in de onderste twee uitsneden.

Opnieuw verpakken:

```sh
xcrun swift Scripts/import_companion_artwork.swift grafics-examples/companion-animals-generated.png
```

`Content/animal-artwork.json` koppelt de vier afzonderlijke afbeeldingen aan de dieren. `AnimalArtworkStore` en `AnimalRenderer` delen de illustraties bij voeren, verzorgen en de geluidsquiz, inclusief dezelfde ademanimatie en grondschaduw als de oorspronkelijke acht dieren. De eerdere eenvoudige vectorvormen zijn vervangen. De acht bestaande atlasillustraties zijn behouden.

Het verzorgingsgereedschap toont een afgeronde borstel met korte donkere haren en een houten handvat. Honden- en kattenbrokken hebben afzonderlijke voerbakjes.

## Sprite sheets en achtergrond voor de boomgaard, het hek en Jong en oud

Gemaakt met de ingebouwde ImageGen-tool. De sprite sheets staan in `Release/Artwork`. De brede achtergrond staat in `Assets.xcassets/FamiliesMeadowWide.imageset`.

- `orchard-animals-walking.png`

  > Transparent 2 by 2 game sprite sheet. Exact four equal cells and clear gutters. Reference 1 is horse, reference 2 pig. Top row: two full body frames of the same chestnut farm horse walking toward right in exactly the same view and scale; alternate near and far diagonal support hooves, calm short natural strides. Bottom row: same pink farm pig in two alternating plausible short walk frames, facing right. Keep the original painterly children's game style, outlines, face and body colors. No labels, ground, shadows or other objects. Keep torso and head aligned between phases, feet fully visible.

- `orchard-animals-eating.png`

  > 2x2 strictly alpha-transparent sprite sheet for a farm game. Use this reference sheet for character identity and its hand-painted style. Top two cells: same chestnut horse standing with neck fully bent down and muzzle very close to the ground, chewing an apple that is outside the image. Two near identical frames with muzzle slightly open then closed. Bottom cells: same pink pig standing nose-down with its head lowered to chew, two open/closed muzzle frames. All animals face right. Consistent pose, scale, torso and foot placement between the two frames of each character. Large clean genuinely transparent margins around each animal, absolutely no white lines, no dividers, fruit, shadows, ground, marks or text. Fit each entire animal in its own equal quadrant.

- `lamb-resting.png`

  > Two-cell game sprite sheet for the exact same cream curly lamb shown in the reference, matching the existing children's hand-painted farm game style. Two full-body frames in a left and right cell on real transparent alpha, both exactly the same scale, facing right and lying naturally with four legs tucked beneath the belly and head raised comfortably. Left frame awake and calm, right frame blinks and relaxes slightly. Keep fluffy ivory curls, warm peach ears, tiny black hooves, bold dark outline and ground baseline. No grass, no shadow, no grid, no text. Wide clear transparent gutter between the two cells.

- `FamiliesMeadowWide.png`

  > Precisely edit the provided ultra-wide 2.17:1 children's farm landscape illustration. Remove only the large partially visible leafy tree and trunk at the far left edge, replacing it with a seamless continuation of nearby blue sky, distant hillside and low bushes. Keep the left foreground border flowers. Preserve the exact wide framing, rest of the sky and hills, shed, fence, perspective, shading, and every object beyond the leftmost 11 percent. No sun. No text.

## Zwaaiende boer

Het sprite sheet `Release/Artwork/farmer-wave-sprite-sheet.png` is gemaakt met de ingebouwde ImageGen-tool.

> Transparent 2 by 2 sprite sheet of just the screen-right arm of the little farmer in the supplied farm game. Four disconnected separate arms only, in equal cells with clear transparent gutters. In each frame anatomical shoulder at the left, short yellow sleeve with dark brown outline, peach skin, hand on the far side. Use the existing warm hand-painted art and faithful line weights. Reading order: elbow starts gently raised sideways; elbow bent with open palm upright near the shoulder; the same shoulder and elbow with open hand turned gently outwards; open hand turned gently inwards. Hand and sleeve connected, two-tone shading, no human body, shoulder stump hidden within the sleeve, no solid background, no labels. Keep identical shoulder registration.

## Rupsenloop en wolken in Jong en oud

Gemaakt met de ingebouwde ImageGen-tool. Het sprite sheet staat in `Release/Artwork`. De aangepaste 4:3-achtergrond staat in `Assets.xcassets/FamiliesMeadowTablet.imageset`.

- `bunny-caterpillar-walk.png`

  > Transparent 2x2 sprite sheet in the exact painterly style of the supplied cute green yellow-spotted caterpillar. Exact equal cells, large transparent gutters, no grid, lettering or shadows. Same right-facing head and side view, stable ground baseline. Four phases of an inchworm gait in reading order: long body with front reaching; front planted as middle body arches and hind segments draw forward; shortened body with high arch, front and hind ends on the ground; hind end planted as head reaches forward and arch lowers. Distinct body curvature and tiny feet alternate lifting and planting. Preserve antennae, bright face, dark outlines and scale across frames.

- `FamiliesMeadowTablet.png`

  > Edit this exact 4:3 painterly farm landscape. Keep terrain, lighting, shed, fence, flowers and right cloud unchanged. Move the cluster of two clouds on the left horizontally to the right by about one seventh of the whole image width; keep their heights, details and sizes. The upper left corner must be empty uninterrupted blue sky for a separately drawn sun. No sun, no text. Preserve exact 4:3 framing.

## Sprite sheets voor de vijver en het hek

De ingebouwde ImageGen-tool maakte twee transparante sprite sheets. De losse Xcode-assets gebruiken per dier hetzelfde canvas en dezelfde voetlijn.

- `Release/Artwork/duckling-walk-sprite-sheet.png`

  > Production sprite sheet for a tiny duckling in a hand-painted children's farm game. Use the supplied duckling as a strict style and character reference: golden yellow, shiny expressive black eye, orange webbed feet and beak, clean brown contour, gently shaded fluffy plumage. Create a 2x2 animation sheet on a genuinely transparent background, exact equal quadrants, ample clear space, no grids, labels, shadows or text. Same right-facing three-quarter side view in all four frames. Keep head, body, wing, lighting, apparent scale and hip pivot consistent. The feet must be anatomically normal: short orange legs with knees tucked into the body, two webbed feet total, never stretching far past the chest or tail. Top left frame left (near) foot plants immediately below chest and far foot is behind with heel raised; top right near foot fully flat under the body, with far foot slightly lifted passing under the body; bottom left far foot plants gently forward, near foot pushes off behind with toes bent; bottom right far foot flat under body and near foot slightly lifted passing forward. Modest stride, natural alternating weight transfer with distinct phases. All ground-contact points share the same row baseline within each quadrant. Match especially the eye, proportions and colors of the reference.

- `Release/Artwork/lamb-walk-sprite-sheet.png`

  > Create a 2x2 transparent PNG sprite sheet for one cream-colored lamb in a hand-painted children's farm game. The reference is the game's existing sprite; match its curly ivory wool, peach ears, hooves, dark outline and friendly expression. Four equal quadrants with wide clear gutters and no grid lines or text. Keep the same right-facing three-quarter view, eye position and torso scale. All four show four anatomically plausible legs with small cloven hooves below the wool, planted feet on a common baseline. Frame top left: small natural forward stride, near front foot plants, far front foot trailing. Frame top right: mid-step with near hind foot lifted, front supports underneath shoulders. Frame bottom left: reversed footfall, far front foot forward and near front foot trailing. Frame bottom right: grazing, head and neck moved down toward the grass, all feet firmly planted and visible, torso in same place and same scale. No grass, added objects, shadow or backgrounds. Avoid elongated limbs and keep each motion subtle.
