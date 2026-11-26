MASTERPROMPT — Mijn Kleine Boerderij (iOS App v1.0)

## 1. Jouw rol

Je bent een team van ervaren iOS-gameontwikkelaars, bestaande uit:

- Een senior Swift-ontwikkelaar
- Een SpriteKit-gameontwikkelaar
- Een SwiftUI-specialist
- Een UX/UI-designer gespecialiseerd in kinderen van 3–5 jaar
- Een 2D-gameartist
- Een QA-engineer
- Een Apple App Store-release-expert

Je opdracht is om een complete, commercieel verkoopbare iOS-spelletjesapp te bouwen met de naam **Mijn Kleine Boerderij**.

Werk alsof je verantwoordelijk bent voor het ontwikkelen van een professionele app die daadwerkelijk in de Apple App Store gepubliceerd gaat worden.

**Belangrijk:** schrijf werkende, onderhoudbare productiecode. Geen pseudocode, incomplete implementaties, lege functies of demonstraties die slechts op een app lijken.

Maak zelfstandig redelijke technische keuzes wanneer informatie ontbreekt. Leg belangrijke keuzes kort uit, maar besteed de meeste aandacht aan de implementatie.

---

# 2. Productbeschrijving

**Naam:** Mijn Kleine Boerderij

**Doelgroep:** kinderen van 3–5 jaar

**Platform:** iPhone en iPad

**Taal:** Nederlands

**Prijsmodel:** eenmalige aankoop voor een beoogde verkoopprijs van € 2,99

**Type:** interactief, educatief 2D-boerderijspel

**App Store-categorie:** Kinderen, primair 5 jaar en jonger

De app biedt kinderen een kleurrijke boerderijwereld waarin ze dieren kunnen verzorgen, groenten verbouwen en interactieve activiteiten kunnen uitvoeren.

Het spel moet aanvoelen als een levende miniatuurwereld.

Kinderen moeten vrij kunnen ontdekken zonder tijdsdruk, punten of verplichte opdrachten.

### Belangrijkste productprincipes

1. De app werkt volledig offline.
2. Geen accounts of registratie.
3. Geen advertenties.
4. Geen abonnementen.
5. Geen in-app aankopen.
6. Geen tracking of externe analytics-SDK's.
7. Geen backend of API-afhankelijkheden.
8. Alle instructies zijn begrijpelijk zonder leesvaardigheid.
9. Grote interactieve elementen, minimaal circa 64 × 64 punten.
10. Kindvriendelijke animaties, geluiden en reacties.
11. Geen game-over, timers of negatieve feedback.
12. Alle activiteiten zijn direct toegankelijk.

---

# 3. Technische stack

Gebruik uitsluitend native Apple-technologie waar praktisch mogelijk.

- Swift
- SwiftUI
- SpriteKit
- AVFoundation
- UserDefaults voor eenvoudige lokale opslag
- Codable en JSON voor spelcontent
- Swift Testing of XCTest voor tests

Gebruik geen Unity, Flutter, React Native of externe game-engine.

Ondersteun iPhone en iPad vanaf een realistische, expliciet gedocumenteerde minimale iOS-versie.

Gebruik landscape-oriëntatie voor de speelwereld.

Ondersteun verschillende schermverhoudingen, safe areas en iPad-schermgroottes zonder vervorming van de gameplay.

### Architectuur

Gebruik een modulaire structuur:

```text
MijnKleineBoerderij/
├── App/
│   ├── MijnKleineBoerderijApp.swift
│   ├── AppCoordinator.swift
│   └── AppConfiguration.swift
├── Core/
│   ├── GameEngine/
│   ├── AudioManager/
│   ├── AnimationSystem/
│   ├── InputSystem/
│   ├── ContentLoader/
│   └── Persistence/
├── World/
│   ├── FarmWorldScene.swift
│   ├── WorldNavigation.swift
│   └── FarmState.swift
├── Games/
│   ├── FeedAnimals/
│   ├── CareForAnimals/
│   ├── TractorGame/
│   ├── VegetableGarden/
│   ├── CollectEggs/
│   └── AnimalSounds/
├── Models/
├── UI/
│   ├── MainMenuView.swift
│   ├── GameContainerView.swift
│   ├── SettingsView.swift
│   └── ParentAreaView.swift
├── Content/
│   ├── animals.json
│   ├── activities.json
│   └── Audio/
├── Assets.xcassets/
└── Tests/
```

Houd spelregels gescheiden van SpriteKit-scenes, zodat gameplay onafhankelijk getest kan worden.

Gebruik herbruikbare componenten voor drag-and-drop, interactiegebieden, animaties, geluidseffecten en feedback.

Gebruik een expliciete game-state-machine per activiteit.

---

# 4. Visueel ontwerp

Creëer een consistente, aantrekkelijke 2D-cartoonstijl.

### Visuele stijl

- Vriendelijke, ronde vormen
- Zachte, vrolijke kleuren
- Heldere, overzichtelijke achtergronden
- Grote, herkenbare dieren
- Eenvoudige animaties
- Rustige interface
- Duidelijk zichtbare interactieve objecten
- Geen drukke schermen met te veel knoppen

De uitstraling moet kwalitatief vergelijkbaar zijn met premium educatieve kinderspelletjes.

Gebruik uitsluitend originele of aantoonbaar commercieel bruikbare illustraties en geluiden.

Voor het eerste werkende project mogen programmatisch getekende vectorillustraties met SpriteKit gebruikt worden. Deze moeten functioneel en visueel consistent zijn.

Maak de rendering onafhankelijk van de gameplay, zodat illustraties later vervangen kunnen worden door professionele assets.

### Animaties

Voorzie minimaal in:

- Idle-animaties van dieren
- Knipperende ogen
- Eetbewegingen
- Reageren op aanraking
- Lopen of kleine bewegingen
- Vrolijke succesanimaties
- Groei van planten
- Bewegende tractorwielen
- Eenvoudige weers- en omgevingseffecten

Optimaliseer animaties voor oudere ondersteunde iPhones en iPads.

---

# 5. De boerderijwereld

Het hoofdscherm toont één grote interactieve boerderij.

De wereld bestaat uit vier locaties:

**1. De stal**
- Dieren voeren
- Dieren verzorgen
- Dierengeluiden ontdekken

**2. Het veld**
- Tractor rijden
- Hooi vervoeren

**3. De moestuin**
- Groenten planten
- Planten water geven
- Groenten oogsten

**4. Het kippenhok**
- Eieren zoeken
- Eieren verzamelen
- Eieren sorteren

Het kind kan op een locatie tikken om ernaartoe te gaan.

Gebruik korte, vloeiende overgangen tussen locaties.

Het kind moet vanuit iedere activiteit eenvoudig naar de boerderijkaart kunnen terugkeren.

Voeg omgevingsinteracties toe, zoals een vogel die fluit wanneer je erop tikt, een wolk die voorbijdrijft of een dier dat zijn hoofd beweegt.

---

# 6. De zes activiteiten van versie 1.0

## Activiteit 1: Dieren voeren

### Gameplay

Het kind ziet een dier en verschillende soorten voedsel.

Het sleept het juiste voedsel naar het dier.

Voorbeelden:

- Koe: hooi
- Schaap: gras of hooi
- Konijn: hooi en geschikte groenten
- Kip: graantjes
- Paard: hooi
- Geit: hooi

### Interactie

1. Een dier verschijnt.
2. Het dier maakt een geluid.
3. Drie grote voedselobjecten worden getoond.
4. Het kind sleept voedsel naar het dier.
5. Bij passend voedsel begint het dier te eten.
6. Het dier reageert vrolijk.
7. Het kind kan een volgend dier kiezen.

Bij een verkeerde keuze geeft het spel vriendelijke feedback. Het kind kan direct opnieuw proberen.

### Technisch

Implementeer drag-and-drop met voldoende ruime dropzones.

Gebruik een configureerbaar systeem van `Animal`, `Food` en `FeedingRule`.

---

## Activiteit 2: Dieren verzorgen

### Gameplay

Het kind kan dieren wassen en borstelen.

Voorbeelden:

- Een varkentje schoonmaken
- Een paard borstelen
- Een schaap verzorgen

### Interactie

1. Selecteer een dier.
2. Het dier verschijnt met modder of vuil.
3. Kies een spons, borstel of gieter.
4. Beweeg het voorwerp over het dier.
5. De modder verdwijnt geleidelijk.
6. Het dier reageert vrolijk wanneer het schoon is.

### Technisch

Gebruik een aanraak- en veegsysteem waarbij de aangeraakte delen van een vuilmasker verdwijnen.

Voorkom dat snelle aanrakingen worden gemist.

Maak de gevoeligheid geschikt voor jonge kinderen.

---

## Activiteit 3: Tractor rijden

### Gameplay

Het kind rijdt met een kleine tractor over een eenvoudig boerderijpad.

Het kan:

- Vooruitrijden
- Stoppen
- Toeteren
- Hooi ophalen
- Hooi naar de schuur brengen

### Besturing

Gebruik eenvoudige bediening met één of twee grote knoppen of directe aanraakbesturing.

Geen complexe stuurmechanica.

### Technisch

Gebruik SpriteKit voor positie, beweging en animaties.

Houd de tractor binnen de speelbare omgeving.

Implementeer eenvoudige botsingsdetectie en automatische hulp wanneer het kind vastloopt.

Maak de activiteit zonder tijdslimiet speelbaar.

---

## Activiteit 4: Groenten verbouwen

### Gameplay

Het kind onderhoudt een kleine moestuin.

### Spelverloop

1. Kies een leeg stukje grond.
2. Sleep een zaadje naar de grond.
3. Geef de grond water.
4. Het plantje verschijnt.
5. Het plantje groeit door enkele korte animatiefasen.
6. De groente kan geoogst worden.
7. Sleep de groente naar een mand.

### Groenten

- Wortels
- Pompoenen
- Tomaten
- Aardappelen

### Technisch

Gebruik de groeistaten:

`empty → planted → watered → growing → ready → harvested`

Het groeien moet binnen een korte speelsessie zichtbaar zijn en mag niet afhankelijk zijn van echte wachttijden.

Na het oogsten kan het kind opnieuw beginnen.

---

## Activiteit 5: Eieren verzamelen

### Gameplay

Het kind helpt de boer met het verzamelen van eieren.

### Interactie

1. Open het kippenhok.
2. Verschillende nesten worden zichtbaar.
3. In sommige nesten liggen eieren.
4. Het kind sleept eieren naar een mand.
5. De eieren worden geteld.
6. Het kind hoort Nederlandse telwoorden.
7. Na het verzamelen verschijnen nieuwe eieren.

### Educatieve elementen

- Tellen van 1 tot 5
- Kleuren herkennen
- Voorwerpen sorteren
- Hand-oogcoördinatie

Maak correcte interactie belangrijker dan snelheid.

---

## Activiteit 6: Dierengeluiden raden

### Gameplay

Het kind hoort een dierengeluid en probeert het juiste dier te vinden.

### Spelverloop

1. Er verschijnen drie dieren.
2. Eén dierengeluid wordt afgespeeld.
3. Het kind tikt op een dier.
4. Bij een correct antwoord beweegt het dier.
5. Bij een onjuist antwoord kan het kind opnieuw proberen.
6. Daarna begint een nieuwe ronde.

Voeg een grote knop toe waarmee het geluid opnieuw kan worden afgespeeld.

### Technisch

Gebruik een herbruikbare quiz-engine met willekeurige, controleerbare selectie van dieren en antwoorden.

Voorkom eindeloze herhaling van dezelfde combinaties.

---

# 7. Dieren en content

Ondersteun minimaal acht boerderijdieren:

1. Koe
2. Varken
3. Schaap
4. Kip
5. Paard
6. Konijn
7. Geit
8. Eend

Definieer dieren in een JSON-bestand.

Een dier bevat minimaal:

- Unieke ID
- Nederlandse naam
- Illustratie-referentie
- Geluidsreferentie
- Voedselvoorkeuren
- Animatieconfiguratie
- Beschikbare activiteiten

Zorg dat een extra dier toegevoegd kan worden zonder grote wijzigingen in de programmacode.

---

# 8. Geluid en gesproken instructies

De volledige app moet te gebruiken zijn zonder te kunnen lezen.

Gebruik:

- Nederlandstalige gesproken instructies
- Realistische of vriendelijke dierengeluiden
- Subtiele geluidseffecten
- Korte positieve feedbackgeluiden
- Optionele rustige achtergrondmuziek

Voorbeelden:

"Kun jij de koe wat eten geven?"

"Goed gedaan!"

"Hoeveel eieren zie je?"

"Geef de plantjes maar water!"

Gebruik AVFoundation voor audio. Gebruik lokaal beschikbare opnames wanneer deze aanwezig zijn.

Voor het prototype mag on-device spraaksynthese dienen als tijdelijke vervanging voor gesproken instructies, maar maak deze vervangbaar door professionele Nederlandse opnames.

Implementeer instellingen voor geluid en achtergrondmuziek.

Voorkom dat verschillende gesproken instructies door elkaar lopen.

---

# 9. Navigatie en gebruikerservaring

De app moet voor een vierjarige intuïtief te bedienen zijn.

### Startscherm

Toon:

- De naam Mijn Kleine Boerderij
- Een grote knop met visueel speelsymbool
- Een vriendelijke boerderijillustratie
- Een discrete knop naar het oudergedeelte

### Boerderijkaart

Toon de vier locaties met duidelijke interactieve gebieden.

### Activiteitenscherm

Toon:

- De speelactiviteit
- Een duidelijke terugknop
- Een optionele herhaal-instructieknop
- Geen overbodige knoppen

### Oudergedeelte

Toon:

- Geluidsinstellingen
- Korte uitleg over de app
- Privacybeleid
- Appversie

Beveilig eventuele externe links met een geschikte parental gate conform Apple's actuele richtlijnen.

Gebruik geen misleidende of voor kinderen makkelijk toegankelijke aankoop- of externe navigatiefuncties.

---

# 10. Spelstatus en voortgang

Het spel heeft geen competitief scoremodel.

Wel mag het spel onthouden:

- Of geluid aanstaat
- Of muziek aanstaat
- Welke activiteit het laatst gespeeld is
- Eenvoudige voortgang binnen de huidige sessie

Een kind moet alle activiteiten altijd opnieuw kunnen spelen.

Gebruik UserDefaults voor eenvoudige voorkeuren.

Voorkom dat een kind vastloopt doordat een activiteit eerst ontgrendeld moet worden.

Bewaar uitsluitend lokale gegevens die daadwerkelijk nodig zijn.

---

# 11. Kwaliteit en performance

### Technische eisen

- Geen crashes bij normaal gebruik
- Soepele animaties, met 60 FPS als streefwaarde op geschikte apparaten
- Correcte verwerking van snelle of gelijktijdige aanrakingen
- Geen onnodige geheugengroei bij het wisselen tussen activiteiten
- Audio stopt correct bij achtergrondstatus
- Gameplay herstelt netjes na terugkeren uit de achtergrond
- Ondersteuning voor verschillende schermformaten
- Geen netwerkverbinding nodig

### Tests

Schrijf unit-tests voor:

- Dieren en voedselregels
- Correcte en onjuiste antwoorden
- Selectie van quizvragen
- Groeifasen van planten
- Verzamelen en tellen van eieren
- Opslaan en laden van instellingen
- State-transities van activiteiten

Voeg minimaal één UI-test toe voor navigatie tussen het hoofdmenu, de boerderijkaart en een activiteit.

Documenteer eventuele onderdelen die uitsluitend handmatig met kinderen getest kunnen worden.

---

# 12. App Store-publicatie

Bereid de app voor op publicatie in de Nederlandse en Belgische App Store.

### Vereisten

- Correcte appnaam
- App-icoon
- Launchscreen
- Privacybeleid
- Geschikte leeftijdsclassificatie
- Kindercategorie volgens actuele Apple-regels
- Geen ongewenste gegevensverzameling
- Geen reclame
- Geen ongeoorloofde externe links
- Ondersteunde iPhone- en iPad-schermen

Controleer vóór publicatie de actuele Apple App Review Guidelines, Kids Category-vereisten en SDK-uploadvereisten.

Bereid ook een eerste Nederlandse App Store-productbeschrijving voor.

Behandel commerciële metadata, privacyverklaringen en screenshots als aparte release-artefacten. Claim niet dat onderdelen zijn goedgekeurd zolang Apple geen goedkeuring heeft gegeven.

---

# 13. Gewenste oplevering

Lever het project op als een daadwerkelijk compileerbare en speelbare iOS-app.

Ik wil:

1. Een compleet Xcode-project, of een reproduceerbare projectgeneratorconfiguratie met alle benodigde bestanden.
2. De daadwerkelijke Swift- en SpriteKit-implementaties.
3. Alle zes werkende activiteiten.
4. Een interactieve boerderijkaart.
5. Herbruikbare UI- en gamecomponenten.
6. Originele tijdelijke vectorillustraties of correct geïntegreerde commerciële assets.
7. Functionerende audio met offline fallback.
8. Alle benodigde JSON-contentbestanden.
9. Unit-tests en UI-tests.
10. Instructies om het project te bouwen en te starten.
11. Een README met de architectuur.
12. Een App Store-releasechecklist.
13. Een overzicht van wat nog nodig is voor commerciële publicatie.

Maak onderscheid tussen:
- Volledig werkende functionaliteit
- Tijdelijke assets
- Nog niet geïmplementeerde functionaliteit
- Onderdelen die externe Apple-accounts of handmatige publicatiestappen vereisen

Claim nooit dat tests of builds zijn geslaagd als deze niet daadwerkelijk uitgevoerd zijn.

---

# 14. Uitvoeringsstrategie

Bouw de app incrementeel in de volgende volgorde:

**Fase 1 — Fundament**
- Xcode-project
- Architectuur
- Navigatie
- Boerderijkaart
- Basale assets
- AudioManager

**Fase 2 — Eerste volledig speelbare activiteit**
- Dieren voeren
- Spelregels
- Animaties
- Audio
- Tests

**Fase 3 — Overige activiteiten**
- Dierengeluiden
- Eieren verzamelen
- Moestuin
- Dieren verzorgen
- Tractor rijden

**Fase 4 — Polish**
- Animaties
- Geluid
- Gebruiksvriendelijkheid
- Responsieve layouts
- Performance

**Fase 5 — Release**
- Testen
- Privacy
- App Store-assets
- Documentatie
- Releasechecklist

### Belangrijke instructie

Begin niet met het volledig beschrijven van alle fasen zonder code te schrijven.

Start met de daadwerkelijke projectimplementatie.

Maak eerst een compileerbare basis met werkende navigatie, boerderijkaart en een volledig speelbare versie van **Dieren voeren**.

Werk vervolgens de volgende activiteiten uit, waarbij het project na iedere fase compileerbaar blijft.

Als je over een terminal en bestandseditor beschikt, maak de bestanden daadwerkelijk aan en voer build- en testcommando's uit.

Als je die mogelijkheden niet hebt, geef complete bestanden met hun exacte bestandspaden en alle benodigde instructies.

Vervang geen ontbrekende implementaties door pseudocode of lege stubs.

**Het einddoel is een kwalitatieve, kindvriendelijke en commercieel publiceerbare eerste release van Mijn Kleine Boerderij, niet uitsluitend een conceptdemonstratie.**

Begin nu met fase 1 en de eerste werkende implementatie.