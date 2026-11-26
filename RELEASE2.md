# Bouwprompt voor release 2 van Mijn Kleine Boerderij

## Opdracht

Breid de bestaande iOS-app **Mijn Kleine Boerderij** uit met een tweede boerderijkaart en vier speelbare activiteiten voor kinderen van 3–5 jaar. Werk verder in de huidige SwiftUI- en SpriteKit-code. Gebruik bestaande patronen voor kaartnavigatie, aanraakbediening, animaties, geluid, taal en toegankelijkheid waar die geschikt zijn. De vier nieuwe spellen zijn direct beschikbaar en kunnen in elke volgorde worden gespeeld.

## Tweede boerderijkaart

Gebruik [FarmMapEastConcept.png](grafics-examples/FarmMapEastConcept.png) als visuele basis voor de tweede kaart. Neem de achtergrond op in de app-assets. Plaats de tweede kaart rechts van de hoofdkaart. Laat de zandpaden visueel op elkaar aansluiten bij de overgang, met behoud van de bestaande herkenningspunten.

- Open de tweede kaart via een swipe naar rechts op de hoofdkaart of via een zichtbare rechterpijl. Toon een linkerpijl op de tweede kaart en gebruik een swipe naar links om terug te keren.
- Laat een korte tik op een speelplek het bijbehorende spel openen. Herken horizontale swipes op de kaarten, zodat sleepbewegingen in de spellen de kaartwisseling niet activeren.
- Maak de vier speelplekken van links naar rechts herkenbaar en ruim aantikbaar. Gebruik het dierenweitje voor **Jong en oud**, de struik met hooibaal en emmer voor **Waar is het konijn?**, het schapenhek voor **Maak het hek dicht** en de sloot voor **Help de eendjes oversteken**.
- Laat de terugknop in elk nieuw spel teruggaan naar de tweede kaart. Zorg dat de oorspronkelijke spellen bereikbaar blijven via de hoofdkaart.
- Houd pijlen, labels en aanraakgebieden los van de illustratie, zodat ze in beide talen werken en op iPhone en iPad goed passen.

## Spellen

### Jong en oud · Match the baby animals

Toon volwassen boerderijdieren en hun kleintjes. Laat het kind een kleintje naar de juiste ouder slepen. Begin met minstens drie paren, waaronder kip en kuiken, koe en kalf en schaap en lam.

- Bij een juiste match gaat het kleintje bij de ouder staan. Laat ze elkaar begroeten met een korte animatie en een passend geluid.
- Bij een verkeerde match keert het kleintje rustig terug naar zijn plek. Het kind kan meteen opnieuw proberen.
- Bied na alle juiste matches een nieuwe ronde aan en wissel de plaats van de paren.

### Waar is het konijn? · Where’s the bunny?

Laat het kind op een struik, hooibaal of omgekeerde emmer tikken om het konijn te zoeken. Soms steken er vóór de tik konijnenoren uit als visuele hint.

- Verstop het konijn op één plek per ronde. Wissel de plek tussen rondes.
- Laat bij een andere plek een korte, grappige verrassing zien, bijvoorbeeld een lieveheersbeestje dat wegvliegt. De overige plekken blijven aantikbaar.
- Laat het gevonden konijn tevoorschijn huppelen. Bied daarna een nieuwe ronde aan.

### Maak het hek dicht · Fix the fence

Toon een hek voor de schapenwei met twee ontbrekende planken. Leg de losse planken duidelijk zichtbaar binnen handbereik.

- Laat het kind de planken naar de open plekken slepen. Klik een plank vast als die dicht genoeg bij een vrije plek wordt losgelaten.
- Laat een plank bij een ongeschikte plaats rustig teruggaan. Voorkom dat twee planken dezelfde plek bezetten.
- Laat de wachtende schapen via de ingang de wei in huppelen zodra het hek compleet is. Bied daarna een nieuwe ronde aan.

### Help de eendjes oversteken · Help the ducklings cross

Toon een ondiepe sloot, eendjes die op de oever wachten en losse stapstenen die het kind kan slepen.

- Laat het kind stenen op herkenbare plekken in de sloot leggen en weer verplaatsen zolang de eendjes wachten. Laat een steen rustig teruggaan als die buiten een geldige plek terechtkomt.
- Ondersteun minstens twee verschillende geldige routes. Controleer op een aaneengesloten reeks bereikbare stapstenen van de ene oever naar de andere.
- Laat de eendjes de werkelijk gelegde route één voor één volgen zodra die compleet is. Een onvolledige route blijft aanpasbaar. Bied na de oversteek een nieuwe ronde aan.

## Taal, audio en bediening

- Gebruik de bestaande keuze **Automatisch (regio)**, **Nederlands** en **English**. Vertaal spelnamen, instructies, feedback en VoiceOver-labels. Een taalwissel moet ook op de tweede kaart en in de spellen direct doorwerken.
- Gebruik korte, vriendelijke instructies die het kind met de illustratie en handeling kan begrijpen. Hergebruik passende diergeluiden en feedback. Koppel nieuwe gesproken instructies aan eigen opnames in `voices/` en `voices/en/` zodra die beschikbaar zijn. Houd per nieuwe opname bij welke bestandsnaam en tekst in beide talen nodig zijn. Gebruik bij ontbrekende opnames zichtbare of bestaande passende feedback, en respecteer de geluidsinstellingen.
- Gebruik ruime aanraakgebieden, duidelijke animaties en rustige feedback. Bied voor sleepacties ook een toegankelijke manier om een voorwerp te kiezen en daarna de bestemming te activeren.
- Laat kinderen opnieuw proberen, herhalen of teruggaan wanneer ze willen. Gebruik geen tijdslimieten, scores, ranglijsten of verplichte volgorde.

## Acceptatiecriteria

1. De tweede kaart opent zowel via de rechterpijl als via een swipe naar rechts. De linkerpijl en swipe naar links brengen het kind terug naar de hoofdkaart.
2. Alle vier de speelplekken openen het juiste spel. Vanuit elk nieuw spel keert het kind terug naar de tweede kaart.
3. Elk spel werkt van uitleg tot succesanimatie en kan opnieuw worden gespeeld. Verkeerde acties en herhaalde tikken zetten het spel niet vast.
4. Twee verschillende zelfgelegde routes brengen de eendjes over de sloot. De animatie volgt in beide gevallen de daadwerkelijk gelegde stenen.
5. Teksten, toegankelijke labels en beschikbare gesproken instructies gebruiken de gekozen taal. Controleer beide talen en controleer dat uitgeschakeld geluid stil blijft.
6. Controleer de indeling en bediening op een iPhone- en iPad-simulator in de ondersteunde oriëntaties. Draai de bestaande tests en voeg gerichte regressietests toe voor kaartnavigatie en nieuwe spelregels, waaronder de routecontrole voor de eendjes.

Lever de werkende appwijzigingen, gebruikte assets en testresultaten op. Vermeld welke eigen stemopnames eventueel nog ontbreken en publiceer de release alleen op apart verzoek.
