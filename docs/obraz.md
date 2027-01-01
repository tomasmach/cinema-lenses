# Obraz: shadery a kresba objektivů

Stav k verzi 1.8.0. Obraz kreslí pět přeložených shaderů hry, které mod nahrazuje svými. Skript `mod/lenses.lua.in` jim posílá jen několik čísel.

U tvrzení je napsáno, odkud jsou:
- **ve hře**: bylo to vidět nebo naměřeno v běžící hře (Linux, Proton, Radeon RX 6800 XT, 3440x1440),
- **harness**: vyšlo to z `shaders/harness` mimo hru,
- **z kódu**: jen přečteno v shaderech nebo v disassembly hry.

HDR obrazovku nikdo z autorů neviděl. Na Windows a s kartou NVIDIA je mod vyzkoušený, Mazi tak hraje na 21:9.

## Které shadery hry se nahrazují a proč

| Shader (efekt@vstup) | Co v něm mod dělá |
|---|---|
| `depthoffield@DownscaleDofPS` | Rozdělí obraz na vrstvu popředí a pozadí v polovičním rozlišení, spočítá poloměr rozostření, najde lampy, ostří automaticky. Jediný dostane třetí číslo flares. |
| `depthoffield@TileMinCoCPS` | Zmenšuje mapu největšího rozostření. Náš snímek pozná podle `LENS_TILE_MARK`. |
| `depthoffield@DofPS` | Běží dvakrát: nejdřív sbírá světlo do tvaru clony, podruhé (`_RT_SAMPLE0`) vyhlazuje a chystá seznam lamp, záři a halation. |
| `depthoffield@CompositeDofPS` | Složí ostrý obraz, pozadí a popředí a nakreslí celé sklo: soudek, aberaci, halation, viněty, flares, závorku ostření. |
| `posteffectsgame@UberGamePostProcessPS` | Kreslí jen okna (power windows), barevný profil a split tone. |

Hloubka ostrosti hry běží až nad hotovým obrazem (hodnoty 0 až 1 po filmové křivce). Pořadí průchodů, rozlišení, formáty, textury a konstanty jsou dané enginem a nejde je měnit. Nový průchod přidat neumíme. Kód modu je v každém shaderu za podmínkou (`LensIsActive`, `LensScreenIsActive`), jinak běží původní kód hry. S vypnutým objektivem je obraz bit po bitu původní (harness).

Sklo se kreslí v `CompositeDofPS`, i když by logicky patřilo do posledního průchodu. Důvod je mod RainLightingFix: nahrazuje soubor efektu `posteffectsgame` a hra pak zahodí všechny naše shadery z toho efektu. Projevilo se to tak, že soudek jen přiblížil obraz (skript rozšířil záběr, ale nikdo ho neohnul zpátky) a aberace s vinětou nedělaly nic. Nové věci proto dávej do efektu `depthoffield`, když to jde.

Každý z pěti shaderů má 32 variant, dohromady 160. Hra si varianty vybírá příznaky `_RT_SAMPLE0` až `_RT_SAMPLE4` (popředí, pozadí, druhý běh, upscaler, vsync). Varianta, která v paku chybí, se u hráče přeloží z původního zdroje hry a mod v ní tiše neběží. Proto se pro hru staví se všemi příznaky.

## Zdrojové soubory a co generuje gen.py

| Soubor | Co v něm je |
|---|---|
| `shaders/lens_core.hlsli` | Celý výpočet obrazu. Ručně se upravuje všechno kromě části mezi `// <pack>` a `// </pack>`. |
| `shaders/engine/DepthOfField.cfx`, `PostEffectsGame.cfx` | Zdroje hry 1.5.6 s našimi vstupy. |
| `shaders/presets_src.json` | Hodnoty objektivů. |
| `shaders/chains.py` | Odrazy ve skle: 26 prvků (`POOL`) a 8 sad (`CHAINS`). |
| `shaders/looks.py` | Deset barevných profilů a konce split tone; stejný výpočet i v numpy. |
| `shaders/gen.py` | Rozsahy posuvníků, balení čísel, vzhledy flares (`LOOKS`), hodnoty při 200 a 300 % (`STRONG`, `EXTREME`). |

`gen.py` z toho zapíše část `<pack>` v `lens_core.hlsli`, její kopii `shaders/engine/LensCore.cfi`, `lens_pack.lua`, `presets.json` a `CONTROLS.md`. Tyhle výstupy ručně neupravuj, příští běh je přepíše. Při slučování větví řeš konflikt v `gen.py` a zbytku `lens_core.hlsli` a pak generuj znovu.

`shaders/build.sh harness` přeloží shadery nativním DXC pro harness. `shaders/build.sh game` použije překladač hry přes Wine a výsledek je v `shaders/out_game`; do vydání patří jen ten. Formáty paku a pasti dialektu popisuje `toolchain/README.md`. Dvě nejčastější: `#if NAME` platí i pro nulu a `min16float` se překládá jako `float`.

## Dvojice shader pak a lens_pack.lua

`lens_pack.lua` čísla balí, shader je rozbaluje. Změna počtu kroků, pořadí nebo objektivů posune všechno ostatní, takže starý a nový soubor dohromady dají náhodné hodnoty (špatná clona, jiný objektiv). Vždy vyměň oba. `tools/release_game.py` odmítne vydání, když otisk zdrojů z `tools/sources.py` nesedí s `out_game/sources.txt`. V paku je navíc `cinema_lenses_version.txt`; skript (`M.ShaderProblem`) podle něj hráči napíše, že má spustit instalaci.

## Jak se hodnoty dostanou do shaderu

Skript může shaderům poslat jen pár parametrů, které engine nevyhlazuje a nezaokrouhlí. Každý nese víc hodnot v soustavě se smíšeným základem.

| Číslo | Čím se posílá | Kde ho shader čte | Obsah ve fotce |
|---|---|---|---|
| A | `Dof_BlurAmount` | `vDofParamsFocus1.w` (dvojnásobek) | tvar clony, eliptičnost, objektiv, hlavní pruh, halation, vzhled flares; v exponentu baterka vodorovně |
| P3 | `Dof_FocusLimit` minus `Dof_FocusMax` | `1 / vDofParamsFocus0.x` | světla v bokehu, soudek, intenzita flares, posun flares vodorovně |
| q | `Dof_FocusLimit` krát 2048 | `vDofParamsFocus0` | vír, okraj disku, kvalita (5 druhů), síla rozostření (240 kroků) |
| r | `Dof_FocusMin` | `vDofParamsFocus0.w` krát `Focus1.w` | ostření, clona, měkkost pruhů; v exponentu baterka svisle |
| první | `r_dofMinZ` | `vDofParamsFocus1.x` | aberace, viněta, závorka, síla odlesků, citlivost, sada; v exponentu pestrost a ostrost |
| druhé | `r_dofMinZScale` | `vDofParamsFocus1.y` | délka, vedlejší pruhy, záře, baterka, posun svisle; barva, velikost odlesků |
| třetí | `r_dofMinZBlendMult` | `vDofParamsFocus1.z`, jen první průchod | natočení, barva baterky, expozice, kontrast, vyvážení bílé; tloušťka, rozmazání odlesků |

- První až třetí číslo jsou velké floaty tvaru (2^23 + kód) krát 2^(7 + exponent). Pár jednotek, které k nim engine přičítá, se tím zaokrouhlí pryč.
- Třetí číslo engine v dalších průchodech přepíše hodnotami 49 a 9. První průchod ho proto uloží do texelu (`LensPackThird`, `LensStoredThird`). Harness tuhle past dřív zakrýval. Ve hře to potvrzuje natočení pruhů o 90 stupňů.
- V běžících scénách jsou všechna čísla celá a `r_dofMinZ` nese kód `Lens.screen` (4096 a víc). Fotka ho použije také, když hra velký float nevrátí přesně.
- Nejnižší krok síly rozostření znamená "úplně ostré" včetně rohů (`LENS_NO_BLUR`).
- Část čísla r pro clonu musí začínat jedničkou. S nulou hra nevyžádala vrstvu popředí a při T1.3 zmizel hrdinovi nos a hledí (viděno ve videu od Maziho, opraveno v 1.3.0).

Okna mají po třech celých číslech pod 2^24. Okna 1 a 2 je posílají přímo v parametrech `VisualArtifacts_*`. Okna 3 a 4 je nesou jako hodnoty tak malé, že by je původní shader neukázal (`Lens.tinyCode`), okno 4 navíc záporným číslem ve `FilterArtifacts_GrainTile` (`Lens.tileCode`) a hodnotou `VisualArtifacts_Interlacing` (`Lens.switchCode`), která zároveň celý průchod spouští. Barevný profil jede v `clr_VisualArtifacts_ColorTint` jako 1 + n / 2^20. `UberPostParams4` a `UberPostParams5` použít nejde: hra je plní náhodou a nulami (z kódu).

### Co se stane, když přibude řádek, krok nebo objektiv

`gen.py` hlídá meze příkazem `assert` a vypíše počty kódů. Zaplnění ve verzi 1.8.0 (spočítáno spuštěním `gen.py`):

| Číslo | Využito | Mez |
|---|---|---|
| třetí | 8 265 060 (98,5 %) | 2^23 |
| q | 3 001 200 (95,4 %) | 3 krát 2^20 |
| druhé | 7 973 721 (95,1 %) | 2^23 |
| A ve fotce | 7 747 488 (92,4 %) | 2^23 |
| první | 7 671 510 (91,5 %) | 2^23 |
| r ve fotce | 1 423 670 (67,9 %) | 2^21 - 64 |
| P3 ve fotce | 658 666 (62,8 %) | 2^20 |

- **Sedmý objektiv se do čísla A nevejde** (9 038 736). Pomůže ubrat pole `iris` z 8 na 7 hodnot, osmá se nepoužívá; vyjde 7 908 894. Je to jen spočítané, nikdo to nepostavil. Stejné místo by chtěl i sedmý vzhled flares, stačí jen pro jeden z nich.
- Devátá sada odlesků, další barva baterky ani šestá kvalita se nevejdou bez zhrubnutí jiného posuvníku. Volno je v P3 a r.
- Nový objektiv dávej na konec `presets_src.json`. Vložením doprostřed se přečíslují ostatní. Doplň ho i do `NAMES` a `GLASS` v `tools/buildgame.py`.
- Nový barevný profil je levný: řádek v `looks.py` a název v `GRADES` v `tools/buildgame.py`. Balení ho unese.
- Nový posuvník potřebuje i volnou proměnnou hry pro řádek menu (`CV` nebo `FX` v `tools/buildgame.py`).
- Po každé změně balení pusť `codes_check.py`. Porovnává Lua, Python a shader na stejných číslech.

## Jak se vyhnout mazání cache shaderů (nepovedlo se)

Hra dává přednost shaderům, které si sama přeložila do Uložených her, před paky. Zkusili jsme dvě cesty, jak naše shadery z jejího dosahu dostat:

- Vlastní jména shaderů efektu `depthoffield` a k nim `depthoffield.cfxb` s těmi jmény. V paku `IPL_ShadersBin` se nepoužijí, protože stejný `.cfxb` má i `ShadersBin.pak`, který se otevírá po něm. Ve hře se kreslilo původní rozostření. S řádkem v `pak.cfg` za `shadersbin.pak` by to fungovat mohlo, jenže pak se zase upravuje soubor hry a po ověření ve Steamu se to musí opakovat. (hra)
- Jiné číslo zdroje pro celý efekt, ve verzi 1.2.3. Shadery se nepoužily vůbec. `lookupdata.bin` má za řádky shaderů ještě druhý seznam čísel po efektech, který se tehdy nezměnil. (hra, příčina je odhad)

## Číslo zdroje pro RainLightingFix a pak IPL_ShadersBin-part1.pak

Hra u každého shaderu porovná číslo zdroje v tabulce `lookupdata.bin` s číslem načteného souboru `.cfxb`. Když nesedí, přeložené shadery celého efektu zahodí a přeloží původní. Pro `posteffectsgame` čeká hra číslo 0x4e8ac171, s RainLightingFix 0xFA9F10B3.

`tools/rain.py` vyrobí malý pak, který obsahuje kopii tabulky z našeho shader paku a mění v ní jediné číslo u `UberGamePostProcessPS`. Naše okna se tím přijmou a dešťové shadery se dál berou z cizího modu. Ve hře obojí vedle sebe funguje; samotný déšť při zkoušce nepršel.

- Pak s deštěm se musí při každém vydání vyrobit z téhož shader paku (`tools/release_game.py` to dělá) a otevřít se až po našem. Starý pak s jinou tabulkou vypne čtyři z pěti shaderů, tedy všechny objektivy (ověřeno rozborem paků, ne ve hře).
- Číslo je napevno pro jednu verzi RainLightingFix. S jinou verzí zmizí okna a profily bez hlášky, objektivy zůstanou (z kódu).
- Tabulky jsou kopie ze hry 1.5.6. Po aktualizaci hry je potřeba všechno postavit znovu proti jejím novým shaderům; starý pak by jejich tabulku zakryl (z kódu).

## Pořadí kroků obrazu

Ve fotce s objektivem (z kódu, `LensThroughGlass`, `LensComposite`, `LensWindows`):

1. Hra: expozice a sytost, filmová křivka, zrno, vyvážení bílé a kontrast.
2. Odhad světla z hotového obrazu (`LensFromDisplay`), rozdělení na vrstvy, sběr a vyhlazení.
3. Pro každý vzorek aberace: ohnutí soudkem, ostrý obraz, pozadí, obrys, popředí, záře skla.
4. Složení červené, zelené a modré (aberace).
5. Halation filmu.
6. Teplota a závoj objektivu (`LensGrade`).
7. Viněta přes filmovou křivku hry (`LensDim`) a krok šumu proti pruhům.
8. Flares, takže je viněta neztmaví, a závorka ostření.
9. Poslední průchod: okna 1 až 4, barevný profil se split tone, nakonec obrysy oken.

Profil je poslední schválně: světlo a okna se nastaví první a vzhled zabarví všechno včetně flares a zrna. Bez objektivu kreslí vinětu a aberaci hra až po profilu (ve hře změřeno).

Kvality jsou v poli `moving` čísla q: 0 fotka, 1 fotka v pohybu, 2 běžící scéna ("game" v kódu), 3 a 4 zastavená scéna. Běžící scéna má jen rozostření a vinětu, bez soudku, aberace, flares a halation. Zastavená scéna používá stejný levný obraz, dokud v ní uživatel nezapne něco navíc (`M.NeedsPhotoGlass`), aby se po F3 nezměnila.

## Objektivy a na čem jsou změřené

Hodnoty všech objektivů jsou v `shaders/CONTROLS.md`. Posuvník 0 znamená bez efektu, 100 vlastní objektiv, 200 stejný silný efekt pro všechny a 300 extrém (jen eliptičnost a vír). Intenzita rozostření je do 100 lineární, 200 je čtyřnásobek skutečného skla.

### DZOFilm Arcana 32, 45 a 75 mm

Mazi tyhle objektivy má od výrobce, proto na nich záleží nejvíc. Změřeno z veřejných testovacích videí skutečných objektivů:

| Vlastnost | 32 mm | 45 mm | 75 mm | Jistota |
|---|---|---|---|---|
| výška ku šířce disku | 1,89 | 1,97 | 1,84 až 1,9 | vysoká, u 75 střední |
| vodorovné stlačení ke krajům | 0,214 | 0,084 | asi 0,03 (jen z úhlů výrobce) | vysoká, u 75 nízká |
| prohnutí svislých čar | 0,244 | 0 | do 0,01 | vysoká |
| prohnutí vodorovných čar | 0,185 | 0,06 | do 0,01 | vysoká až střední |

- **Od výrobce:** T2.1 až T16, 14 lamel, anamorfot 1,5x, obrazový kruh 43,3 mm, vodorovné úhly 97, 70 a 42,6 stupně. Poměr disků skoro 2 a stlačení 1,5x jsou dvě různé věci, nepleť je.
- **Změřený tvar disku:** disk v pozadí je oblý ke středu obrazu a uříznutý na vnější straně. Dělá to přední kulatá clona (`frontRadius`, `frontAspect`, `frontMoveX`, `frontMoveY`). Při zaclonění ovál zůstává a řez mizí. Plocha je rovná, bez cibulových kruhů, s vlasovým světlejším lemem.
- **Odvozené:** viněta je dopočítaná z řezu disků, převrácení disků v popředí z optiky.
- **Odhad:** barva lemů, nerovnoměrné světlo v disku (`discLean`), zakřivení ostrosti, `squeezeEdge`.
- **Schválně jinak než ve skutečnosti:** aberace. Skutečná Arcana ji skoro nemá, při 100 je tu vidět.
- **Chybí:** dýchání při ostření (naměřeno 5,8 % u 32 mm a 3,2 % u 45 mm).
- Naměřené čárky a linky flare (`LENS_HYBRID_*`) kreslí jen kvalita běžících scén, a té skript v 1.8.0 flares neposílá. Ve fotce jsou organické pruhy popsané níž, z Arcany mají jantarový konec a tyrkysovou záři u bílého světla (`LensArcanaShare`).

### Helios 44-2 58 mm

Z literatury: f/2, 8 lamel, vír z mechanického ořezu, měkké okraje. Čísla v tabulce jsou odhad podle fotek, nikdo je neměřil. Jemné kruhy v discích (`discRings` 0,16) nemají žádný zdroj. Viněta při zaclonění rychle mizí podle zveřejněných testů.

### Petzval 85 mm

Předloha je Lomography Petzval 85 mm f/2.2. Čísla vznikla měřením na zveřejněných fotkách a trasováním paprsků patentu Petzvalova typu (US 2,500,046) přepočteného na 85 mm; výrobce předpis nezveřejnil. Zkreslení je poduškové 0,8 % (`distortH` záporné), ztráta světla v rohu kinofilmu 2,69 clony je z testu.

Shoda (harness): šířka ku výšce disků při T2.3 je 0,78 / 0,74 / 0,63 / 0,56 proti 0,77 / 0,73 / 0,64 / 0,57 na fotkách. Disky se ke kraji zplošťují do kružnice (`astigmatism`), malé mají světlý okraj na straně ke středu obrazu, ostrá kresba má měkkou záři (`softness`).

Co se liší: okraj disků je měkčí a tlustší než skutečný vlasový, protože vrstva je v polovičním rozlišení. Velké disky u kraje mají slabší okraj. Vír na 200 dělá z listí spíš čáry než větší disky. Verze 58 mm a cine verze změřené nejsou.

### DZOFilm X-Tract 18-28 mm T8 (makro sonda)

Od výrobce: T8 až T45, 10 lamel, zkreslení skoro nulové u 24 mm, 70,7 % světla v rohu, nejbližší ostření 6 mm před sklem. Nikdo jiný ho neměřil. Odhad: zaoblení lamel 0,75, měkčí okraj disků, slabý řez, aberace 0,06. Menu začíná u T1.3 a končí u T16, takže T22 a víc nejde. Vlastní flares nemá, objeví se až po výběru vzhledu, barvy nebo baterky; stejně tak u Heliosu a Petzvalu.

Sonda má `nearest` 0,01 m a `blurScale` 0,1, protože zaostřuje na centimetry. V běžícím rozhovoru je s ní obraz skoro ostrý, to je správně.

Remus, Mercury, Signature a Trioplan byly ve verzích do 1.3.2 a na Maziho přání zmizely. Bez nového přání je nevracej. Harness je místy ještě jmenuje.

## Hloubka ostrosti

Poloměr rozostření je ohnisko na druhou děleno (clona krát 24 mm), v shaderu děleno vzdáleností ostření. Strop je `LENS_MAX_COC`, 8 % výšky obrazu. Věci rozostřené do zhruba 2,5 pixelu kreslí `LensRimAt` v plném rozlišení, víc rozostřené vrstvy v polovičním.

Hra dá jen oříznutý obraz, takže skutečný jas lamp shader neví. `LensFromDisplay` ho odhadne a `LensBoostAt` přidá malým světlům mimo ostrost ztracený jas (posuvník Světla v bokehu). Většina chyb s listím a svíčkami vznikla právě tady, ne ve tvaru disku.

V běžících scénách je síla dopočítaná podle rozostření hry (`M.ShotBlur`): ultra jemně 0,12, jemně 0,4, naplno 1 (`M.sceneShare`), tmavé rohy 0,4, 0,4 a 0,7 z fotky. Věci před rovinou ostrosti se tam do 4 m nerozmazávají vůbec a od 7 m ze 60 % (`LensGameFront`). Zadání znělo 0,2 pro ultra jemně, ale ve hře to bylo proti jemnému málo znát, proto 0,12.

### Známé slabiny hloubky ostrosti

- **Listí proti nebi.** Díry v koruně se dřív trhaly na ostré světlé tečky, protože zesílení světel a odhad jasu udělaly z nebe v mezerách lampu. Teď se nebe a to, co ho zakrývá, míchají tak, jak to ukazuje obrazovka (`LensBackdrop`, `LensWithSky`). Koruny drží pohromadě (harness i ve hře). Zůstává: oranžový západ slunce jde těžko odlišit od plamene a v tečkách zůstává, Petzval má na listí žilky.
- **Blikání stojícího obrazu.** Upscaler každý snímek posouvá hloubku o zlomek pixelu a list se střídá s nebem. `LensSteadied` a průměry přes víc vzorků to v harnessu srazily u fotky z 1,47 na 0,16 % bodů, hra sama má 0,15 %. Pojistka proti bílým obrysům listů ale vrátila blikání velmi jemného listí s rozostřením 2 až 5 pixelů (syntetická scéna, až 10 % bodů). Lepší řešení musí odlišit pevný list od jemného listí.
- **Vlasy, dráty, stébla.** Čára tenčí než pixel v hloubce chybí nebo přeskakuje. `LensThinLine` a `LensRimAt` pomáhají, konce vlasů a hustá tráva ve větru dál trochu blikají. Tenké kovové kruhy proti jasnému oknu mají s upscalerem schody.
- **Louče a plameny.** Plamen nezapisuje hloubku, takže by dostal rozostření zdi za sebou. `LensFlame` dá plameni na rozostřené svíčce rozostření té svíčky. `LensSharpFlame` nechá ostrý plamen na ostré louči, jen ve fotce; v běžící scéně zůstává plamen ostré louče rozmazaný, protože hledání tam skoro zdvojnásobilo cenu. Plamen před stejně jasným oknem shader nepozná.
- **Cibule a jiné falešné plameny.** Před vydáním 1.7.0 vzal `LensSharpFlame` svazek cibulí vedle osvíceného čela za louč a nechal u hlavy ostré oranžové kusy. Předtím to samé dělala osvícená omítka, sláma a květiny. Pravidlo dnes chce oranžový lem, okolí, které není světlé, k tomu tmu nebo rozžhavené bílé jádro, hloubku za plamenem aspoň 1,3 násobku ostření a něco teplého a ostrého pod ním. Oprava s cibulemi je ověřená jen v harnessu. Zbytky: osvícené listy s Arcanou 32 a větvičky kolem nízkého slunce. Po každé změně pravidla projdi všechny zachycené scény, objektivy a expozice s ním a bez něj; `torch2.py` pokrývá jen kreslené louče.
- **Průhledné věci.** Hra dává jednu hloubku na pixel. Co ji nezapisuje, dostane rozostření toho, co je za tím. Vyřešené jsou jen plameny.
- **Cibulové kruhy v discích.** Arcana je mít nemá, měření je vyloučilo. Kruhy a vzory jinde bývají chyba vzorkování: úhel a poloměr vzorků ze stejné řady čísel dají spirálu a zdvojené čáry.
- **Chybějící vrstva popředí.** Když ji hra nevyžádá, popředí zůstane ostré (`LensNearTrust`), bez děr, ale také bez záře, halation a flares.
- **Tečky na větvičkách.** Helios na T1.3 dělá na silně rozostřených větvičkách proti nebi drobné bílé tečky, příčina se nenašla.

## Vír, eliptičnost, soudek, aberace, viněta

- **Vír (swirl).** Do 100 řeže disky podle objektivu, nad 100 je protahuje po kružnici kolem středu a zvětšuje (`LensTwistAt`, `LENS_TWISTED`). Protažení při 100 / 200 / 300: Arcana 45 1,25 / 1,83 / 2,28, Helios 1,45 / 1,96 / 2,38. Dřívější verze disky jen zmenšovala a vypadalo to jako slabší rozostření.
- **Eliptičnost (squeeze).** Zužuje disk, nad 2,85 ho i zvyšuje (`LENS_SQUEEZE_GROWS`), aby víc neznamenalo méně rozostření. Maximum při 300 je 4.
- **Soudek.** Kladné hodnoty jsou soudek, záporné poduška. Obraz se kreslí z širšího záběru: `Lens.fovScale` je u Arcany 32 1,24 na 16:9 a 1,38 na 21:9, při 200 1,39 a 1,58 u všech. Čáry se ohýbají až do poměru 2,4:1, ostatní vady se za kraji 16:9 zpomalí. Střed obrazu je kvůli tomu zvětšený, a tedy o něco měkčí.
- **Aberace.** Překrývající se pásma červené, zelené a modré, žádné tři ostré kopie. Roste skoro s třetí mocninou vzdálenosti od středu, vedle bílé na slunci ztrácí barvu (`LENS_FRINGE_BY_DAY`). Při 200 je síla 0,8 pro všechny.
- **Viněta.** V rohu 16:9 při plné díře zhruba: Arcana 32 / 45 / 75 o 1,15 / 1,1 / 0,7 clony, Helios 1,5, Petzval 2,6 podle vzorce, X-Tract 0,5, posuvník 200 asi 3,3. Zaclonění ji ubírá podle objektivu. Viněta a aberace samotné hry jsou ve fotce s objektivem na 0 (`M.DriveGame`), jinak by se s našimi sečetly.

## Halation a záře skla

Jeden posuvník řídí dvě věci. Záře skla (`LensGlow`) zvedá stíny kolem silných světel podle hodnoty `glow` objektivu. Halation filmu (`LensFilmHalation`) nechá každou jasnou plochu přetéct teple červenou přes hranu do tmavšího okolí, v celém obraze, a roste s druhou mocninou posuvníku. Fotka začíná na 0, tedy bez obojího.

Světlo pro halation je schované v nejnižších bitech vrstvy pozadí (`LensFilmStore`). Proto vrstva musí být 16bitový float a nesmí se cestou přepočítat.

První verze ovlivňovala jen okolí lamp a ve hře změnila louč o 3 stupně z 255; Mazi ji odmítl. Druhá brala 48 pevných vzorků a kolem malých světel tiskla plástev teček.

## Flares, vzhledy a sady odlesků

Ve fotce kreslí `LensFlareElements` pro každou nalezenou lampu pruhy, odlesky, hvězdu a závoj. Baterka mimo záběr je umělá lampa, kterou uživatel umístí sám.

- **Hledání lamp.** `LensSel*` hledá přepálená místa v překrývající se hrubé mřížce, slunce hledají `LensFindSun` a `LensFindHiddenSun`. Všechny meze jsou plynulé, protože ostrý práh dělá blikání. Vedoucí lampa dostane pruhy, slabší jen záři.
- **Schránky v obraze.** Seznam lamp, vzdálenost ostření, třetí číslo, mřížka záře a světlo za okrajem leží v horních dvou řádcích vrstvy popředí. Kdo tam přidá něco dalšího, rozbije ostatní. Počet volných sloupců závisí na rozlišení.
- **Vzhledy** (`LOOKS`): podle objektivu, Decentní Arcana, Teplé svíčky, Staré sklo, Star Trek, Sci-fi modrá. Číslo vzhledu je pořadí v menu i v kódu.
- **Sady** (`CHAINS`): Čistá, Klasická, Srpky, Hvězdičky, Čárky, Shluk, Staré sklo, Střídmá.
- **Barva.** Studené světlo se podél pruhu mění z bílé přes tlumenou azurovou do šedé a teplé, jantarová do oranžovočervené (`LensStreakDrift`). Mazi to schválil, nesahej na to bez důvodu.
- **Falešné flares ve dne.** Ztmavení expozice dřív udělalo z bílé zdi lampu. Skript teď posílá expozici, kontrast a vyvážení bílé a `LensPlain` je před hledáním vrátí. Sytost skript přečíst neumí: při 0,5 a méně zhasne flare slunce. Zhasne i při vyvážení bílé od +0,75. Pět denních scén v harnessu nemá flare od -4 do +5 EV.
- **Zbývá:** slunce za listím nebo sloupkem dál poskakuje, velmi blízké svíčky se slévají, Star Trek na lustru je přeplácaný.

## Okna, barevné profily a split tone

Okna (`LensWindows`) počítají ve světle před filmovou křivkou: vyvážení, sytost, expozice, kontrast, pak zpět přes křivku. Jasná místa berou polovinu síly. Do +2 EV je to bezpečné, při +3 EV se teplá zeď u lampy přepálí a téměř bílé nebe při -3 EV zešedne. Ve hře vyzkoušená všechna čtyři okna.

Profily (`LensColourLook`) pracují v OKLab a jsou to vlastní vzorce, žádné cizí LUT. Studený nádech se na kůži zeslabuje (`guard`), jen v Americké noci ne. Obraz ve hře odpovídá výpočtu v `looks.py` na 0,1 až 0,2 stupně z 255, takže vzhled jde ladit nejdřív v Pythonu na snímku ze hry. Bez profilu a se split tone na 0 se nezmění ani bit (harness).

Barevnou tabulku enginu jsme nepoužili: platí před zrnem, kontrastem i hloubkou ostrosti, takže by měnila hledání lamp, a má jen 16 kroků na barvu.

Americká noc je pro denní záběry, v tmavé síni je skoro černá. Teplý film je ve světle svíček blízko obrazu bez profilu. Na HDR vyladěné nejsou.

## Harness mimo hru

`shaders/harness/engine_run.py` spustí přes `wgpu` na grafické kartě přesně to HLSL, které vyrobil build, ve stejném pořadí průchodů a se stejnou float aritmetikou jako hra. Vstupem jsou zachycené scény se skutečnou hloubkou: `A11_depth`, `B04_stable`, `B08_flowers`, `B12_candle`, `B22_pair` (1920x1080), `TREE`, `TREE2` (3440x1440), a syntetické scény.

Dokazuje shodu dvou buildů bit po bitu, správnost balení, tvar disků, blikání při posunuté hloubce, absenci NaN a poměr cen.

| Skript | K čemu |
|---|---|
| `codes_check.py`, `carrier_check.py`, `window_check.py` | balení čísel, okna |
| `compare.py`, `check_play.py`, `check_look.py` | rozdíl proti vydané verzi: fotka a běžící scéna |
| `look_check.py` | profily, nulový stav, pruhy, cena |
| `check_nan.py`, `check_missing.py` | neplatné hodnoty, chybějící vrstva popředí |
| `measure.py` s `truth.py` | srovnání s pomalým správným výpočtem čočky, hlavně listí |
| `verify.py`, `blink.py`, `check_flicker.py` | blikání stojícího obrazu a posunu |
| `torch2.py` | ostrý plamen louče a věci, které se za něj nesmějí vydávat |
| `exposure.py`, `sel_approach.py` | falešné flares při změně expozice a barev, chůze k lampě |
| `flares_sheet.py`, `ghosts_sheet.py`, `windows.py` | přehledy flares, odlesků a oken |
| `check_swirl.py`, `check_sheet.py`, `petz.py` | tvar disků podle posuvníku a objektivu |
| `check_cost.py` | milisekundy po průchodech, střídavé běhy |
| `speed.py` | totéž s `--direct` jako ve hře, k tomu rozdíl obrazu proti vydané verzi a výřez nejhoršího místa |

Skripty se pouští přes `shaders/harness/run.sh`. Srovnávací berou vydanou verzi, kterou postaví `shaders/baseline.sh v1.8.0`. Scény, překladače a vydané buildy leží mimo repozitář ve složce z proměnné `CINEMA_LENSES_DATA` (viz `tools/place.py`).

Hledání falešných plamenů přes všechny scény, objektivy a expozice a měření disků Petzvalu proti fotkám dělaly jednorázové skripty, které v repozitáři nejsou.

### Co harness neukáže

- Vyhlazování a upscaler hry, pohyb postav a plamenů, barevnou tabulku hry, skutečné menu, NVIDIA a HDR.
- Zachycené scény nemají nic těsně u kamery a u květin hloubka o 1 až 2 pixely nesedí.
- Které parametry engine cestou přepíše. Právě tak prošlo třetí číslo flares.
- Dva vážné kazy (bílé obrysy listů, ostré kusy zdi u hlavy) našla před vydáním 1.7.0 až prohlídka obrázků ve hře, i když zkoušky v harnessu prošly. Změnu obrazu vždy prohlédni i ve hře, v plném rozlišení.

## Kolik to stojí

Snímky za vteřinu ve hře, 3440x1440, RX 6800 XT, stejné místo, dva průchody v každé verzi (31. 12. 2026):

| Co | 1.7.0 | 1.8.0 |
|---|---|---|
| hraní (mod nic nekreslí) | 69,1 a 69,0 | 68,5 a 68,6 |
| fotka bez objektivu | 69,8 a 70,5 | 69,2 a 69,6 |
| fotka, Arcana 45 | 26,0 a 23,8 | 26,0 a 26,2 |
| fotka, Arcana 45, flares a halation | 22,3 a 20,7 | 22,3 a 22,5 |
| zastavený obraz po F3, Arcana 45 | 36,9 a 37,3 | 37,3 a 36,2 |

Milisekundy v harnessu, 3440x1440, stejná karta, vedle běžela hra, takže platí hlavně poměry:

| | 1.5.4 | 1.6.0 | 1.7.0 |
|---|---|---|---|
| fotka, průměr 4 objektivů | 40,1 | 48,4 | 43,1 |
| fotka, Petzval | 52,9 | 54,9 | 47,3 |
| kvalita běžících scén | 3,23 | 3,25 | 1,80 |

Ve fotce 1.7.0 stojí sběr 19,2 ms, složení 14,9 a první průchod 7,9. Halation na 100 přidá kolem 3,9 ms, okno 0,1 až 0,2 ms, profil 0,16 až 0,25 ms. Běžící rozhovor, sonda a Windows změřené nejsou.

Zrychlení 1.8.2 proti 1.8.1, ve hře (1. 1. 2027, 3440x1440, RX 6800 XT, den, postava před stěnou, medián ze čtyř kol, samotná hra 14,4 ms):

| | 1.8.1 | 1.8.2 | cena modu |
|---|---|---|---|
| fotka, Arcana 45 | 25,2 | 35,8 | 25,3 na 13,5 ms, o 46 % méně |
| totéž, flares a halation | 21,8 | 31,1 | 31,5 na 17,8 ms, o 44 % méně |
| zastavený obraz po F3 | 36,6 | 42,9 | 12,9 na 8,9 ms, o 31 % méně |

Měření je z verze těsně před poslední úpravou (méně vzorků pro střední rozostření Arcan). Ta ubrala v harnessu další 1 až 2 ms u `B22_pair` a `B04_stable`, ve hře změřená není. Jednotlivá kola se liší až o 15 %. Při hraní stojí vypnutý mod 0,04 ms navíc v posledním průchodu, tam není co získat.

Obraz fotky už s 1.8.1 není bit po bitu stejný, Mach to výměnou za rychlost dovolil, když rozdíl nebude vidět. Proti 1.8.1 se ve výchozí fotce změní o víc než 8 stupňů z 255 nejvýš 0,07 % bodů, hlavně na hranách. V místech s největším rozdílem není ve výřezech vedle sebe poznat, Mach ani Mazi to ale ještě neposoudili. Chvění stojícího obrazu (`blink.py base,next photo`) kleslo z 0,099 na 0,077 % bodů. Barevné profily a okna jsou stejné bit po bitu.

Čím se to zrychlilo:
- **Sběr po kolech.** Velké jádro se bere ve čtyřech až pěti kolech a skončí, když se průměr nemění (`LENS_SETTLED`) nebo je okolí rovné. Šestnáct vzorků u středu musí být vždy v prvním kole, jinak se vedle ostrých věcí ztratí světlo.
- **Čtveřice bodů.** Karta kreslí bloky 2x2. Kde je rozostření velké a stejné, dělí si čtyři body jedno jádro a sečtou je přes `ddx_fine` (`LensQuadSum`). O tom, jestli se to stane, musí rozhodnout celý blok stejně. Stejně se dělí halation a denní světlo.
- **Druh okolí** (`LensKindOf`): kde je všechno ostré, rozmazané nebo měkké bez hrany, `LensComposite` neběží.
- **Hrany:** barvy obou stran se hledají jednou ze středního vzorku (`LensRimSplit`), rovné plochy jdou zkratkou. Její síla se musí brát z rozsahu okolí, z jednoho bodu se listí chvělo.
- **Méně vzorků, kde to není vidět:** Arcany od středního rozostření 1,1 místo 1,8 vzorku na bod (`LensTaps`), pozadí za hranou 160 místo 640 a víc (`LensWithBehind`), výplň za popředím 16 směrů místo 24 (`LensFillHidden`). Popředí má dál 520: stejné číslo čeká i první průchod a vyhlazení.
- **Práce navíc:** hledání slunce v tmavém obraze, lampy a záře při vypnutých flares a halation, světlo filmu v texelech, které nikdo nečte.

Jak měřit: `shaders/harness/run.sh --direct speed.py NAME=SLOŽKA` dá milisekundy i rozdíl obrazu, přepínače `--flares`, `--scene`, `--moving`. Bez `--direct` překládá shadery wgpu a hlavně u složení lže: bral 314 registrů tam, kde ovladač sám jen 180. Skutečná úspora ve hře byla vždy větší než v harnessu. `halation` se v modifikátorech píše `flare=dict(halation=0)`, samotné `halation=0` se ignoruje.

Co nepomohlo nebo kazilo obraz:
- číst čtyři vzorky sběru najednou (o 30 % pomalejší), otáčet směr místo `sincos`, vnořená smyčka kol místo jedné ploché,
- zkratky uvnitř a vně disku v `LensPupil`, kratší hledání druhu okolí pro jeden vzorek,
- tři vzorky aberace místo pěti: ve hře jen o procento méně, ale v zastavené scéně se změní 13 % bodů listí,
- jeden společný filtr pro měkké plochy i aberaci a pevný strop 400 vzorků: viditelně jiné hrany a květiny zblízka.

Velká pole v kódu fotky přetekla registry karty a zpomalila i běžící scény, protože jde o tentýž shader. Větev pro scény proto drž oddělenou přes `[branch]` a po větší změně změř obě kvality (`check_cost.py`, přepínač `--game`). Méně vzorků pro celý sběr bylo na obraze vidět, hlavně u disků s výrazným okrajem.

## Co se zkoušelo a nevracet bez nového nápadu

- Kreslit sklo v posledním průchodu. Vedle RainLightingFix neběží.
- Zesilovat světlo v mezerách listí nebo míchat nebe jako čisté světlo. Koruny se roztrhají.
- Rozhodovat podle hloubky jediného pixelu (ostrý, rozostřený, plamen). S upscalerem to bliká.
- Hledat patu plamene sledováním jasu dolů. Trhá osvícenou slámu a nechává kopie kolem malých loučí.
- Hledat ostrý plamen i v běžící scéně. Cena vyrostla z 2,4 na 4,4 ms.
- Popředí v plném rozlišení místo vrstvy. Dělalo dvojité obrysy.
- Pravidlo "ve dne se počítá jen slunce" bez výjimky pro oheň. Lampě zblízka zhasne flare.
- Dělit sílu všech lamp tou nejsilnější. Při každé změně vedoucí lampy přeblikne celý obraz.
- Uzavřené kroužky v řadě a rovná trubka jako hlavní pruh. Vypadá to nakresleně.
- Aberace ze tří posunutých kopií. Vypadá jako 3D brýle.
- Ztmavovat rohy prostým násobením. Barvy zešednou a na nebi jsou vidět pruhy.

## Vkus Maziho a Macha

Mazi je kameraman a barví v DaVinci Resolve. Jeho slovo o obraze rozhoduje, Mach vybírá mezi návrhy.

**Pochváleno:** Arcana (kvůli ní mod vznikl v téhle podobě), bokeh už ve verzi 1.2, flares svíček a louče, venkovní slunce ("bozi"), studené flares po předělání ("Good job, mega happy"), rozsah eliptičnosti a víru do 300 ("Funguje jak má"), stromy od 1.5.3.

**Odmítnuto nebo ošklivé:**
- silná aberace hned po spuštění, hlavně ve dne; v noci mu vadila míň. Chce ji jemnou a vkusnou,
- flare jako jedna tenká čárka a studené flares "futuristické"; chce víc prvků a organický vzhled,
- vzhled Star Trek. Smí zůstat, ale na konci seznamu a nikdy jako výchozí,
- poduškové zkreslení tam, kde má být soudek,
- halation jen kolem lamp. Má platit pro celou fotku, 0 nic, 100 jemně, 200 zřetelně,
- rozostření a viněta při hraní. Od 1.8.0 mod při hraní nekreslí nic,
- jakékoli rozostření v širokých záběrech a rozmazaný obličej v rozhovoru,
- rozostření ve scénách naplno jako výchozí. Výchozí je ultra jemně.

**Výchozí fotka** podle jeho přání: Arcana 45 na 21 mm, flares vypnuté, halation 0, mřížka vypnutá. Vybrat jiný objektiv nastaví jeho vlastní ohnisko.

**Pro změny z toho plyne:** nové efekty začínají vypnuté nebo jemné, extrém patří na konec posuvníku. Schválené flares a disky při 100 drž beze změny a dokaž to srovnáním buildů. Vlastnost skutečného skla má přednost před efektem, výjimkou je aberace. Mach nechce technické volby v menu a věc, která je tam dvakrát.
