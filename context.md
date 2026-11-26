# Projectcontext — Mijn Kleine Boerderij

## Product

Mijn Kleine Boerderij is een 2D-boerderijspel in het Nederlands en Engels voor kinderen van 3–5 jaar op iPhone en iPad. Kinderen ontdekken vrij, zonder competitie, tijdsdruk of vergrendelde activiteiten. De app werkt offline en gebruikt geen accounts, advertenties, tracking, backend of in-app aankopen. De beoogde distributie is een eenmalige aankoop van € 2,99 in de Nederlandse en Belgische App Store, gericht op de kindercategorie tot en met vijf jaar.

Ontwerp voor kinderen die nog niet lezen. Gebruik herkenbare illustraties, korte gesproken aanwijzingen, ruime raakvlakken en vriendelijke feedback waarbij opnieuw proberen altijd mogelijk is. Behoud de kleurrijke cartoonstijl met duidelijke silhouetten en rustige bediening. Gebruik originele of aantoonbaar commercieel bruikbare illustraties en audio.

## Actuele app

De app ondersteunt iOS 17 en hoger. Het startmenu opent de interactieve boerderijkaart. De hoofdkaart heeft vijf locaties met zeven activiteiten. Veeg of gebruik de pijl om naar de vier activiteiten op de oostkaart te gaan.

| Locatie | Activiteit | Spelverloop |
| --- | --- | --- |
| Stal | Dieren voeren | Sleep passend voer uit vijf opties naar een dier. Geef alle verschillende passende soorten om automatisch van dier te wisselen. De hond krijgt een bot en de kat krijgt vis en een bakje melk. Een aflopende teller toont hoeveel passende voedingen nog ontbreken. |
| Stal | Dieren wassen | Gebruik het gevraagde gereedschap om 24 vuile plekjes weg te vegen. Na elke afgeronde opdracht verschijnt een ander dier. Spons, borstel en afspoelen komen in willekeurige volgorde aan bod. |
| Stal | Wie hoor je? | Luister naar een dieropname en kies uit drie dieren. Na een juist antwoord volgt een nieuwe ronde. |
| Veld | Met de tractor | Houd een rijpijl vast en laat los om te stoppen. Laad hooi bij de hooibaal, los bij de schuur en gebruik de aparte toeter. De voortgang blijft lokaal bewaard totdat de schuur 18 balen bevat. Daarna valt confetti en opent de boerderijkaart. |
| Moestuin | De moestuin | Zaai, geef water en sleep rijpe groente naar de mand. Het planten geeft een successignaal. Het konijn verschijnt als de wortel groeit. Geef het een rijpe wortel om het te horen eten. Daarna huppelt het weg. |
| Kippenhok | Eieren zoeken | Verzamel de gevraagde witte of bruine eieren uit vijf nesten. Bij vijftig eieren maak je eerst de lopende opdracht af. Daarna volgen complimenten, confetti en de terugkeer naar de kaart. |
| Appelboom | Appels vangen | Veeg de mand onder de vallende appels. Geef de boom water om de appels aan te vullen. Een varken en paard eten gevallen appels en een vogel rust in de boom. |
| Oostkaart | Jong en oud | Breng elk jong dier naar zijn ouder. Na drie matches volgt een nieuwe ronde met andere dieren. |
| Oostkaart | Verstoppertje | Zoek het konijntje op een van vijf verstopplekken. Na een vondst husselen de plekken opnieuw. In de Engelse versie heet dit spel **Hide and seek**. |
| Oostkaart | Maak het hek | Sleep planken naar de open plekken en gebruik de hamer op de spijkers. De lammetjes lopen door het gemaakte hek. Een deels gemaakt hek blijft bewaard. |
| Oostkaart | De vijver | Plaats drie stapstenen bij de twee stenen die er al liggen. De route gaat minstens één keer schuin. De eendjes steken achter elkaar over en daarna begint een nieuwe ronde. |

De kaart heeft een zwaaiende boer met een apart geanimeerde arm. Buiten bewegen de wolken langzaam. De stal en het kippenhok hebben houtnerven en warme lichtval. Het hooi in het kippenhok heeft extra strodetails. De app houdt het scherm actief zolang die op de voorgrond staat. Beeld en geluid pauzeren bij achtergrondstatus.

Twaalf dieren zijn gedefinieerd in `Content/animals.json`. De app gebruikt lokale dieropnamen, Nederlandse opnamen uit `voices/`, Engelse opnamen uit `voices/en/` en eigen achtergrondmuziek met omgevingsgeluiden. In het oudergedeelte zijn de taal, gesproken instructies, spelgeluiden, achtergrondmuziek en diergeluiden afzonderlijk instelbaar. Voorkeuren worden lokaal bewaard.

Zie [schermbeschrijving.md](schermbeschrijving.md) voor de actuele bediening, spelregels, timing en feedback per scherm.

## Projectstructuur

| Pad | Functie |
| --- | --- |
| `App/` en `UI/` | SwiftUI-app, menu, oudergedeelte en levenscyclus |
| `Core/` | Spelregels, contentmodellen, voorkeuren en AVFoundation-audio |
| `World/` | SpriteKit-wereld, navigatie, invoer, animaties en illustraties |
| `Content/` en `Assets.xcassets/` | Lokale JSON-content, audio, illustraties en privacygegevens |
| `Tests/` en `UITests/` | Swift Testing voor logica en audio, XCTest voor gebruikersstromen en previewbeelden |
| `Release/` | Simulatorpreviews, validatie, bronvermelding en publicatievoorbereiding |
| `website/` | Afzonderlijke website-repository met Nederlandse en Engelse pagina’s |

Houd spelregels testbaar zonder SpriteKit en hergebruik de bestaande rendering, audio en navigatie waar mogelijk. De speelwereld gebruikt een canvas van 1024 × 640 met aspect-fit. Controleer raakvlakken, leesbaarheid, safe areas en prestaties op de ondersteunde schermformaten. De [README](README.md) beschrijft de bouw- en testcommando’s.

## Animaties

Maak voor alle animaties sprite sheets met de ImageGen-skill. Gebruik die sprite sheets als bron voor de animatieframes in het spel.

## Website bijhouden

- Werk bij een nieuw spel, gewijzigde spelnaam of aangepaste bediening [APP_STORE.md](Release/APP_STORE.md) en beide homepages bij. Gebruik de namen en functies uit de app voor de App Store-teksten. Neem die teksten vervolgens over op de [Nederlandse homepage](website/index.html) en de [Engelse homepage](website/gb/index.html). Controleer ook de spelkaartjes, koppen, metabeschrijvingen, alternatieve teksten en taalwissellinks.
- Gebruik actuele simulatorbeelden en gameplay-GIF’s uit [Release/Previews](Release/Previews). Leg kaarten en andere beelden met zichtbare tekst zo nodig vast in beide talen. De UI-tests `testCaptureMapArtwork` en `testCaptureEnglishMapArtwork` leggen de hoofdkaart en oostkaart in de juiste taal vast.
- Bewaar gedeelde spelbeelden in `website/Previews/` en verwijs er vanaf de Engelse pagina naar via `../Previews/`. Houd Engelstalige kaartbeelden in `website/gb/Previews/`. Gebruik op beide pagina’s de gedeelde spelteaser `spelpreview.mov` met de bijbehorende MP4 voor browserweergave en een stil voorblad. Controleer na vervanging de afbeeldingsmaten, uitsnedes, alt-teksten, lokale links en videoweergave op beide homepages.
- Werk de support- en privacypagina’s in beide talen bij als productfeiten zoals opgeslagen voorkeuren of spelvoortgang wijzigen. Controleer de twee homepages op een smalle en brede weergave voordat een websitewijziging wordt gepubliceerd.

## Na iedere wijziging

1. **Vernieuw de previewbestanden.** Leg de betrokken schermen vast vanuit de gewijzigde app op de simulator en vervang de bijbehorende beelden in `Release/Previews/`. Gebruik waar mogelijk de screenshots uit de UI-tests. Controleer of ze de actuele weergave en relevante spelstatus tonen.
2. **Werk `schermbeschrijving.md` bij.** Beschrijf de actuele weergave, bediening, spelregels, timing en terugkoppeling van de betrokken schermen.
3. **Werk de unit-tests bij.** Pas bestaande tests aan de nieuwe regels aan en voeg dekking toe voor gewijzigd gedrag waar die ontbreekt. Draai de unit-tests en controleer visuele wijzigingen en gebruikersstromen met de bijbehorende UI-tests.
4. **Controleer de website.** Actualiseer waar nodig beide taalversies en de spelbeelden volgens de afspraken hierboven.

Controleer deze onderdelen vóór oplevering. Vermeld de uitgevoerde tests en eventuele verificatie die nog openstaat.

## Release

Houd App Store-metadata, privacyverklaringen en officiële winkelscreenshots bij in `Release/`. Controleer vóór publicatie de actuele Apple-eisen voor de kindercategorie en SDK-upload. Beoordeel spraakkwaliteit, geluidsmix, schermgedrag, toegankelijkheid en speelbaarheid ook op fysieke apparaten. Documenteer wat is getest en welke publicatiestappen nog openstaan.
