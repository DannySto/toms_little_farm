# Releasechecklist — gecontroleerde bronnen op 15 november 2026

Apple bepaalt toelating; deze checklist is geen goedkeuring.

- [ ] Installeer volledige Xcode; compileer, voer unit- en UI-tests uit en archiveer met geldige distributiesigning.
- [ ] Controleer opnieuw [SDK-uploadvereisten](https://developer.apple.com/news/upcoming-requirements/). Sinds 28 april 2026 verlangt Apple voor iOS-uploads Xcode 26 of nieuwer met iOS 26 SDK of nieuwer. Controleer deze eis opnieuw op de uploaddag.
- [ ] Lees [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/), met name 1.3, 2.1 en 5.1.4, en [Kids Category](https://developer.apple.com/kids/).
- [ ] Selecteer Kinderen, 5 jaar en jonger; vul de actuele leeftijdsvragenlijst eerlijk in. Leeftijdsclassificatie wordt door App Store Connect bepaald.
- [ ] Controleer dat er geen advertenties, tracking, aankopen of externe links zijn. De ouderpoort beschermt instellingen; voeg geen externe links toe zonder aanvullende toetsing van de poort.
- [x] Vervang nagebootste dierengeluiden door echte lokaal gebundelde opnamen. Negen CC0-opnamen, makers, bronlinks, bewerkingen en controlesommen staan in `Content/audio-sources.json` en `Release/AUDIO_SOURCES.md`.
- [ ] Vervang Nederlandse instructies, feedback en telwoorden door lokale opnamen en werk de tractortoeter af. Dierenillustraties zijn origineel gegenereerd; herkomst en integratie staan in `Release/ARTWORK.md`. Icoon en procedurele muziek zijn in dit project gemaakt.
- [ ] Test volledige offline werking op een apparaat zonder gedownloade Nederlandse stem.
- [ ] Voer README-handmatige QA en kindergebruikstest uit; controleer kleine iPhones, safe areas en multi-touch. Controleer prestaties met Instruments.
- [ ] Controleer privacy manifest (UserDefaults: CA92.1) tegen werkelijk API-gebruik en Apples actuele lijst. Beantwoord App Privacy volgens het uiteindelijke binaire bestand.
- [ ] Laat uitgever privacytekst, contact, supportpagina, auteursrecht en publieke privacy-URL afronden.
- [x] Maak screenshots op iPhone 17 Pro Max en iPad Pro 13 inch en een iPhone-appvoorvertoning volgens de actuele mediaformaten. Zie [de uploadmedia](AppStore/README.md).
- [ ] Upload de media in App Store Connect en controleer de verwerking en het gekozen posterframe.
- [ ] Controleer app-icoon op echte apparaten, producttekst, Nederlandse lokalisatie en Belgische beschikbaarheid.
- [ ] Regel Apple Developer-account, bundle ID, team, certificaten, betaalde-appovereenkomst, belasting/bankgegevens en eventuele EU-handelaargegevens.
- [ ] Stel prijs, distributiegebieden en reviewinformatie in. Leg de ouderpoort uit aan App Review (zeven maal acht = 56).
- [ ] Test via TestFlight, los problemen op en dien handmatig in. Claim pas goedkeuring na Apple-besluit.
