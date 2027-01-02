# Jak se mod staví a zkouší

## Co je potřeba

V počítači: `python3`, `uv`, `lua5.1`, `luac5.1`, `luajit`, `wine`, `java`, `node`, `gamescope`, `ffmpeg`, GStreamer s PipeWire (nahrávání scén), `pactl`, `unzip`, Pillow pro systémový Python, prohlížeč Playwright v `~/.cache/ms-playwright` a Steam s Protonem Experimental. Data leží mimo git ve složce `~/.local/share/cinema-lenses` (jinam ji přesune proměnná `CINEMA_LENSES_DATA`):

| Složka | Co v ní je |
|---|---|
| `game/` | testovací kopie hry. Na btrfs sdílí místo s hrou ve Steamu, proto se kopíruje přes `cp --reflink`. |
| `compat/` | prostředí Protonu s vlastním profilem a pozicemi testovací hry |
| `orig/` | nezměněné soubory shaderů 1.5.6, ze kterých se staví; `toolchain/build.py` hlídá jejich otisk |
| `dxc/`, `ffdec/` | překladače shaderů a Flash skriptů |
| `captures/`, `stock/`, `baseline/` | scény ze hry s hloubkou, původní shadery hry a vydané buildy k porovnání |
| `movies/` | přehrávač Ruffle a filmy hry pro zobrazení menu |
| `mods/` | RainLightingFix |
| `releases/` | všechny vydané zipy od 1.2.2 a ukázkové obrázky |
| `zkusebni/` | nevydané zipy na vyzkoušení, postavené z main |
| `run/` | zámek testovací hry, logy, dočasné věci |

Stavba čte z testovací kopie i texty, menu a seznam počasí hry. Bez dat se mod postavit nedá.

## Čtyři vrstvy zkoušení

Od nejlevnější. Každá chytá jiné chyby a žádná nenahradí tu další.

### 1. Simulovaná hra (`test/run.sh`)

`test/host.lua` napodobuje hru: klávesy, fotomod, rozhovory, čas. `rules` pustí 44 běhů: pojmenované testy česky i anglicky, s HDR i bez, kontrolu návodů v zipu a kontrolu všech jazyků, `random` mačká náhodné klávesy. Test čte hotový skript z `mod/out`, takže nejdřív `python3 tools/release_game.py`.

| Test | Co hlídá |
|---|---|
| `flow` | scény krok po kroku: klávesy, stavy rozostření, široké záběry, ostření na obličej, návrat hodnot. `EACH=1` vypíše případy. |
| `probe`, `macro` | makro sonda, zpomalená kamera, tvary lidí, souběh s okny a profilem |
| `photo`, `keep`, `keyt`, `rows` | první otevření fotomodu, paměť řádků, R a T, obsah záložek |
| `hands`, `grade`, `together` | okna myší, barevný profil, obojí najednou |
| `package` | návod a seznam změn jsou v zipu česky i anglicky, mají stejné verze a začínají verzí modu |
| `languages` | každý text ve všech 16 jazycích: nic nechybí, nezůstalo anglicky ani ze staré angličtiny, klávesy a čísla sedí, písmo hry má všechny znaky a text se vejde. `WIDE=1` vypíše zúžené texty. |
| `gamepad` | ovladač Xbox i PlayStation ve všech stavech, přes skutečné mapy kláves hry (`pads.lua`) |
| `repairs` | chyby nalezené při poslední kontrole 1.8.0, i zaseknutí na konci lekce |

`test/install.sh` nainstaluje postavený zip do malých napodobenin složky hry, jednou přes `INSTALL.bat` ve wine a jednou ručně podle možnosti B v návodu, a porovná výsledek. Patnáct případů, asi půl minuty. `test/run.sh` ho nepouští, před vydáním ho pusť zvlášť. Když změníš kroky v návodu, změň i `by_hand` v testu.

Simulace neví, co udělá engine. Zaseknutí na konci lekce v ní nikdo neviděl, dokud ho neukázala skutečná hra. `random` se 400 kroky padá u semínek 5 a 42 už ve verzi 1.7.0, výchozí počet kroků je v pořádku.

### 2. Menu bez hry (`game/movies/`)

Skutečné filmy menu v prohlížeči, řízené skutečným skriptem. V novém checkoutu nejdřív `python3 test/texts.py`, vyrobí texty, které přehrávač čte. Každý přehrávač otevře tři prohlížeče, pouštěj je proto jeden po druhém.

```sh
python3 test/texts.py; python3 game/movies/site.py; mkdir -p game/out/menu; cd game/movies
node tabs.mjs ../out/menu Czech 3440 1440   # všechny záložky a jejich části jako obrázky
node messages.mjs ../out/menu Czech 3440 1440 # nápověda oken a nejdelší zprávy
node keys.mjs ../out/menu English 1920 1080 # řádek kláves ve třech menu
node clicks.mjs                             # rychlá kliknutí
node pad.mjs ../out/menu Czech 1920 1080    # nápověda pro ovladač, Xbox a PlayStation
```

Vždy zkontroluj češtinu i angličtinu na 3440x1440 a 1920x1080, nejdelší texty přetékají první. Přehrávač kreslí písmem, které hra pro daný jazyk používá, po změně textů proto projdi i němčinu, ukrajinštinu a japonštinu.

### 3. Obraz bez hry (`shaders/harness/`)

`shaders/build.sh harness`, pro porovnání jednou `shaders/baseline.sh v1.8.0`, pak `shaders/harness/run.sh SKRIPT`. Přehled skriptů a jejich mezí je v `docs/obraz.md`. Nejdůležitější je `compare.py photo` a `compare.py look`: co se nemá změnit, musí mít "not bit-identical 0". `look_check.py`, `check_look.py` a `check_sheet.py` běží déle než minutu.

### 4. Skutečná hra (`game/rig.sh`)

```sh
game/rig.sh install ~/.local/share/cinema-lenses/releases/CinemaLenses-1.7.0.zip mod/out/CinemaLenses-<verze>.zip --rain
game/rig.sh take "zkouška sondy"
game/rig.sh run photo
game/rig.sh free
```

- `install` vrátí kopii hry do původního stavu a zipy na ni postupně nainstaluje jejich vlastní instalací, jako hráč při aktualizaci. Přidá malý mod, přes který do hry mluví skripty. `--clean` ho vynechá. `--copy` zipy jen rozbalí, jako při ruční instalaci.
- `take` zamkne hru pro tenhle checkout, pustí Steam, němý zvukový výstup a hru v češtině a načte poslední pozici. Trvá to 2 až 4 minuty, po instalaci déle, protože hra znovu překládá shadery.
- `take` odmítne začít, když běží Machova hra nebo je volných méně než 12 GB paměti. Když se start nepovede, všechno po sobě uklidí. Uvízlý zámek po smazaném checkoutu uvolní `unlock`.
- `free` hru opravdu zastaví, vrátí profil i pozice a zavře jen ten Steam, který pustil `take`, a to jen když z něj neběží jiná hra. Volej ho vždycky, jinak hra běží dál a bere kartu.
- Soubory nikdy nekopíruj do běžící hry.

`GAME_ARGS="-lua_storedebug 1"` před `take` dá chybám skriptu čísla řádků, jinak hra hlásí jen "Lua error". Příkazy `install`, `take`, `run`, `free` a `status` jsou vyzkoušené, `unlock` zatím ne.

Skripty ve `game/scenes/` používají skutečné klávesy a myš, `lua("...")` z `game/lib/sc.py` je jen na čtení hodnot a přípravu scény:

| Skript | Co projde |
|---|---|
| `photo` | první otevření, sonda a zpět, menu hry, hraní po fotomodu |
| `dialogue` | rozhovor s Kateřinou: F3, sonda, F2 a F4 přes všechny stavy, pokračování, hraní. Pouští se po `photo`. |
| `shots KDO POČET` | střihy v rozhovoru běžící i zmrazené, ostrost obličeje v číslech (`ttro_katerina`) |
| `cutscene` | filmeček v pěti stavech rozostření |
| `play` | klávesy při hraní, menu a inventář, odchod uprostřed tažení okna nebo letu |
| `gamepad [photo talk film play]` | celý mod jen s virtuálním ovladačem Xbox (`game/lib/pad.py`). Ovladač při tom vidí celý počítač, i Steam. Až hra běží, zapoj ho přes `setsid python3 game/lib/pad.py &`, drží do konce hry. Pod stejným číslem ho hra podruhé nevezme, proto má pokaždé nové. |
| `still OBJEKTIV JMÉNO [full]` | obraz zmrazený při hraní, porovnání přes F4, film přes F3 |
| `eye front` nebo `eye behind` | let sondy k oku a zezadu k hlavě |
| `fps JMÉNO` | snímky za sekundu na jednom místě, čtyři kola, strop hry vypne sám (`GR=240` před `take`, jinak drží 60). Srovnávej střídavě dvě verze. |
| `install JMÉNO` | jestli se po instalaci kreslí objektiv, viněta a okno, a které paky hra otevřela |
| `release` | jen klávesy a obrázky pro `--clean` instalaci |

Opakované nahrávání videa (`film_`) občas shodí gamescope, ne hru: v `coredumpctl` je pak `/usr/bin/gamescope`. Scény s videem proto dávej na konec a zbytek pusť v novém `take`.

Obrázky jsou v `game/out/raw`. Hodnoty vrácené funkcí `back()` musí hlásit "everything as before".

## Co ve skutečné hře nikdo nezkusil

Jiné jazyky než češtinu a angličtinu, texty se zkoušely jen v přehrávači menu s písmy hry. Hlášku o chybějících shaderech kreslí hra sama a její místo nikdo nezměřil.

Ve verzích do 1.8.1 včetně: HDR, příběhové filmečky se střihy a jejich přeskočení, filmeček končící zatmením po F3, načtení pozice, odchod do hlavního menu a pád hry při F3, ukládání, páčení zámků a kapsářství s úplně vypnutým rozostřením a počasí ve zmrazeném filmečku. Kdo něco z toho vyzkouší, ať to odsud smaže.

## Co projít ve hře před vydáním

1. Fotomod: první otevření (21 mm, bez flares, halation a mřížky), každá změněná záložka, uložená fotka přes E, T.
2. Rozhovor: začátek ultra jemně, detail obličeje, široký záběr, F2 a F4 za běhu i po F3, pokračování bez probliknutí.
3. Filmeček: totéž za běhu a po F3.
4. F3 při hraní: let k obličeji, k věci a zezadu k člověku, porovnání přes F4.
5. Všechno najednou: sonda, okno, profil, flares a halation v jednom záběru.
6. Hraní po každém z toho, i po odchodu uprostřed něčeho.
7. Ostatní objektivy vedle předchozí verze na stejném místě.
8. Rychlost proti předchozí verzi, střídavě.
9. Instalace ručně i přes INSTALL, přes předchozí verzi, vedle RainLightingFix i bez něj, čeština a angličtina.

Nezávislý tester, který změnu nedělal, našel při každém vydání chybu, kterou autor neviděl. U větší verze ho použij.
