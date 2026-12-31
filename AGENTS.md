# Cinema Lenses

Cinema Lenses je mod do Kingdom Come: Deliverance II, který dává fotomodu, rozhovorům a filmečkům skutečné filmové objektivy: rozostření, soudek, flares, halation, power windows, barevné profily a makro sondu. Vznikl pro streamera **Maziho** (profesionální kameraman, vlastní objektivy DZO, hraje česky na 21:9 a Windows s NVIDIA). Hráč dostane zip, rozbalí ho do složky hry a spustí instalaci. Poslední vydaná verze je 1.8.1, hra 1.5.6.

Tenhle soubor říká, jak se tady mění věci. Podrobnosti jsou v `docs/` a jsou drahé: každá věta v nich stála chybu ve hře. Než sáhneš na některou oblast, přečti si její část.

| Co měníš | Přečti |
|---|---|
| cokoliv, co hráč uvidí nebo zmáčkne; nová připomínka od Maziho | `docs/chovani.md`: co mod dělá a proč, otevřené body, odmítnutá přání, slovník Maziho |
| skripty, klávesy, menu, kamera, lidé, počasí | `docs/hra.md`: jak se chová hra, čím ji shodíš |
| obraz, objektivy, flares, barvy, výkon | `docs/obraz.md`: jak vzniká obraz, co se zkoušelo a nevracet |
| zkoušení, testovací hra, vydání | `docs/testovani.md` |
| formát shaderů hry | `toolchain/README.md` |

## Co nikdy neobětujeme

1. **Hra zůstane nedotčená.** Při hraní mod nekreslí nic. Po fotomodu, F3 i rozhovoru se vrátí každá hodnota, kterou změnil (rychlost, myš, úhel, počasí, zvuk, čas), i když hráč odejde uprostřed něčeho. Do uložených pozic nejde nic.
2. **F3 nezmění obraz.** Zmrazená scéna vypadá přesně jako běžící a po druhém F3 neproblikne.
3. **Široký záběr je ostrý, obličej v detailu taky.** Tohle Mazi pozná na první pohled.
4. **Co je schválené, se nehne.** Vzhled objektivů, flares u svíček a slunce a bokeh Mazi pochválil. Změna jinde je musí nechat bit po bitu stejné, dokáže to `shaders/harness/run.sh compare.py photo`.
5. **Instalace je rozbalit a spustit.** Funguje přes každou starší verzi a vedle modu RainLightingFix, který Mazi používá.

## Jak je to poskládané

- `mod/`: skripty (`lenses.lua.in` hlavní, `panel.lua.in` menu, `hands.lua.in` okna myší) a `package/` s instalací, českým a anglickým návodem a seznamem změn.
- `tools/`: `release_game.py` z toho postaví zip. `buildgame.py` drží číslo verze, řádky menu, klávesy a všechny texty. `panel.as` a `hands.as` jsou Flash filmy menu; po změně `python3 tools/panel.py --compile`, u oken `tools/hands.py --compile`.
- `shaders/`: `lens_core.hlsli` počítá obraz, `gen.py` balí hodnoty, `presets_src.json` jsou objektivy, `harness/` kreslí obraz mimo hru.
- `test/`: simulovaná hra v Lua. `game/`: skutečná testovací hra a přehrávač menu.
- Velká data (90GB kopie hry, překladače, zachycené scény, vydané zipy) nejsou v gitu. Leží v `~/.local/share/cinema-lenses` a sdílí je všechny checkouty.

```sh
shaders/build.sh game                         # asi 95 s, v novém checkoutu a po změně shaderů
python3 tools/release_game.py                 # mod/out/CinemaLenses-<verze>.zip
test/run.sh rules; test/run.sh random         # všechny testy, asi dvě minuty
```

## Tři způsoby, jak si ublížit

1. **Zkoušet na Machově hře.** Ta ve Steamu a její pozice jsou jen ke čtení. Hra se pouští výhradně přes `game/rig.sh`: vlastní kopie, vlastní pozice, bez okna a zvuku. V testovací hře neukládej a neposílej hlášení o pádu. Hra bere kartu i kolem 10 GB paměti, proto se Macha nejdřív zeptej, jestli počítač zrovna nepoužívá. Totéž platí pro prohlížeče s menu, buildy a harness: pouštěj je po jednom, čtyři přehrávače menu najednou mu už počítač zahltily. Hra je jen jedna, zámek hlídá, kdo ji má, a po práci ji vždycky vrať přes `rig.sh free`.
2. **Zavolat, co hru shodí.** `human:ForceMount` ji shodí, `ActionMapManager.IsFilterEnabled` zasekne, `human:InterruptDialogs` nepoužívej. `System.SetViewCameraFov` uřízne krajinu za kilometrem a `BlendTimeOfDay` zničí počasí v uložené pozici. Celá tabulka je na konci `docs/hra.md`.
3. **Věřit zeleným testům u obrazu.** Bílé obrysy listů, ostré cáry zdi u hlavy i duté hlavy s očima prošly všemi zkouškami a našly se až na obrázku ze hry. Změna, kterou je vidět, je hotová, až když sis prohlédl snímky v plném rozlišení a ukázal je Machovi.

## Pasti, které žádná kontrola nechytí

- **Klávesy ve zmrazené scéně** musí stát nad zatmívačkou hry (`platform_interrupt` v `KEYS`). S nižší prioritou F3 na konci placené lekce zasekl hru natrvalo. Každou novou klávesu pro F3 dej do stejné mapy, `cinema_lenses_still_move`.
- **Vracení hodnot.** Hra řadu parametrů vyhlazuje a v zastaveném čase je nemění vůbec. Zapisuj a vracej je přes `M.SetExact`, jinak zůstane zapnutý zbytek.
- **Nová věc sahá na všechny stavy:** fotomod, běžící scéna, zmrazená scéna, obraz zmrazený při hraní, hraní po nich. A na R, T, jiný objektiv, F2, F4 a široký monitor. Nejčastější chyba je, že funguje jen cesta, kterou jsi zkoušel.
- **Řádek, který není o rozostření, ho nesmí zapnout.** Rozostření probouzejí jen řádky v `M.blurRows`.
- **Balení čísel je z 91 až 98 % plné.** Sedmý objektiv nebo devátá sada odlesků znamená ubrat kroky jinde. Rozhodni předem kde.
- **Skript má limit 200 lokálních proměnných,** volných je 13 (`tools/locals.py`). Nové věci dávej do tabulek.
- **Nové efekty patří do shaderu hloubky ostrosti,** ne do posledního průchodu. Ten nahrazuje RainLightingFix a na Maziho počítači by zmizely.
- **Souběžné větve** si v `lenses.lua.in` už tiše smazaly řádky a jedna vydaná verze byla rozbitá. Po každém spojení projdi rozdíl proti oběma stranám po funkcích a zkus věci dohromady ve hře.
- **Aktualizace hry** může změnit shadery, menu i seznam počasí. Postup je v `docs/hra.md`, část "Aktualizace hry".

## Když přijde připomínka

Mazi posílá klipy a pár vět, Mach je přepošle. Zjisti verzi a jestli po rozbalení spustil instalaci, klip projdi po snímcích a odděl, co je vidět, od odhadu příčiny. Slovník a postup jsou v `docs/chovani.md`. Podívej se tam i do odmítnutých přání, ať se nic nevrací.

"Pošli zip" znamená postavit, otestovat mimo hru, poslat a zkoušet ve hře potom. "Není kam spěchat" znamená nejdřív zkusit ve hře.

## Vydání

1. S první změnou po vydání otevři další číslo: zvedni `VERSION` v `tools/buildgame.py` a doplň `CinemaLenses-ZMENY.txt` a oba jazyky v `CinemaLenses-NAVOD.txt`. Česky s diakritikou, lidsky, i s tím, co nejde. Před vydáním doplň i historii v `docs/chovani.md` a číslo verze nahoře tady.
2. `shaders/build.sh game`, `python3 tools/release_game.py`, všechny testy.
3. Ve hře podle seznamu v `docs/testovani.md`, včetně instalace přes předchozí verzi vedle RainLightingFix.
4. Zip ulož do `~/.local/share/cinema-lenses/releases`, označ commit tagem `vX.Y.Z` a pošli ho Machovi. Maziho kontaktuje Mach.
5. Co jsme nezkusili (HDR, skutečný ovladač v ruce, dlouhé příběhové filmečky), napiš rovnou.

## Až něco zjistíš

Nové chování hry patří do `docs/hra.md`, nové pravidlo nebo přání do `docs/chovani.md`, pokus s obrazem včetně neúspěchu do `docs/obraz.md`. Ve stejném PR a s tím, jestli jsi to viděl ve hře, nebo jen přečetl v kódu. Vyřešený otevřený bod smaž.

Repozitář je veřejný a má takový zůstat. `shaders/engine/` jsou upravené zdrojové soubory hry a zip nese kopii jejího seznamu počasí. Kód, komentáře a commity jsou anglicky, dokumenty a texty pro hráče česky.
