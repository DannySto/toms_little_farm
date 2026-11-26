# Spelvoortgang en releasebeelden — 20 november 2026

- Alle 51 Swift-pakkettests slaagden. De tests controleren het maximum van 25 hooibalen en het hervatten en wissen van de appel- en eierteller.
- Op iPhone 17 Pro Max slaagden 49 Xcode-unit- en audiotests, de gameplayopname en de UI-test die de eierteller na terugkeer controleert. De gameplayopname slaagde ook op iPad Pro 13 inch. De drie stalspellen zijn opgenomen op iPhone 17. De UI-controles voor het appelspel, de tractor en het oudergedeelte slaagden ook.
- De tien winkelscreenshots, de iPhone-appvoorvertoning, vier losse GIF’s en het geanimeerde overzicht van alle zeven spellen zijn vernieuwd. Zie [App Store-media](AppStore/README.md).

# Schermgedrag en audio — 18 november 2026

- Op de iPhone 17-simulator met iOS 27.2 slaagden alle 12 UI-tests. De wastest bevestigt dat ieder afgerond gereedschap een ander dier oplevert. De definitieve set van 29 unit- en audiotests slaagde na het bijwerken van de verwachting voor de enkelvoudige eierzin.
- De 41 tests van het Swift-pakket slaagden. De succes- en foutbestanden beginnen en eindigen op nul. De uiteindelijke stemklank, geluidsmix en schermtime-out zijn nog niet op een fysiek apparaat gecontroleerd.
- De twaalf beelden in `Release/Previews` zijn vernieuwd. Zie `schermbeschrijving.md` voor de actuele regels en bediening per scherm.

# Spel- en audiobijwerkingen — 18 november 2026

- Op iPhone 17 met iOS 27.2 slaagden 28 unit- en audiotests en 12 UI-tests. Op de definitieve build slaagden opnieuw alle 28 unit- en audiotests en vijf gerichte UI-tests voor kaart, stal, voeren, wassen, quiz en eieren zoeken.
- Twaalf simulatorbeelden in `Release/Previews` zijn vernieuwd. De appelpreview toont het scherm nadat de titel is vervaagd, met de vogel op het hek.
- De zachte succes- en foutgeluiden beginnen en eindigen op nul. De uitspraak en geluidsmix zijn nog niet beluisterd op een fysiek apparaat.

# Illustraties op basis van de voorbeelden — 17 november 2026

Gans, ezel, hond en kat vervangen door nieuwe transparante illustraties in de stijl van de bestaande acht dieren, met de vier aangeleverde voorbeelden als vorm-/houdingsreferentie. De nieuwe assets worden via `animal-artwork.json` geladen en delen dezelfde renderer, ademanimatie en grondschaduw bij voeren, verzorgen en quiz. De oude eenvoudige vectorvormen zijn verwijderd. Bronillustratie en reproduceerbaar verpakkingsscript zijn bewaard; zie `ARTWORK.md`.

- Build en **30 tests geslaagd**, 0 fouten, 0 overgeslagen: 28 unit-/audiotests plus de voedings-/navigatiecontrole en de quizcontrole die alle vier nieuwe dieren toont.
- Xcode 27.2, iPhone 17 / iOS 27.2 Simulator; resultaat `/tmp/farm-matching-artwork.xcresult`. Uitslag bevestigd met `xcresulttool get test-results summary`.
- Beide quizbeelden geëxporteerd en bekeken: de vier dieren staan volledig in beeld en sluiten visueel aan bij de bestaande eend. De twee nieuwe-dierenpreviews en de voedingspreview zijn bijgewerkt.
- Vier 512×512 PNG-assets met transparantie, zonder vervorming verpakt uit de gegenereerde 2×2-sheet. Een transparante goot verwijdert naburige rijpixels uit de onderste uitsneden.
- `git diff --check`: geslaagd.

# Nieuwe dieren en borstelen (opdracht uit d704fd9) — 17 november 2026

Toegepast: kam vervangen door borstel met eigen illustratie, geluid en vragen “Wil je mij wassen/borstelen/douchen?”; voertitel vervaagt vanaf vier seconden; gans, ezel, hond en kat toegevoegd aan voeren, verzorgen en geluidsquiz. Vier nieuwe voedingen (erwten, hondenbrokken, kattenbrokken en vis) vullen de bestaande vijf aan. Elk dier krijgt precies vijf unieke voedselkeuzes, met alle juiste voedingen erbij. Het volgende menu heeft een andere combinatie en een willekeurige volgorde. Vogelroepen in de buitenambiance zijn teruggebracht van zestien naar twee per 48 seconden bronlus. Spraak kiest bij voorkeur een aanwezige vrouwelijke Nederlandse systeemstem en heeft een speelsere toonhoogte.

Gecontroleerd met Xcode 27.2 op iPhone 17 / iOS 27.2 Simulator:

- **40 tests geslaagd**, 0 fouten en 0 overgeslagen: 28 unit-/audiotests en 12 UI-tests. Resultaat: `/tmp/farm-new-animals-tests.xcresult`.
- Eindcontrole na de garantie op een andere voedselcombinatie en het bijwerken van de oudercredits: **29 tests geslaagd** (alle 28 unit-/audiotests plus volledige voedings-/navigatietest). Resultaat: `/tmp/farm-new-animals-final.xcresult`.
- De nieuwe quizcontrole doorloopt elf rondes en bevestigt dat alle vier nieuwe dieren verschijnen. Hun vastgelegde illustraties zijn bekeken; twee extra previews staan in `Release/Previews/animals-goose-donkey.png` en `animals-donkey-dog-cat.png`. De tien bestaande previews zijn vernieuwd.
- Voedingscontroles toetsen vijf unieke keuzes, bereikbaarheid van alle juiste voedingen, wisselende combinaties en automatisch wisselen na de laatste juiste voeding. Verzorgingscontroles toetsen de borstel en alle drie taken vóór dierwissel.
- Nieuwe dieropnamen zijn gebundeld, decodeerbaar, niet stil en begrensd tot maximaal −6 dBFS. Alle dertien bronchecksums en CC0-verwijzingen kloppen. Zie `AUDIO_SOURCES.md`.
- Swift Package: **28 tests geslaagd** (`/tmp/farm-new-animals-swift.log`). Zelfstandige contentvalidatie: `PASS`. Project-plist, appicoon en `git diff --check`: geslaagd.

Beide Xcode-uitslagen zijn bevestigd met `xcresulttool get test-results summary`. De automatische tests beoordelen de exacte stemklank en het geluidscomfort niet. Spraak blijft een lokale Nederlandse systeemstem, geen Dora-opname; hiervoor en voor de lange herhaaltimers blijft een handmatige luistercontrole nodig.

# Laatste commit verbeteringen (33dd257) — 17 november 2026

De wijzigingen uit de laatste commit zijn toegepast: eerste begroeting na 6 seconden, terugkeer na 10 seconden, titels vervagen vanaf 4 seconden, vogel landt op de daken van schuur en kippenhok, binnen geen buitenambiance, aangepaste verzorgings-/voedingsvragen, 24 kleinere verzorgingsplekjes, één quizintro met 1 seconde pauze vóór het dierengeluid, extra grasdetails en grondschaduwen in veld en moestuin, en originele vrolijke achtergrondmuziek. Spraak gebruikt een speelser ingestelde Nederlandse systeemstem. Zie `AUDIO_SOURCES.md` voor de muziekherkomst. Het al aanwezige schuur-met-koe-icoon is gevalideerd en behouden.

Uitgevoerd met Xcode 27.2, iPhone 17 / iOS 27.2 Simulator:

- Volledige suite: **36 tests geslaagd**, 0 fouten, 0 overgeslagen (25 unit-/audiotests en 11 UI-tests). Resultaat: `/tmp/farm-latest-tests.xcresult`.
- Eindcontrole na het instellen van de eerste vogelpositie op het schuurdak: **27 tests geslaagd** (26 unit-/audiotests inclusief nieuwe controle op volledige verzorgingsdekking, plus de kaarttiteltest bij openen en terugkeer). Resultaat: `/tmp/farm-latest-final.xcresult`.
- Swift Package-suite: **26 tests geslaagd**. Log: `/tmp/farm-latest-swift.log`.
- Resultaten bevestigd met `xcresulttool get test-results summary`; geen runtimewaarschuwingen gerapporteerd.
- Alle tien releasepreviews vervangen door actuele simulatorbeelden; veld, verzorging en de definitieve kaartbeelden visueel bekeken.
- Muziekgeneratie tweemaal uitgevoerd; SHA-256-hashes zijn identiek. Audiotests controleren ook het bundelen, decoderen en piekniveau van de nieuwe stalmuziek en de gewijzigde ambiance.
- Zelfstandige contentvalidatie: `PASS`. Appicoon: 1024 × 1024, ondoorzichtig RGB. Project-plist en `git diff --check`: geslaagd.

De tests beoordelen niet de uitgesproken klank of het geluidscomfort. De exacte luisterervaring, de pauze na de quizvraag en de lange 90/180-secondenherhalingen vragen nog een handmatige luistercontrole. De stem en melodie zijn geen Dora-opnamen.

# Lokaal aangeleverd geluid — 17 november 2026

Het geluid bij dierwissels is vervangen door het aangeleverde bestand `mixkit-robot-positive-item-acquired-3205.wav`. De importer accepteert nu een lokaal bestandspad. Conversie: mono PCM 22050 Hz, 1,5 seconden, piek 0,35 en korte fades. De gerichte controle `AudioContentTests/gameplayEffectsAreBundledAudibleAndGentle` slaagt na het opnieuw bouwen van de app. De bron en checksum staan in `AUDIO_SOURCES.md`.

# Aanvullende verbeteringen — 17 november 2026

De aangepaste `verbeteringen.md` is geïmplementeerd en gecontroleerd met Xcode 27.2 op iPhone 17, iOS 27.2 Simulator.

- Volledige run: **35 tests geslaagd** (25 unit-/audiotests, 10 UI-tests), geen fouten of overgeslagen tests. Resultaat: `/tmp/farm-revised-final.xcresult`.
- Na de laatste timingcorrecties: **2 gerichte UI-tests geslaagd** voor het appelveld en de vervagende kaarttitel bij openen én terugkeer. Resultaat: `/tmp/farm-revised-timing.xcresult`. Hiermee zijn 11 verschillende UI-tests gecontroleerd.
- Nieuwe modeltests controleren alle verschillende voedingen, elke verzorgingstaak precies één keer, wisselende eierposities/aantallen en meerdere appels tijdens één dierbezoek.
- De nieuwe verzorgings-UI-test voltooit alle drie willekeurige taken en bevestigt dat pas daarna een ander dier verschijnt. De voedingscontrole sleept alle juiste soorten naar het willekeurig getoonde dier en controleert het automatisch wisselen.
- Screenshots van verzorgen zonder titel, voeren zonder wisselpijl, eieren zonder feedbackbalk en de kaart zonder titel na beide bezoeken zijn geëxporteerd en bekeken. De actuele beelden staan in `Release/Previews`; `animal-feeding.png` vervangt het oude vaste koevoorbeeld.
- `python3 Scripts/make_icon.py`: bestaand schuur-met-koe-icoon geldig (1024 × 1024, ondoorzichtig RGB).
- De zelfstandige contentvalidatie is bijgewerkt voor willekeurige eieren en de bestaande tractor-stopregels; compileert en eindigt met `PASS`.
- `git diff --check -- . ':!verbeteringen.md'`: geslaagd. Het aangeleverde instructiebestand is ongewijzigd gelaten.

De testuitslagen zijn bevestigd met `xcresulttool get test-results summary`. De automatische controles luisteren niet naar uitgesproken teksten en wachten niet de volledige 90/180 seconden af; geluidscomfort en die lange timers vragen nog een handmatige controle. Herkomst en distributievoorwaarden van het gekozen Epidemic Sound-effect staan in `Release/AUDIO_SOURCES.md`.

# Verbeteringen — 17 november 2026

De wijzigingen uit `verbeteringen.md` zijn gebouwd en gecontroleerd met Xcode 27.2 op iPhone 17, iOS 27.2 Simulator.

- **30 tests geslaagd, 0 fouten, 0 overgeslagen:** 21 unit-/audiotests en 9 UI-tests.
- Nieuwe audiocontrole: alle negen nieuwe lokale effecten/ambiancebestanden zijn aanwezig in de gebouwde app, decodeerbaar, hoorbaar en begrensd tot maximaal 0,51 piekniveau.
- Nieuwe UI-controle: appelveld openen, mandje slepen en terugkeren naar de kaart.
- De bestaande UI-suite controleert alle acht dieren na wisselen, verzorgingsgereedschap, de geluidsquiz, eieren sorteren en nieuwe ronde, zaaien/water/groeien/oogsten, navigatie en tractorbediening.
- Alle zeven bestaande previews vervangen door actuele simulatorbeelden; `Release/Previews/apples.png` toegevoegd. Het appelbeeld toont gras, bosjes, grondschaduw en de vogel met zijn voeten op het hek. De zwaaiende boer is in de simulator bekeken.
- Appicoon gecontroleerd met `python3 Scripts/make_icon.py`: 1024 × 1024, ondoorzichtig RGB.
- Projectbestand: `plutil -lint` geslaagd. `git diff --check` geslaagd.

Resultaatbundle: `/tmp/farm-final-tests.xcresult`. De uitslag is bevestigd met `xcresulttool get test-results summary`. Screenshots zijn geëxporteerd met `xcresulttool export attachments`.

De automatische controles valideren spelbediening en audiobestanden. Ze beoordelen niet de klank, uitgesproken tekst of het geluidscomfort. De begroeting na drie minuten en geluidsbeleving op fysieke apparaten vragen nog een handmatige luistercontrole.

# Projectimport — 16 november 2026

Het spel is geïmporteerd vanuit de lokale map `MijnKleineBoerderij` in dit repository. De template is vervangen door het iOS-spel. Open `mijn_kleine_boederij.xcodeproj` en kies scheme `MijnKleineBoerderij`. Het bestaande development team is behouden. `project.yml` en het gedeelde scheme verwijzen naar de huidige projectnaam. De bronmap is ongewijzigd gebleven.

Uitgevoerd na import met Xcode 27.2:

- Simulatorbuild voor arm64 en x86_64: geslaagd.
- `./Scripts/test.sh --scratch-path /tmp/mkb-import-swift-tests`: 14 tests geslaagd.
- Volledige suite op iPhone 17, iOS 27.2: 14 unit-/audiotests en 8 UI-tests geslaagd.
- Navigatiecontrole op iPad (A16), iOS 27.2: geslaagd.
- Alle 58 bron-, test- en resourcebestanden byte voor byte vergeleken met de bron: identiek.
- Projectbestand, Info.plist en privacy manifest: `plutil -lint` geslaagd.

De UI-suite controleert kaartnavigatie, dieren voeren, de geluidsquiz, verzorgingsgereedschap, zaaien en bijvullen, water geven/groeien/oogsten, de tractor en het sorteren/tellen van eieren. De controles luisteren niet naar de gesproken instructies. Fysieke apparaattests en gebruikstests blijven nodig.

Herhalen:

```sh
xcodebuild -project mijn_kleine_boederij.xcodeproj \
  -scheme MijnKleineBoerderij \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  CODE_SIGNING_ALLOWED=NO test
```

Resultaatbundle van deze importcontrole: `/tmp/mkb-import-iphone-tests.xcresult` (tijdelijke opslag).

De onderstaande secties zijn de overgenomen verificatiehistorie van de bronversie.

# Verificatie — 15 november 2026

## Actuele build: eieren op kleur zoeken

‘Eieren zoeken’ vraagt per ronde willekeurig om witte of bruine eieren, met een gesproken vraag en een zichtbaar voorbeeld-ei. Alleen de gevraagde kleur telt mee. Een verkeerd ei gaat terug naar het nest met ‘Oeps, verkeerde kleur ei’. Goede eieren verschijnen in een getekende rieten mand en worden hardop geteld. Snelle opeenvolgende telwoorden worden na elkaar afgespeeld. Na drie witte of twee bruine eieren begint een nieuwe ronde. Een kip uit de bestaande dierenatlas loopt op onregelmatige momenten door het hok, achter de mand en sleepbare eieren.

Werkelijk uitgevoerd op 15 november 2026:

- `./Scripts/test.sh --scratch-path /tmp/mkb-egg-logic`: **10 unit-tests geslaagd**, exitcode 0. De eiercontrole doorloopt beide kleuren en controleert afwijzen, dubbele drops, ongeldige indices, aantallen, voltooiing en reset naar een andere kleur.
- Volledige Xcode-build en testsuite op **iPhone 17, iOS 27.2**: **13 tests geslaagd** (10 unit-tests en 3 UI-tests), 0 fouten, 0 overgeslagen tests, exitcode 0.
- De nieuwe UI-test sleept een ei buiten de mand, probeert tweemaal de verkeerde kleur, verzamelt een goed ei, probeert een dubbele drop en verzamelt de resterende goede eieren. De telling en start van de volgende ronde zijn gecontroleerd. De bestaande navigatie- en geluidsquiztests blijven geslaagd.
- Screenshots van de kleurvraag, rieten mand, teller, foutmelding en passerende kip zijn geëxporteerd en visueel gecontroleerd. Een blijvend voorbeeld staat in `Release/Previews/eggs-color-sorting.png`.
- De losse Swift-validatie met echte content is opnieuw gecompileerd en geslaagd, inclusief beide eierkleuren.

Resultaatbundle: `/tmp/mkb-egg-sorting-final.xcresult`; telling bevestigd met `xcresulttool get test-results summary`. De gesproken teksten gebruiken de bestaande Nederlandse systeemstem. De UI-test controleert speltoestand en feedbacktekst; luisteren en geluidscomfort op echte apparaten blijven onderdeel van de handmatige QA.

## Cartoondieren zoals op de boerderijkaart

De acht dieren gebruiken nu dezelfde eenvoudige cartoonstijl als de dieren op de kaart met vier locaties: ronde vormen, warme kleuren en donkere contouren. De gedeelde atlas vervangt de eerdere gedetailleerde dieren op het startscherm, bij voeren en verzorgen en in de geluidsquiz. Ook het vogeltje op het startscherm, in het veld en in de moestuin heeft een bijpassende illustratie. De echte dieropnamen blijven behouden.

Werkelijk uitgevoerd:

- Volledige Xcode-build en testsuite op **iPhone 17, iOS 27.2**: **12 tests geslaagd**, 0 fouten, 0 overgeslagen tests, exitcode 0.
- De acht dierenafbeeldingen zijn vanuit de UI-test geëxporteerd en gecontroleerd op diersoort, volledige oren/staarten/poten en transparante randen. Het actuele voorbeeld staat in `Release/Previews/animal-feeding.png`.
- De bestaande navigatie- en audio-onderbrekingstests zijn geslaagd, inclusief bezoeken aan de vier locaties.

Resultaatbundle: `/tmp/mkb-cartoon-animals.xcresult`. De telling is bevestigd met `xcresulttool get test-results summary`. Herkomst en integratie staan in `Release/ARTWORK.md`.

## Vier spelachtergronden

De stal, het veld, de moestuin en het kippenhok hebben ieder een eigen achtergrond op basis van de aangeleverde kaartillustratie. De stal wordt gebruikt voor het stalmenu en alle drie dierenactiviteiten. Titelbalken blijven leesbaar. De vier plantvakken sluiten aan op de getekende grondbedden; de vijf interactieve eieren staan in de getekende nesten. De tractor en het hooi staan op het getekende rijpad.

Werkelijk uitgevoerd:

- Volledige Xcode-build en testsuite op **iPhone 17, iOS 27.2**: **12 tests geslaagd**, 0 fouten, 0 overgeslagen tests, exitcode 0.
- Navigatie naar de stal, het veld, de moestuin en het kippenhok en terug naar de kaart is geslaagd.
- De bestaande UI-test bewaart vier screenshots. Deze zijn geëxporteerd en visueel gecontroleerd op juiste achtergrond, leesbare bediening en plaatsing van de speelobjecten. Blijvende voorbeelden staan in `Release/Previews/background-stal.png`, `background-veld.png`, `background-moestuin.png` en `background-kippenhok.png`.

Resultaatbundle: `/tmp/mkb-activity-backgrounds.xcresult`. De telling is bevestigd met `xcresulttool get test-results summary`. De nieuwe assets zijn lokaal gebundeld; zie `Release/ARTWORK.md` voor herkomst en toewijzing. Volledige gameplay- en apparaattests blijven onderdeel van de release-QA.

## Geïllustreerde boerderijkaart

De kaart ‘Kom je spelen op de boerderij?’ gebruikt een bewerkte variant van `grafics-examples/boederij.webp`. In de oorspronkelijke tekenstijl zijn vier locaties zichtbaar: stal, veld met tractor, moestuin en kippenhok. De grote tikgebieden sluiten aan op de vier gebieden in de afbeelding; de naamplaatjes zijn ook aantikbaar. De achtergrond schaalt met behoud van beeldverhouding.

Werkelijk uitgevoerd:

- Volledige Xcode-build en testsuite op **iPhone 17, iOS 27.2**: **12 tests geslaagd**, 0 fouten, 0 overgeslagen tests, exitcode 0.
- De bestaande navigatietest opent nu alle vier locaties en keert telkens terug naar de kaart. Beide UI-tests en alle tien unit-tests zijn geslaagd.
- Het screenshot van de kaart is uit het testresultaat geëxporteerd en visueel gecontroleerd op achtergrond, zichtbare locaties en leesbare titel/naamplaatjes. Voorbeeld: `Release/Previews/farm-map.png`.

Resultaatbundle: `/tmp/mkb-farm-map.xcresult`. De uitslag is bevestigd met `xcresulttool get test-results summary`. Herkomst van de afbeelding staat in `Release/ARTWORK.md`.

## Herkenbare dierenillustraties

De generieke vectorfiguren zijn vervangen door acht afzonderlijke, gedetailleerde illustraties. Dezelfde atlas wordt gebruikt op het startscherm, bij voeren en verzorgen en in de geluidsquiz. De dieren worden groter getoond en behouden rustige bewegingen en ruime aanraakvlakken. Zie `Release/ARTWORK.md` voor herkomst en integratie.

Werkelijk uitgevoerd:

- iOS-simulatorbuild met Xcode 27.2: **geslaagd**, exitcode 0.
- Volledige testsuite op **iPhone 17, iOS 27.2**: **12 tests geslaagd**, 0 fouten, 0 overgeslagen tests, exitcode 0. Resultaatbundle: `/tmp/mkb-animal-art.xcresult`; telling bevestigd met `xcresulttool`.
- De navigatie-UI-test doorloopt alle acht dieren en bewaart acht echte screenshots. Alle acht screenshots zijn visueel gecontroleerd op juiste diersoort, uitsnede, grootte en transparante randen. Een blijvend voorbeeld staat in `Release/Previews/animal-feeding.png`.
- De echte dierencontent en atlasmetadata zijn met de Swift-contentloader gecontroleerd: alle acht illustratiereferenties verwijzen naar geldige atlasvakken binnen de afbeelding.

De complete uitkomst is geen fysieke apparaattest of kindergebruikstest. De vorige audio- en spelcontroles blijven hieronder beschreven.

## Echte dieropnamen

De acht boerderijdieren en de vogel gebruiken nu lokaal gebundelde CC0-opnamen. De JSON-soundvelden zijn bestandsreferenties; deze worden niet meer uitgesproken door de synthesizer. Instructies, telwoorden en positieve feedback blijven Nederlandse spraaksynthese gebruiken. Bij voeren volgt de dieropname na de instructie. Bij de quiz herhalen de luidspreker en een fout antwoord dezelfde echte opname. Nieuwe audio, een andere activiteit of achtergrondstatus annuleert zowel de lopende audio als klaarstaande audio.

Werkelijk uitgevoerd:

- `./Scripts/test.sh`: **10 unit-tests geslaagd**, exitcode 0.
- Volledige Xcode-testsuite op **iPhone 17, iOS 27.2**: **12 tests geslaagd** (10 unit-tests, 2 UI-tests), 0 fouten, 0 overgeslagen tests, exitcode 0.
- Nieuwe assettests controleren alle negen WAV-bestanden in de echte appbundle op aanwezigheid, decodeerbaarheid, niet-stil signaal, mono/44,1 kHz, maximale lengte en piekniveau zonder clipping. Bronmanifest en SHA-256 moeten overeenkomen met de bestanden.
- De extra UI-test opent ‘Wie hoor je?’, herhaalt de opname, wisselt rondes en gaat terug naar voeren. Dit is een navigatie-/onderbrekingscontrole; herkenbaarheid en comfort op echte luidsprekers blijven onderdeel van de handmatige QA.
- Bronnen, rechten en bewerkingen: `Release/AUDIO_SOURCES.md` en `Content/audio-sources.json`. Alle negen licentieverwijzingen zijn tijdens import gecontroleerd.

Resultaatbundle: `/tmp/mkb-real-animal-audio.xcresult`; de telling is bevestigd met `xcresulttool get test-results summary`. De actuele build is ook geïnstalleerd op de geopende iPhone Air- en iPhone 17-simulators.

Herhalen:

```sh
xcodebuild -project mijn_kleine_boederij.xcodeproj \
  -scheme MijnKleineBoerderij \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  -parallel-testing-enabled NO CODE_SIGNING_ALLOWED=NO test
```

## Xcode en XCTest: geïnstalleerd en actief

De actieve developer directory is nu `/Applications/Xcode.app/Contents/Developer`. `xcodebuild -version` geeft **Xcode 27.2, build 27B52**. De eerste configuratie is afgerond met `xcodebuild -runFirstLaunch`; `xcodebuild -checkFirstLaunchStatus` eindigt met exitcode 0.

`xcrun --find xctest` vindt de geïnstalleerde testagent. Een los Swift-programma met `import XCTest` is gecompileerd, gelinkt en uitgevoerd: **`XCTest geladen: XCTestCase`**, exitcode 0.

De iOS-simulatorbuild is daadwerkelijk geslaagd, voor arm64 en x86_64:

```sh
xcodebuild -quiet -project mijn_kleine_boederij.xcodeproj \
  -scheme MijnKleineBoerderij -sdk iphonesimulator \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath /tmp/mkb-xcode-build CODE_SIGNING_ALLOWED=NO build
```

De eerste volledige build vond een Swift-typechecktimeout in de berekening van de modderposities. De expressie is opgesplitst in getypeerde rij- en kolomvariabelen; de herhaalde build eindigt met exitcode 0. Deze controle gebruikt geen distributiesigning.

Hetzelfde commando met `build-for-testing` in plaats van `build` is eveneens geslaagd, exitcode 0: zowel **FarmTests** als **FarmUITests** compileren met de iOS SDK en de geïnstalleerde testframeworks. Dit is nog geen uitvoering van de tests in een simulator.

## Navigatie-UI-test: hersteld

Het aangeleverde `.xcresult` bevestigt dat de UI-test op regel 8 geen `farmCanvas` vond. De UI-hiërarchie bevatte wel `farmWorld`: SwiftUI overschreef de identifier die SpriteKit instelde. Het daaropvolgende opvragen van het frame veroorzaakte de tweede fout. De acht unit-tests in die run waren al geslaagd.

SwiftUI beheert nu als enige de identifier `farmWorld`; de test gebruikt dezelfde identifier. SpriteKit blijft de actuele schermtitel als accessibility value aanbieden. De test stopt bij de eerste fout, wacht op iedere schermovergang en berekent tikposities vanuit het midden van het gevonden element, met behoud van de aspect-fit-randen.

Werkelijk uitgevoerd op **iPad (A16), iOS 27.2**: `NavigationTests.testMenuMapAndFeeding` **geslaagd**, 0 fouten, exitcode 0. De test controleert het hoofdmenu, de boerderijkaart, de stal, Dieren voeren en terugkeer naar de kaart. Resultaatbundle: `/tmp/mkb-ui-navigation-ipad.xcresult`.

Vervolgens is de volledige Xcode-testsuite uitgevoerd op **iPhone 17e, iOS 27.2**: **9 tests geslaagd** (8 unit-tests en 1 navigatie-UI-test), 0 fouten, 0 overgeslagen tests, exitcode 0. Hiermee is de navigatie ook bij de smallere iPhone-schermverhouding gecontroleerd. Resultaatbundle: `/tmp/mkb-ui-navigation-iphone.xcresult`. Beide uitslagen zijn met `xcresulttool get test-results summary` bevestigd.

Gericht herhalen:

```sh
xcodebuild -project mijn_kleine_boederij.xcodeproj \
  -scheme MijnKleineBoerderij \
  -destination 'platform=iOS Simulator,name=iPad (A16)' \
  -only-testing:FarmUITests/NavigationTests/testMenuMapAndFeeding \
  -parallel-testing-enabled NO CODE_SIGNING_ALLOWED=NO test
```

Voor de volledige suite: laat `-only-testing:…` weg. Kies `name=iPhone 17e` om de iPhone-run te herhalen. De genoemde resultaatbundles staan in tijdelijke opslag; deze documentatie bevat de gecontroleerde uitkomsten en reproduceerbare testcommando's.

## Unit-tests: opgelost

De acht unit-tests zijn overgezet van XCTest naar Swift Testing, met behoud van alle bestaande controles. Daarmee kunnen ze ook met alleen de Apple Command Line Tools draaien. Het testscript gebruikt de actieve toolchain via `xcrun`, schakelt XCTest voor de unit-suite uit en laadt alleen bij Command Line Tools de aanwezige `TestingMacros`-plugin expliciet. Die plugin wordt door de swiftbuild-backend van deze CLT-versie niet automatisch gevonden. Er zijn geen externe testdependencies nodig.

Uitgevoerd:

```sh
./Scripts/test.sh --scratch-path /tmp/mijn-kleine-boerderij-build
./Scripts/test.sh
```

Resultaat: beide uitvoeringen **8 tests in 1 suite geslaagd**, exitcode 0. Het standaardcommando is ook vanuit een lege `.build`-map gecontroleerd. De tests controleren voedselregels, quizselectie met juiste/foute antwoorden en opeenvolgende rondes, groeifasen en grenswaarden, eiertelling en dubbele drops, snelle poetsbewegingen, tractorbegrenzing/ophalen/afleveren, opslag van instellingen en het weigeren van ongeldige content.

Na het selecteren van Xcode is `./Scripts/test.sh` opnieuw uitgevoerd met de nieuwe toolchain: wederom **8 tests geslaagd**, exitcode 0.

Gebruik voortaan `./Scripts/test.sh` vanuit de projectmap. Het pakket ondersteunt macOS 14+ voor lokale tests en iOS 17+ voor de app. Het script behoudt de standaard SwiftPM-builder en geeft eventuele testfouten via de exitcode door. De unit-suite staat ook in het bestaande Xcode-target **FarmTests**. **FarmUITests** blijft XCTest/XCUIAutomation gebruiken en vereist volledige Xcode en een iOS-simulator.

## Overige verificatie

Werkelijk uitgevoerd:

- `xcodegen generate`: geslaagd; project en schemes aangemaakt.
- `swiftc -frontend -parse App/*.swift Core/*.swift World/*.swift UI/*.swift Tests/*.swift UITests/*.swift`: geslaagd. Dit is syntaxcontrole, geen iOS-typecheck of build.
- `plutil -lint Content/PrivacyInfo.xcprivacy App/Info.plist`: geslaagd.
- Losse Swift-validatie gecompileerd en uitgevoerd met echte JSON-content:

```sh
swiftc -module-cache-path /tmp/farm-swift-cache Core/GameLogic.swift Validation/main.swift -o /tmp/farm-validation
/tmp/farm-validation
```

Uitkomst: **PASS** voor acht dieren, alle voedselcombinaties, volledige groeicyclus, unieke eierverzameling/reset, 32 quizrondes met juiste/foute antwoorden en verschillende opeenvolgende antwoorden, interpolatie van snelle poetsbewegingen, tractorbegrenzing/ophalen/afleveren en opslaan/herladen van voorkeuren.

- Gecontroleerd dat dierencontent, muziek, privacy manifest en asset catalog daadwerkelijk in de Resources-buildfase staan.

## Nog niet uitgevoerd

- Fysieke apparaattests, FPS, geheugenprofiel en kindergebruikstest zijn niet uitgevoerd.

De eerdere XCTest-importfout, `xcode-select`-melding en navigatie-UI-testfout zijn opgelost. Geslaagde simulatorcontroles vervangen geen fysieke apparaattests of begeleide tests met kinderen.
