# Toms Kleine Boederij

Toms Kleine Boederij is een Nederlandstalig, Engelstalig en Spaanstalig boerderijspel voor iPhone en iPad met iOS 17 of nieuwer. De app is gratis te downloaden en Appels vangen is direct speelbaar. Eén eenmalige in-app aankoop ontgrendelt de andere tien spellen. SwiftUI verzorgt het menu en oudergedeelte. SpriteKit rendert de speelwereld.

## Bouwen en starten

Installeer volledige Xcode met iOS SDK en een iOS-simulator. Alleen Command Line Tools zijn niet voldoende.

Als `xcodebuild` meldt dat de actieve developer directory naar `/Library/Developer/CommandLineTools` verwijst, selecteer dan de geïnstalleerde Xcode en rond de eerste configuratie af:

```sh
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
sudo xcodebuild -runFirstLaunch
xcodebuild -version
```

1. Open `TomsLittleFarm.xcodeproj` in Xcode.
2. Kies scheme **TomsLittleFarm** en een iPhone- of iPad-simulator.
3. Start met Cmd-R, test met Cmd-U.
4. Voor een fysiek apparaat: selecteer je Apple Development Team bij Signing & Capabilities. De bundle-ID is `nl.tomsfarm.app`.

Het project is reproduceerbaar met XcodeGen (`brew install xcodegen`):

```sh
xcodegen generate
xcodebuild -project TomsLittleFarm.xcodeproj -scheme TomsLittleFarm -destination 'platform=iOS Simulator,name=iPad (A16)' test
```

Kies een lokaal aanwezige simulator met `xcrun simctl list devices available`. Uploads vereisen de op dat moment door Apple voorgeschreven Xcode/SDK-versie; de minimale runtime blijft iOS 17.

De unit-tests voor de spellogica gebruiken Swift Testing. Ze werken op macOS 14 of nieuwer met Swift 6 en de bijbehorende Apple Command Line Tools; volledige Xcode is hiervoor niet nodig. De minimale iOS-versie van de app blijft 17:

```sh
./Scripts/test.sh
```

Het script schakelt XCTest voor deze unit-suite uit en laadt bij Command Line Tools de aanwezige Swift Testing-macro's expliciet. Dit voorkomt zowel `no such module 'XCTest'` als de ontbrekende `TestingMacros`-plugin bij de hier geïnstalleerde CLT-versie. Het gebruikt de actieve toolchain via `xcrun`, zonder systeembestanden of `xcode-select` te wijzigen. Extra SwiftPM-opties kun je doorgeven, bijvoorbeeld `./Scripts/test.sh --filter GameLogicTests`.

Met een volledige Xcode-installatie werkt ook `swift test --disable-xctest`. Dezelfde unit-suite draait in het Xcode-target **FarmTests**. De aankoop- en hersteltest in **FarmStoreKitTests** gebruikt de lokale StoreKit-configuratie en draait op de iOS-simulator. Swift Testing is Apples framework voor unit-tests; zie [Apples testdocumentatie](https://developer.apple.com/documentation/xcode/testing).

## Aankoop en publicatie

De aankoopknop en ‘Herstel aankopen’ staan achter de ouderpoort. De ontwikkelscheme gebruikt `StoreKitTests/AllGames.storekit` met een testprijs. Configureer in App Store Connect een nieuwe gratis app met bundle-ID `nl.tomslittlefarm.app` en een non-consumable met product-ID `nl.tomslittlefarm.app.allgames`. De app haalt de daadwerkelijke lokale prijs op via StoreKit.

## Spelen

Tik op de grote speelknop en vervolgens een locatie. De stal bevat voeren, verzorgen en geluiden. Iedere activiteit heeft een pijl om terug te keren. Korte geluidjes geven feedback; voeren en wassen beginnen met een vriendelijke hulpvraag.

De boerderijkaart gebruikt een aangepaste versie van `grafics-examples/boederij.webp`, met herkenbare stal, veld, moestuin en kippenhok. Tik op het gebouw, het terrein of het bijbehorende naamplaatje om de locatie te openen.

Elke locatie heeft ook een eigen achtergrond in dezelfde tekenstijl: het stalinterieur bij de dierenactiviteiten, het veld bij de tractor, vier grondbedden in de moestuin en vijf nesten in het kippenhok. De planten, eieren en tractor blijven echte interactieve spelobjecten bovenop deze achtergronden.

- **Voeren:** twaalf dieren, waaronder gans, ezel, hond en kat. De hond krijgt een bot en de kat krijgt vis en een bakje melk. Kies uit vijf wisselende voedingen; alle juiste soorten zijn altijd aanwezig. Sleep het voer naar het dier. Na alle verschillende juiste voedingen schuift automatisch een ander, willekeurig dier binnen.
- **Verzorgen:** luister naar de hulpvraag en gebruik spons, borstel of douche. Na elke afgeronde taak verschijnt een ander dier. De drie gereedschappen komen in willekeurige volgorde aan bod. Snelle bewegingen wissen ook het traject tussen samples.
- **Tractor:** houd de pijl vast. Loslaten stopt. Stop bij de hooibaal om die op te laden en bij de schuur om te lossen. De voortgang blijft opgeslagen. Bij twaalf geloste balen eindigt de ronde.
- **Moestuin:** sleep zaad naar een vak en daarna water. Het plantje groeit in korte stappen. Sleep de rijpe groente naar de mand voor een succesgeluid. Geef de wortel aan het konijn om het te horen knabbelen.
- **Eieren:** luister of de witte of bruine eieren gevraagd worden; de kleur, aantallen en nestposities wisselen per ronde. Sleep alleen die kleur naar de rieten mand. Een verkeerd ei gaat met een zacht foutgeluid terug naar het nest en telt niet mee. Goede eieren krijgen een succesgeluid, worden hardop geteld en verschijnen in de mand. Na één seconde klinkt de vraag naar kleur en aantal; na alle juiste eieren hoor je ‘Goed gedaan’. Na alle gevraagde eieren begint een nieuwe ronde. Bij een totaal van vijftig eieren keert de app terug naar de kaart. Af en toe loopt er een kip door het hok.
- **Geluiden:** luister, tik een dier aan en probeer gerust opnieuw. Een goed antwoord begint automatisch de volgende ronde.

## Architectuur

`Core/GameLogic.swift` bevat Codable-content, voerregels, quizselectie, groeistaten, vuilmasker, eiertelling, tractorstatus en lokale instellingen. Geen afhankelijkheid van SpriteKit. `World/FarmWorldScene.swift` beheert presentatie, input en scene-acties. `AnimalRenderer` en `AnimalArtworkStore` tonen acht afzonderlijke illustraties vanuit één gedeelde textuuratlas plus vier bijpassende transparante PNG-illustraties, met ademanimatie en schaduw. `Content/animal-artwork.json` bepaalt de uitsneden; rendering blijft onafhankelijk van de spelregels. `Core/AudioManager.swift` speelt `AudioCue`-reeksen af: Nederlandse instructies en lokale WAV-opnamen volgen elkaar op. Een nieuwe instructie onderbreekt de vorige reeks; late callbacks kunnen die niet hervatten. Audio stopt bij achtergrondstatus.

De activiteit heeft een expliciete speel-/feedbackfase en afzonderlijke domeinstaten. Groeien verloopt via `empty → planted → watered → growing → ready → harvested → empty`. Tractorpositie is begrensd; het rechte pad voorkomt vastlopen. De quiz doorloopt dieren deterministisch, met wisselende antwoordposities; zo zijn rondes reproduceerbaar testbaar. Voortgang is alleen in het geheugen; voorkeuren en laatst gekozen activiteit staan in UserDefaults.

De wereld gebruikt een 1024×640 canvas met aspect-fit, zonder vervorming. Op andere schermverhoudingen kunnen rustige randen verschijnen. Hoofdknoppen zijn 78 canvaspunten hoog. Test de fysieke maat en safe areas op de kleinste ondersteunde iPhone voor release.

## Status en grenzen

De elf spellen, de kaart, het oudergedeelte en de lokale StoreKit-test zijn opgenomen in het project. Het gegenereerde Xcode-project is meegeleverd.

De twaalf boerderijdieren en de vogel hebben echte, lokaal gebundelde opnamen onder CC0 1.0. Bij het konijn hoor je knabbelen. Foute quizantwoorden krijgen een zacht foutgeluid. De bestanden zijn kort, mono en begrensd tot −6 dBFS piekniveau. Zie `Release/AUDIO_SOURCES.md` en `Content/audio-sources.json` voor makers, bronlinks, bewerkingen en controlesommen. Downloads zijn tijdens het spelen niet nodig.

De oorspronkelijke acht dieren en het vogeltje zijn originele, digitaal gegenereerde cartoondieren in dezelfde stijl als de boerderijkaart: ronde vormen, vlakke kleuren en donkere contouren. Gans, ezel, hond en kat zijn opnieuw getekend aan de hand van de voorbeelden in `grafics-examples`, met dezelfde contouren, kleuren en gezichten als de bestaande dieren. Voeren, verzorgen en de geluidsquiz gebruiken dezelfde renderer voor alle twaalf dieren. Herkomst en atlasindeling staan in `Release/ARTWORK.md`. De 27 gebruikte spraakopnamen worden afgespeeld uit lokale MP3-opnamen in `voices/`. De app heeft hiervoor geen systeemstem of internet nodig. Zie [vocals.md](vocals.md) voor het overzicht per scherm.

Nog niet gerealiseerd: complete illustraties voor de omgeving en gereedschappen, afzonderlijke sorteervakken voor eierkleuren, onafhankelijke keuze van groentesoort (ieder vak heeft een vaste groente), panbare grote kaart, uitgebreide toegankelijkheid voor SpriteKit-objecten en volledige apparaatspecifieke polish. `activities.json` is een contentoverzicht; de kaartindeling staat vooralsnog in Swift. Voortgang hoeft niets te ontgrendelen.

Voor de oorspronkelijke app werden op 17 november 2026 de volgende controles uitgevoerd met Xcode 27.2: de simulatorbuild slaagt, alle 28 unit- en audiocontenttests en 12 verschillende UI-tests slagen op iPhone 17 (iOS 27.2). Bij de eerdere import is ook de navigatie op iPad (A16) gecontroleerd. Zie `Release/VALIDATION.md`. Luisteren en testen op fysieke apparaten blijven nodig vóór publicatie.

## Handmatige QA

Test alle activiteiten op kleinste iPhone en grootste iPad, snelle en gelijktijdige aanrakingen, onderbreking tijdens slepen, schermvergrendeling, stilteschakelaar, vliegtuigmodus, 30 minuten wisselen tussen scenes en geheugengebruik/FPS via Instruments. Test de UI-navigatie in een landscape-simulator. Laat kinderen van 3–5 jaar onder begeleiding zonder teksthulp de bediening proberen; observeer herkenbaarheid van dieren, raakvlakken, instructies en vriendelijkheid van feedback. Verminder daarna waar nodig visuele en auditieve druk.

Zie [schermbeschrijving.md](schermbeschrijving.md) voor de specificaties per spel en `Release/` voor privacy, metadata en de publicatiechecklist.

## Aanpassingen 17 november 2026

Het startmenu en de kaart begroeten na twee seconden en herhalen dit iedere negentig seconden zolang het scherm open is. De boer zwaait af en toe. Voeren en wassen gebruiken een korte hulpvraag en na vijf seconden een diergeluid; wisselen van dier bij voeren schuift met een veeggeluid. Verzorgingsgereedschap heeft eigen spons-, borstel- en douchegeluiden. De overige activiteiten starten zonder gesproken uitleg, behalve de eenmalige quizvraag en de vraag in het kippenhok na één seconde. Succes en vergissingen krijgen zachte lokale effecten. In het kippenhok klinkt de achtergrondmuziek met af en toe een kip. De moestuin speelt een groeigeluid en het appelveld heeft bosjes, gras en grondschaduw. Het appicoon toont de rode schuur met koe uit de stijl van de kaart.

### Aanvullende verbeteringen

De tekstbalken van kaart, stal, voeren, quiz, tractor, tuin, kippenhok en appelveld vervagen vanaf vier seconden; wassen heeft geen tekstbalk. Op de kaart vliegt een vogel. Bij terugkeer naar de kaart begint de begroetingstimer opnieuw op tien seconden. Bij voeren en verzorgen klinkt vijf seconden na een nieuw dier de dieropname, daarna iedere negentig seconden. Na drie minuten zonder aanraking wordt de hulpvraag herhaald. Verzorgingsvragen noemen de gevraagde handeling: wassen, borstelen of douchen. Het appelveld toont geen fouttekst en een bezoekend dier eet alle gevallen appels voordat het vertrekt. Het geluid bij dierwissels komt uit het lokaal aangeleverde bestand `mixkit-robot-positive-item-acquired-3205.wav`; herkomst en verwerking staan in `Release/AUDIO_SOURCES.md`.
