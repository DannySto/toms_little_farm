# Bronnen van de dieropnamen

De dertien dier- en vogelopnamen zijn door de makers op Freesound en BigSoundBank gepubliceerd onder [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). De bronpagina en licentieverwijzing zijn tijdens de imports op 15 en 17 november 2026 gecontroleerd. De app speelt de gebundelde bestanden volledig offline af.

| Dier | Bestand | Maker en bron | Duur |
| --- | --- | --- | --- |
| Koe | `cow.wav` | [calebmills99 — COW_MOO](https://freesound.org/people/calebmills99/sounds/867553/) | 5.39 s |
| Varken | `pig.wav` | [JarredGibb — Pig - Grunt 1 - 96kHz.wav](https://freesound.org/people/JarredGibb/sounds/233169/) | 1.02 s |
| Schaap | `sheep.wav` | [michaelperfect — Sheep baaing 1 - Norwegian sheep expressing itself concisely](https://freesound.org/people/michaelperfect/sounds/710296/) | 1.10 s |
| Kip | `chicken.wav` | [D4XX — Chicken](https://freesound.org/people/D4XX/sounds/607245/) | 1.92 s |
| Paard | `horse.wav` | [Salsero_classic — Renill de cavall / Horse Neigh](https://freesound.org/people/Salsero_classic/sounds/826753/) | 2.07 s |
| Konijn (knabbelen) | `rabbit.wav` | [BeeProductive — rabbit eating.wav](https://freesound.org/people/BeeProductive/sounds/380890/) | 4.00 s |
| Geit | `goat.wav` | [TheKingOfGeeks360 — Goats - Goat Bleat; Close Perspective](https://freesound.org/people/TheKingOfGeeks360/sounds/777755/) | 0.84 s |
| Eend | `duck.wav` | [gibarroule — Duck Quack](https://freesound.org/people/gibarroule/sounds/365133/) | 4.00 s |
| Vogel | `bird.wav` | [swiftoid — Bird Chirp](https://freesound.org/people/swiftoid/sounds/182507/) | 3.00 s |

## Bewerking en herkomst

Gebruikt zijn de openbaar beschikbare HQ-MP3-previews van deze opnamen. Ze zijn met Apples `afconvert` omgezet naar 44,1 kHz mono PCM16 WAV. Langere opnamen zijn ingekort, piekniveaus zijn gelijkgetrokken tot maximaal −6 dBFS en de uiteinden hebben fades van 25 ms. Er is geen menselijk nagebootst dierengeluid of gegenereerde dierstem toegevoegd.

`Content/audio-sources.json` bevat per opname de bron- en preview-URL, maker, CC0-licentie, fragmentpositie, duur, bewerkingen en SHA-256 van het uiteindelijke bestand. De makers staan ook als tekst in het oudergedeelte; de app bevat daarvoor geen externe links.

Het konijn hoor je echt groenten knabbelen; dit is een opname van eetgeluid, geen verzonnen konijnenroep.

Opnieuw importeren kan op macOS met `python3 Scripts/import_animal_audio.py`, gevolgd door `python3 Scripts/import_new_animal_audio.py` voor de vier extra dieren. Dit ontwikkelcommando gebruikt internet; de app zelf doet geen netwerkverzoeken. De bestanden worden al meegeleverd, dus bouwen en spelen vereisen geen download.

## Speleffecten en kippenhok — 17 november 2026

`Scripts/make_feedback_sounds.py` maakt oorspronkelijke zachte PCM-effecten voor succes, vergissingen, groeien, smakken, spons, borstel en douche. Ze worden volledig lokaal gebundeld, met een piek van maximaal 0,45 en korte in- en uitfades. De kippenhoklus mengt de bestaande CC0-kipopname met de achtergrondmuziek. De geluidsvoorkeuren blijven van toepassing.

## Geselecteerd lokaal geluid voor dierwissels

`Content/Audio/swipe.wav` is geïmporteerd uit het door de gebruiker opgegeven bestand `mixkit-robot-positive-item-acquired-3205.wav`. Het vervangt de eerdere Epidemic Sound-audio.

- Import: `python3 Scripts/import_swipe_sound.py /pad/naar/mixkit-robot-positive-item-acquired-3205.wav`.
- Origineel: stereo PCM, 44100 Hz, 16 bit.
- Bewerking: mono PCM, 22050 Hz, piek 0,35, 10 ms in-/uitfade; lengte 1.500 seconden.
- SHA-256 geïmporteerd bestand: `223e28d61703876fa4b385efa826cfb15c1190c7d62c9779cc37a82454e9d2fd`.

De bron is lokaal door de gebruiker aangeleverd; er is geen licentieverklaring meegeleverd. `make_feedback_sounds.py` laat het geïmporteerde bestand intact.

## Speelse achtergrondmuziek — 17 november 2026

`Scripts/make_play_music.py` componeert en synthetiseert een originele melodie van acht maten op 108 BPM, met klokjes, een tweede melodielaag, een warme baspuls en korte akkoorden op de tussenmaat. De sfeer is vrolijk en uitnodigend; er zijn geen melodieën, stemmen of samples uit Dora overgenomen. `barn-music.wav` bevat uitsluitend muziek. `ambience.wav` mixt de melodie met de bestaande CC0-boerderijdieren en vogels; `coop-ambience.wav` mixt uitsluitend kippen met de melodie. Het script bouwt deze bestanden reproduceerbaar opnieuw op vanuit de bronopnamen. De app speelt de muziek en de afzonderlijke dierenlussen `farm-animals.wav` en `coop-animals.wav` elk op een eigen kanaal af, zodat ouders muziek en dierengeluiden onafhankelijk kunnen in- en uitschakelen.

Muziek wordt zachter tijdens spraak en effecten en volgt de bestaande muziekinstelling.

## Nieuwe dieren en rustiger vogels — 17 november 2026

De nieuwe CC0-opnamen zijn [goose honk van jahjahjahjah](https://freesound.org/people/jahjahjahjah/sounds/805297/) en drie opnamen van Joseph SARDIN / BigSoundBank: [ezel](https://bigsoundbank.com/donkey-braying-1-s1549.html), [hond](https://bigsoundbank.com/barking-dog-3-s2955.html) en [kat](https://bigsoundbank.com/meow-cat-2-s1890.html). Bronpagina's, publieke preview-URL's, duur, bewerkingen en SHA-256 staan in `Content/audio-sources.json`. Ze zijn mono PCM op 44.1 kHz, met maximaal −6 dBFS piek en korte fades. `python3 Scripts/import_new_animal_audio.py` importeert alleen deze vier dieren en behoudt bestaande credits.

Het borstelgeluid `care-brush.wav` is oorspronkelijk gesynthetiseerd door `make_feedback_sounds.py`. De buitenambiance bevat één zachte vogelroep per lus van ongeveer 89 seconden. `make_play_music.py` mixt dit met de bestaande oorspronkelijke melodie. Binnen blijft de stal vrij van vogelroepen.

## Toeter en vertelstijl — 18 november 2026

`tractor-horn.wav` is gemaakt uit het aangeleverde `grafics-examples/toeter.mp3` (SHA-256 `da553429d4f0e61e29bf803581715f8022ba308091e02fb0bba38e9bef0a6133`). De omzetting gebruikt mono PCM op 44,1 kHz, piekbegrenzing op 0,40 en korte fades. Voer `python3 Scripts/make_tractor_sounds.py --horn grafics-examples/toeter.mp3` uit om het effect opnieuw te importeren.

De oorspronkelijke boerderijmelodie krijgt lichte percussie.

## Watergeluiden

`care-shower.wav`, `watering.wav` en `orchard-watering.wav` zijn fragmenten uit het aangeleverde `grafics-examples/douche.mp3` (SHA-256 `845de38496008ee6f739c6b96fb125e37327dd973842e897adc00f53e3577f23`). Ze duren respectievelijk 0,65, 2,2 en 5 seconden. `Scripts/make_watering_sound.py` schrijft mono PCM met korte fades.

De plop bij een nieuwe appel en de zoem van de vlieg worden lokaal gegenereerd door `Scripts/make_feedback_sounds.py`.

## Nederlandse spraakopnamen

Alle gesproken teksten gebruiken de 27 gebruikte MP3-opnamen in `voices/`. De bestanden worden rechtstreeks in de app gebundeld. Zie [vocals.md](../vocals.md) voor het gebruik per scherm.

`stream-water.wav` gebruikt de audiotrack van `grafics-examples/IMG_1944.MOV`. Het middelste fragment is omgezet naar mono PCM op 22,05 kHz met een overvloeier van een halve seconde voor doorlopende weergave bij de vijver.

`fish-splash.wav` gebruikt het korte geluid op 1,38–2,25 seconden uit de beschikbare `grafics-examples/IMG_1942.mov`. Het fragment is mono PCM op 24 kHz met korte fades.

`fence-hammer.wav` bevat de eerste drie slagen uit `grafics-examples/hamer.mp3`, geknipt van 0,225 tot 1,010 seconde. De hamer raakt de spijker ongeveer 100, 391 en 659 ms na de start van dat fragment.

`rabbit-eat.wav` is de meegeleverde opname `grafics-examples/eat.mp3`, omgezet naar mono PCM op 44,1 kHz met korte fades. `tractor-idle.wav` is een gesynthetiseerde stationaire motorlus met zeven afzonderlijke motorpulsen per seconde en wisselende accenten.
