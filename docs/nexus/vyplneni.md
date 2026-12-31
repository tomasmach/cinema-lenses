# Stránka na Nexus Mods: co vyplnit a zaškrtnout

Ověřeno 31. 12. 2026 proti pravidlům Nexusu a jeho veřejnému API. Samotný formulář je vidět až po přihlášení, názvy polí se proto mohou trochu lišit. Stránku zakládá a zveřejňuje Mach.

## Základní údaje

| Pole | Hodnota |
|---|---|
| Hra | Kingdom Come: Deliverance II |
| Název | Cinema Lenses |
| Kategorie | Visuals |
| Jazyk | English |
| Verze | stejná jako u zipu, který se nahrává |
| Autor | Mach (stejně je to v modu) |
| Popis | celý obsah `description.bbcode`, vložit v režimu BBCode |
| Obsah pro dospělé | ne |
| Požadavky | žádné. Rain Lighting Fix není požadavek, mod s ním jen funguje. |
| Odkazy na zdrojový kód a jiné weby | prázdné, nebo veřejný repozitář https://github.com/tomasmach/kcd2-cinema-lenses |

Krátké shrnutí (Nexus dovolí nejvýš 350 znaků):

```text
Film lenses for photo mode, cutscenes and dialogues: anamorphic and vintage bokeh, flares, distortion, power windows, colour profiles and a macro probe. Freeze a dialogue with F3 and fly the camera around it. Keyboard, mouse or gamepad. Draws no lens and no blur while you play. Not official. The code was written by AI.
```

## Štítky

- **AI-Generated Content**: povinný. Pravidla ho chtějí, když AI napsala většinu kódu, menu nebo překladů. Tady napsala všechen kód.
- **AI Media**: taky povinný. Pravidla do něj výslovně počítají popis stránky ("mod page descriptions"). Je to samostatný štítek, dávají se oba.
- **AI Assisted** nedávat. Je pro mody vedené člověkem s malou pomocí AI, chce důkazy o vývoji a moderátoři ho můžou přepsat.
- V nabídce hry je i štítek "Generative AI Usage". Pravidla ho nezmiňují, stačí dva povinné.
- Další: Camera, Visual Effects/Particles, Lighting, English, Czech, Tested in Version 1.5.

Prohlášení o AI je v popisu v části "AI disclosure". Když přibude něco dalšího od AI, musí se upravit.

## Oprávnění

| Pole | Návrh |
|---|---|
| Cizí obsah v souboru | ano, část souborů patří jiným autorům (upravené soubory hry) |
| Nahrávání jinam | jen s mým svolením |
| Úpravy a opravy | jen s mým svolením |
| Převod do jiných her | nepovolit |
| Použití částí v jiných modech | jen s mým svolením |
| Použití v placených modech | nepovolit |
| Použití v modech, které sbírají Donation Points | nepovolit |
| AI Modification & Training (v pravidlech "AI Training/Tool Usage") | Ask me |
| Forks / Parallel versions | Ask me |

Poslední dvě pole jsou nová a u nového modu se musí vyplnit hned. Poznámka k oprávněním:

```text
The zip contains modified versions of a few shader and photo mode files of the game. They belong to their owners and I cannot give permission for them. For everything else please ask me first.
```

## Peníze

- Donation Points: mod nepřihlašovat.
- Příspěvky, Patreon, Ko-fi a podobně: vypnuto, žádný odkaz ani zmínka.

## Soubor

- Nahrát jeden zip jako Main file, název "Cinema Lenses", verze podle zipu.
- Když formulář nabídne skrytí tlačítka pro mod manager, zaškrtnout. Mod má soubory i ve složce Engine a s tím manager nemusí počítat.
- Changelog zkopírovat z `mod/package/CinemaLenses-CHANGELOG.txt`, stačí poslední dvě verze.

## Než se stránka zveřejní

1. V popisu nahradit tři řádky `[IMAGE ...]` obrázky, nebo je smazat. Jen skutečné snímky ze hry.
2. Verze v části "What has been tested" musí sedět s nahrávaným zipem. Stránka popisuje 1.8.1, se zipem 1.8.0 ji nezveřejňovat. Když ho mezitím někdo vyzkouší na Windows nebo se skutečným ovladačem Xbox či PlayStation, upravit věty o tom.
3. Na Nexusu ověřit, že Rain Lighting Fix má pořád hlavní soubor 1.0.2. Hlavička jeho stránky ukazuje 1.0.1, rozhoduje záložka Files.
4. Instalace na stránce musí být stejná jako v `CinemaLenses-README.txt`.

## Rizika

- Nexus zakazuje cizí chráněný obsah včetně souborů hry, když k němu není svolení. Zip obsahuje upravené shadery hry, její menu fotomódu a seznam počasí. Rain Lighting Fix obsahuje také upravený soubor hry a na Nexusu je od května 2025, zaručené to tím ale není.
- Vydavatel hry doporučuje nepoužívat skutečné značky bez svolení. Názvy DZO, Helios a Petzval jsou v menu i na stránce. Věta o tom, že s výrobci nemáme nic společného, svolení nenahrazuje.

## Zdroje

- https://help.nexusmods.com/article/28-file-submission-guidelines
- https://help.nexusmods.com/article/180-ai-policy-changes-2026
- https://www.deepsilver.com/games/kingdom-come-deliverance-ii/news/modding-in-kingdom-come-deliverance-2
