# Jak se chová hra

Chování hry Kingdom Come: Deliverance II 1.5.6 (CryEngine, DX12), o které může změna skriptů zakopnout. Skripty modu jsou `mod/lenses.lua.in` (hlavní, tabulka `M`), `mod/panel.lua.in` (menu, tabulka `P`), `mod/hands.lua.in` (okna myší, tabulka `H`) a `mod/pad.lua.in` (ovladač, tabulka `M.pad`). Klávesy, řádky menu a texty vyrábí `tools/buildgame.py`.

Odkud tvrzení je:

- **(hra)** viděno nebo naměřeno v běžící hře.
- **(kód hry)** přečteno v disassembly `WHGame.dll` nebo v datech hry, v běžící hře neověřeno.
- **(mod)** takhle s tím počítá dnešní kód modu. Kde je to potřeba, je napsané, jestli to někdo viděl.

Slovník: "fotomód" je fotomód hry (F1), "zmrazená scéna" je zastavení modem (F3, `M.still`), "záběr" je dialog nebo filmeček (`M.shot`), "krok" je jedno zavolání `M.Step`.

## Co Lua umí a neumí

- Je to Lua 5.1. Chybí `io`, z `os` zbyly jen `clock` a `time`, `loadlib` je prázdný. Skript nemá kam zapsat, volby modu proto končí s vypnutím hry. (kód hry)
- Hlavní blok skriptu smí mít nejvýš 200 lokálních proměnných. Teď je jich na nejplnějším místě 188, počítá je `tools/locals.py`. Nové věci dávej do tabulek nebo do bloku `do ... end`.
- `loadfile` ve hře funguje i na cestu mimo hru a hodí se k vývoji. Ve vydání být nesmí, hlídá to `tools/release_game.py`.
- `System.GetPostProcessFxParam` a `System.GetCVar` vracejí číslo nebo text, proto kód všude volá `tonumber(...) or 0`. Volání filmů Flash vracejí text také.
- `clr_VisualArtifacts_ColorTint` jde zapsat, ale ne přečíst. Vstupem je tabulka `{ x, y, z }`. (mod)
- Řádky fotomódu typu `EngineParameter` (barvy tří světel, sytost, zrno) Lua neumí číst ani psát. Číst se dají jen z filmu menu, psát oklikou přes `writeByGame` v panelu. (hra)
- Neexistuje dotaz "míří lukem", "běží minihra" ani "je otevřený inventář". (kód hry)
- `System.LoadTextFile` čte i soubory z paků. Mod tím ověřuje verzi shaderů a seznam počasí.

## Jak mod dostává krok v každém snímku

- `M:OnGameplayStarted` spustí řetěz `Script.SetTimer(0, run, {}, true)`. Časovač s nulou přijde jednou za snímek. Čtvrtý argument `true` ho drží i při pauze, bez něj by ve fotomódu nic neběželo. (hra)
- Nahrání uložené pozice zahodí všechny časovače. Každý start proto zakládá nový řetěz a zvedne `M.chain`, starý se podle čísla ukončí sám.
- Pořadí ve snímku je časovače, pak kamera filmečku, pak skripty entit. Zápis z časovače tedy kamera filmečku ve stejném snímku přepíše. (hra)
- Krok po kameře filmečku dává neviditelná entita třídy `Fog` (`M.KeepHook`). Její skript v každém snímku volá jen `SetFog` a mod si tu metodu nahradí za `M.AfterFilm`. Entita žije jen během filmečku a chvíli po něm.
- Chyba v kroku nesmí řetěz zastavit. `M.Tick` ji chytí, uvolní zmrazenou scénu, vrátí hodnoty hry a zapíše ji jednou do logu s předponou `[CinemaLenses]`.
- Volání hry může selhat uprostřed vracení. `M.GiveBack` ho zkouší znovu až 60 kroků. Dřív po jediné chybě zůstal čas zastavený.

## Ve kterém stavu hra je a jak se to pozná

| Stav | Podle čeho ho mod pozná | Na co pozor |
|---|---|---|
| Hraní | `M.shot` je nil | Mod nic nekreslí. Drží jen volbu "úplně vypnuto" přes `r_DepthOfField`. |
| Dialog | `player.human:IsInDialog()` a kamera mimo oči hráče | Hra píše `Dof_User_*` v každém snímku. |
| Filmeček z editoru enginu | `M.WatchFilm`: pohnutý parametr `Dof_FocusMinZ` | Poznán až po dvou snímcích. |
| Jiný filmeček | `Dof_User_Active` a kamera daleko od hlavy hráče | Trvá, dokud se kamera nevrátí do očí. |
| Fotomód | `Dof_Active` a značka `Dof_CenterWeight` = 7 | Akce kláves se do Lua nedostanou. |
| Zmrazená scéna | `M.still` | Čas stojí na `t_Scale` 0, hra sama v pauze není. |
| Menu hry | `Dof_User_FocusDistance` 0 a `Dof_User_BlurAmount` 1 | Rozsah nechává menu, jaký ho najde, nesmí se porovnávat. |
| Páčení zámku | `Dof_User_*` přesně 1, 0.1, 1 | Ve hře se stavem "vypnuto" nezkoušeno. |
| Kapsářství | `player.human:IsPickpocketing()` | Ve hře se stavem "vypnuto" nezkoušeno. |
| Inventář, mapa | `System.GetCurrTime()` se 0.25 s nepohne | Vlastní rozostření hra nezapíná. |
| Nahrávání | událost `OnUnloadStart` | Skutečné nahrání uprostřed F3 nikdo nezkusil. |

Rozhoduje `M.Shot`, `M.HasMenuBlur` a `M.IsGameBusy`. Obrazovky, které mají rozostřené pozadí od hry, si ho nechávají i ve stavu "úplně vypnuto".

### Fotomód

- V dialogu, filmečku, obchodě, nahrávání, přeskakování času a kapsářství ho hra neotevře. Zákaz je konstanta v kódu hry, z Lua ani z dat ho nejde obejít. (kód hry) Proto existuje vlastní zmrazení na F3.
- Řádky pocházejí z tabulky `Libs/Tables/Photomode/PhotomodeMenu.xml`, kterou mod nahrazuje celou. Řádek s `UseDefault="true"` se nastaví při každém otevření, při zavření hra vrátí původní hodnoty. Skryté položky (`PhotomodeSettingHidden...`) nastaví hodnotu bez řádku, tak se zapíná i značka modu.
- Id řádků `Control_N` se počítají dál přes všechna otevření. První číslo hledá `M.FirstMenuRow`: `GetValue` vrací -1 jen pro neexistující řádek.
- Otevřené menu hodnoty znovu nečte. Co změní skript, musí mu říct `M.TellMenu`.
- Mřížku fotomód při každém otevření přenastaví, volbu hráče drží `M.grid`. (hra)
- Změněnou sytost, zrno a barvy světel si fotomód pamatuje do další návštěvy. Výchozí hodnotu proto drží `P.FindOwn`. (hra)
- Kamera zůstává do 5 m od Jindřicha a asi 15 cm od zdí a těl. Skript to nezmění. (hra)
- Rychlost `wh_photomode_CameraBaseSpeed` si hra přečte jen při stisku klávesy. Měkký rozjezd proto nejde: verze, která přidávala za jízdy, jela na čtvrtinu slíbené rychlosti. (hra)
- Nejpomalejší pohyb je asi 2.6 cm/s. Pod ním zaokrouhlení polohy stáčelo kameru až o 39 stupňů stranou, spodní mez počítá `slowest`. (hra)
- Pohybová klávesa držená ve chvíli, kdy fotomód přijde o mapu kláves, nechá kameru jet dál. `M.StartEdit` čeká, až kamera stojí. (mod)

### Dialogy

- Standardní dialogové kamery počítá hra, ostření jde za obličejem s odchylkou do 9 cm. Kamery postavené ručně v questech mají ostření často na kulaté hodnotě vedle obličeje nebo 0 a schovávají to širokým rozsahem. (hra a data)
- 4452 z 10942 kamer v datech má rozostření vypnuté. `Dof_User_Active` 0 tedy neznamená "není dialog".
- V dialogu hra kreslí kopie lidí se jménem `DialogTwin_JMENO`. Originály stojí neviditelné jinde a v jiné póze. Kopie se na místa dostanou až v prvních snímcích po střihu, mod jim dává 0.15 s. (hra)
- Kamera, úhel a ostření se při střihu mění ve stejném kroku. (hra)
- Po dialogu zůstanou v `Dof_User_*` hodnoty 0.5, 1, 1. Nejsou to hodnoty záběru.
- `IsInDialog()` zůstává pravda i během stmívačky na konci lekce, konec dialogu podle něj včas nepoznáš. (hra)

### Filmečky

- Filmečky z editoru enginu píšou `Dof_Active`, `Dof_FocusDistance`, `Dof_FocusRange` a `Dof_BlurAmount` v každém snímku. Na konci nechají `Dof_Active` 0, uklízí po nich `M.EndFilm`.
- Mod je pozná tak, že k `Dof_FocusMinZ` přičte tisícinu a hlídá, jestli se hodnota dvakrát po sobě pohne. Široký filmeček spuštěný ze hry má proto první dva snímky rozostření hry. Je to známá mez, `test/flow.lua` ji má zapsanou.
- Předtočená videa (desítky položek v tabulce hry) mod ovlivnit nemůže.
- Ve hře se zkoušely jen sekvence spuštěné skriptem, hlavně `setkaniVRatbori_retinueLeave`. Skutečný příběhový filmeček se střihy nikdo nezkusil.

### Boj a stavy hráče

- Od 1.8.0 se při hraní nic nekreslí, takže boj nemá vlastní větev. Kdyby se objektiv do hraní vracel, `player.soul:IsInCombatMode()` a `player.player:IsLockedToOpponent(id)` existují (kód hry), událost pro boj hra nemá.
- Zranění a zpomalení času používají `FilterRadialBlurring_*`, opilost a jed `FilterChromaShift`, berserk `FilterArtifacts_Grain`. Tyto parametry si mod půjčuje jen ve fotomódu a ve zmrazené scéně. (kód hry)

### Menu, obchod a nahrávání

- Menu hry si při otevření uloží osm hodnot rozostření a při zavření je vrátí, včetně hodnot, které tam zrovna měl mod. Zbytek po objektivu uklízí `M.CleanUp`. (kód hry, vracení ověřeno ve hře)
- F3 funguje i v obchodě a dá objektiv přes seznam zboží. Esc tam pak nepomůže, pustí to jen druhé F3. Stejně se chovala verze 1.7.0. (hra)
- Po `OnUnloadStart` může ještě přijít krok starého řetězu a zapsat hodnoty zpátky. Proto funkce nejdřív zvedne `M.chain` a teprve pak uklízí. (nalezeno mimo hru)
- Po nahrání může být `player` nová tabulka, `M.BindKey` na ni znovu napojí `OnAction`.

## Klávesy, mapy a stmívačky

### Mapy, priority a výlučnost

Priority jsou v `Libs/Config/defaultProfile.xml` hry. Zapnutá mapa s `exclusivity="1"` umlčí všechny mapy s nižší prioritou.

| Priorita | Číslo | Kdo ji má |
|---|---|---|
| `default` | 1 | pohyb a boj pěšky |
| `gameplay` | 3 | jízda na koni, sezení (výlučné) |
| `minigames` | 5 | `dialog`, páčení, kapsářství (výlučné), otevření fotomódu |
| `apse_base`, `apse` | 7, 8 | inventář, obchod |
| `cutscenes` | 10 | `cutscene`, `text_cutscene` (výlučné) |
| `menu` | 11 | menu hry, konec hry (výlučné) |
| `overlays` | 12 | nahrávání, `photomode_base`, `photomode_camera`, `photomode_menu` (výlučné) |
| `cheats` | 13 | mod: `cinema_lenses_f2`, `cinema_lenses_f3` (nevýlučné) |
| `minigames`, `cutscenes` | 5, 10 | mod: `cinema_lenses_pad_talk`, `cinema_lenses_pad_film` (nevýlučné, jen v běžící scéně) |
| `fader` | 15 | `fader`, `fader_fading`, `no_input` (výlučné) |
| `platform_interrupt` | 16 | mod: `cinema_lenses_still_move` (výlučná, jen za F3 a při otevřeném panelu nebo editoru) |

### Zatuhnutí na konci lekce: stmívačka bere klávesy

- Jak se projeví: hráč stiskne F3 ve chvíli, kdy hra začíná stmívat (konec placené lekce, přeskočení času). Obraz stojí, nefunguje žádná klávesa ani druhé F3 a hru jde jen zabít.
- Příčina: stmívačka zapne mapu `fader` s prioritou 15, která vezme klávesy všem pod sebou. Skončit nemůže, protože mod drží čas na nule. Mapy modu měly 12 a 13, chyba je i v 1.7.0. (hra)
- Pravidlo: mapa zmrazené scény musí stát nad `fader` a musí sama obsahovat F2, F3 a F4. Hlídá to `test/repairs.lua` s modelem map v `test/keymaps.lua`.
- Ve stmívačce za běhu mod klávesy neslyší, takže stmívačku samotnou zmrazit nejde. Ve hře je oprava ověřená na lekci, u filmečku končícího stmívačkou ne.

### Jak klávesa dojde do skriptu

- `ActionMapManager.LoadFromXML` mapy jen přidává a existující jméno odmítne. Změna map proto platí až po restartu hry.
- Akce bez obsluhy v C++ dostane `player.OnAction(self, action, activation, value)`. Mod funkci na hráči obalí a cizí akce posílá dál původní obsluze. `activation` je "press", "release" nebo "hold", myš posílá osy `maxis_x` a `maxis_y` s hodnotou.
- V pauze hry (`CryAction.PauseGame`) nepřijde do Lua žádná klávesa. Proto F3 hru nepauzuje a zastavuje jen čas. `PauseGame(false)` navíc zruší i důvody pauzy, které patří menu. (kód hry)
- Ve fotomódu nepřijde do `OnAction` nic, ani když má mod vlastní mapu zapnutou. (hra) Zapnutí `cinema_lenses_still_move` tam slouží jen k tomu, aby klávesy nedostala hra. Klávesy tam čte neviditelný film `CinemaLensesKeys` s `keyevents="1"`: zvláštní klávesy hlásí kód a stisk i puštění, písmena a číslice jen napsaný znak, který se při držení opakuje.
- Znaky závisejí na rozložení klávesnice, proto `DIGITS` zná i české číslice. Q, E, R, T, X, M a O potřebují latinku.
- Fotomód jedná při puštění klávesy: E fotí, X skryje nápovědu, M přepne menu, Esc zavře. Kdo klávesu spotřebuje při stisku, musí ji hře zatajit až do puštění (`M.EndEdit`, `pass` a `stepAside` v panelu).
- Mapy `photomode_*` po odchodu z fotomódu nezapínej. Jsou výlučné a hráč by přišel o ovládání hry.
- Tři ze zhruba 75 stisků M jednou nezavřely menu fotomódu, v dalším kole z asi 125 žádný. Příčina není známá.

### Ovladač

Zkoušeno ve hře s virtuálním ovladačem Xbox, u ostatního je napsáno (kód hry).

- Tlačítka mají v mapách atributy `xboxpad` (`xi_a`, `xi_back`, `xi_triggerl_btn`, páčky `xi_thumblx`) a `pspad` (`pad_cross`, `pad_touch`, `pad_l2`, `pad_sticklx`). Platí obojí naráz. Seznam drží `tools/pad.py`.
- Fotomód otevírá View a Menu zároveň (`photomode_enable`). Uvnitř hra používá A fotka, X nápověda, Menu nastavení, B konec, Y výchozí, LT a RT nahoru a dolů, obě páčky a kříž.
- V rozhovoru hra používá Menu, A, B, Y (zločiny) a kříž s páčkami, ve filmečku jen Menu a B. LB, RB, X a stisky páček jsou tam volné. View není: otevírá nápovědu (`help_dialog`) a zavírá rady (`close_tutorial`), a tyhle mapy nejsou výlučné, takže by tlačítko dostal i mod.
- Při hraní není volné žádné tlačítko. (data hry)
- `wh_ui_InputDevice` říká, co hráč právě drží: 1 klávesnice a myš, 2 Xbox, 4 nebo 16 PlayStation (kód hry). Mění ji každý vstup, i ve fotomódu. Skript ji jen čte.
- Ve fotomódu do `OnAction` nepřijde nic, protože hra je v pauze a hráčova obsluha akcí pak končí hned na začátku. Tlačítka tam proto čte graf `CinemaLensesPad`: uzel `Input:ActionMaps:ActionListener` hlásí stisk i puštění tlačítek přiřazených akci `mapa:akce`, i když mapa není zapnutá a hra stojí, a volá funkci `Pad` filmu `CinemaLensesKeys`. Poslouchat začne až po `UIAction.StartAction`, spouští ho `P.Forget`. (hra)
- Uzel `Input:Key` ve vydané hře nehlásí nic, ani s `NonDevMode`. (hra)
- **Po přepnutí map pošle hra stisk ještě jednou**, i hned po puštění, a to skriptu i mapám, které se právě zapnuly. Tlačítko, které ukončilo pauzu, tak při hraní spustilo svou akci ve hře, View třeba otevřelo čekání. Pauzu proto `M.pad` začíná a končí až 0.03 s po puštění a opakovaný stisk zahazuje `Pad.IsEcho`. (hra)
- **Hra přijme tlačítko jen v mapě, která byla zapnutá už při stisku.** Vzor z klávesnice, předat klávesu mezi stiskem a puštěním, u A a Menu nefunguje. Při ovladači proto zůstává `photomode_base` zapnutá i pod otevřeným menu a panel se před fotkou jen schová. (hra)
- Filmy samy ovladač nerozliší: klávesovou událost dostanou i pro něj, ale s kódem 0. (kód hry) `cry_onController` volá jen hra sama pro svoje obrazovky.
- **Levá páčka hýbe kurzorem myši** (`r_MouseControllerEmulation` 1), dokud je kurzor zapnutý. Menu by si jí samo vybíralo řádky, proto panel při ovladači události myši kromě puštění tlačítka zahazuje.
- Ikony tlačítek jsou v `Libs/UI/Textures/buttons`, panel si je bere stejně jako filmy hry.

## Filmy Flash a grafy UIAction

### Filmy

- Vlastní filmy jsou `CinemaLensesHands` (vrstva 57), `CinemaLensesPanel` (58), `CinemaLensesMessage` (59), `CinemaLensesKeys` a `CinemaLensesWindows` (60). Kreslí i při zastaveném čase. (hra)
- Filmy, jejich popis v `Libs/UI/UIElements`, grafy a mapy kláves se načítají při startu hry. Po jejich změně nestačí nahrát skript, hra se musí restartovat.
- Film se nesmí měnit uvnitř události, kterou zrovna hlásí. Události čekají ve frontě (`P.queue`, `H.events`) na další krok.
- Každé otevření ověřuje `IsReady`. Když panel neodpoví, nastoupí stránka hry a pak čistý text (`M.menuNames`).
- `UIAction.SetVisible("Menu", 0, "_root", false)` schová i menu pauzy, obě používají stejný film. Musí se vrátit, dělá to `P.Close`.
- `UIAction.IsVisible(element, instance, clip)` říká, jestli je vidět klip uvnitř prvku, ne jestli je prvek otevřený.
- `gfx_draw` 0 schová celé rozhraní včetně menu modu, `hud_hide` nedělá nic. (hra)
- `System.DrawText` nemá česká písmena, záložní textové menu je proto anglicky.

### Ztracený druhý klik

Hra hlásí druhý stisk dvojkliku jako puštění tlačítka. Šest rychlých kliknutí na přepínač ho změnilo jen třikrát. (hra) Puštění bez stisku do 0.6 s od posledního puštění se proto bere jako stisk. Je to na dvou místech, v `tools/panel.as` a v `H.Take`. Každý nový film s tlačítky to potřebuje také.

### Grafy

- Graf ze složky `Libs/UI/UIActions` spouští `UIAction.StartAction(jmeno, { argumenty })`. Výsledek přijde o několik snímků později nebo vůbec, takže každé čekání má časový limit a náhradní cestu.
- `CinemaLensesView` dá obraz pohledu svázanému s entitou, `CinemaLensesPlayerView` pohledu hráče (`tools/view.py`), `CinemaLensesWeather` nahraje seznam počasí (`tools/weather.py`).
- Úhel musí do uzlu `Camera:View` přijít společně s `Enable`, samotný by mířil na pohled, který nemusí existovat.

## Proměnné a parametry půjčené jako nosiče

Shader nemá vlastní vstupy. Hodnoty nesou proměnné a parametry, které hra nepoužívá, nebo je používá jinde.

| Skupina | Kde je v kódu | Čemu ve hře patří |
|---|---|---|
| Řádky menu jako proměnné | `CV`, `WINDOW`, `GRADE` v `tools/buildgame.py` | zbytky multiplayeru a ladění enginu, čtenář nenalezen |
| Řádky menu jako efekty | `FX` tamtéž | `Dof_User_*` a `Dof_BlendSpeed` dialogům, `FilterRadialBlurring_*` zranění |
| Kód rozostření | `Dof_BlurAmount`, `Dof_FocusMin`, `Dof_FocusMax`, `Dof_FocusLimit` při `Dof_FocusRange` -1 | filmečkům a menu |
| Kód skla a flares | `r_dofMinZ`, `r_dofMinZScale`, `r_dofMinZBlendMult` | blízkému rozostření hry |
| Okna | `WINDOW_CODES` v `mod/lenses.lua.in` | rušení obrazu, zrno, barevný posun |
| Profil a split tone | `clr_VisualArtifacts_ColorTint` | nikomu, hra s ním nehýbe |
| Spínač průchodu přes obrazovku | `VisualArtifacts_Interlacing` 0.02 | prokládání obrazu |

- Při hraní a v běžícím záběru nikdy nepiš nosiče řádků z `FX`. Nastavení se tam bere z `M.scene`, jinak bys přepsal dialog nebo zranění.
- Novou proměnnou vyber bez příznaku cheat a bez ukládání na disk, ověř ve hře, že drží zlomky, a zapiš ji do `CV`. Proměnné, které ukládá profil hry, nejsou volné.
- Vše jde přes 32bitová čísla, celé kódy proto musí být pod 2^24. `M.SendPhotoGlass` si číslo přečte zpátky, a když nesedí, pošle prostý kód.
- Část parametrů hra vyhlazuje v čase. Kód na půli cesty je jiný platný kód a při zastaveném čase se vyhlazování nehne vůbec. Takové hodnoty piš přes `M.SetExact`: jeden zápis posune cíl, druhý s `r_PostProcessParamsBlending` 0 hodnotu samu.
- Vracení musí být také přesné. Spínač průchodu dřív klesal desítky snímků a zůstal na 1e-44 místo nuly. (hra)
- `Dof_FocusMinZ` sdílí konstantu s kódem skla. V klidu má 0.4, nad 0.45 by kód změnil, proto ho mod tehdy drží na nule.
- V jednom kroku piš `Dof_FocusMinZ` nejvýš jednou. Komentář v kódu říká, že hra bere střed hodnot snímku, čtení kódu hry naopak, že platí poslední zápis. Nerozhodnuto.
- Průchod přes obrazovku hra používá na vlastní efekty. Když ho kreslí shader modu, ty efekty v obraze chybí. I proto okna a profily při hraní neběží.

### Vrstvy rozostření hry

1. `Dof_Active` 1 je horní vrstva (filmeček, fotomód, mod). `Dof_FocusRange` pod nulou přepne na `Dof_FocusMin`, `Dof_FocusMax` a `Dof_FocusLimit`.
2. `Dof_User_Active` 1 je vrstva dialogů, menu a miniher.
3. `Dof_Tod_*` je opar denní doby, jen při `r_DepthOfField` 2.

- Horní vrstva nižší schová, rozostření se nesčítají. S objektivem na síle 0 je pozadí dialogu stejně ostré jako bez rozostření. (hra)
- Pod horní vrstvou dialogová klesne k nule a vrací se rychlostí `Dof_BlendSpeed`. Bez hodnoty 1000 je pozadí po střihu čtvrt sekundy ostré, píše ji `M.ShowUserBlurAtOnce`. (hra, se skriptovanou kamerou)
- Vypnutá vrstva dál drží staré hodnoty. Před čtením se ptej na její `Active`.
- Rozostření hry roste s druhou mocninou vzdálenosti od roviny ostrosti a plné je půl rozsahu za ní.
- `r_DepthOfField` je volba hráče (výchozí 2). Má jediného vlastníka, `holdBlur`. Profil hry ji neukládá. (hra)

## Kamera, úhel, blízká a daleká mez

- `System.SetViewCameraFov` bere radiány a napevno nastaví blízkou mez 0.25 m a dalekou 1024 m, hra vidí 8000 m. Krajina za kilometrem zešedla. (hra) Zbyla jen jako nouzová cesta v `M.SetCameraFov`.
- Zmrazená kamera se otevírá vlastním pohledem s entitou `CinemaLensesView`. Vidí stejně daleko jako hra, ale má blízkou mez 25 cm a nový úhel přijde o pár snímků později.
- `CryAction.SetViewCameraByAngles` ponechá blízkou mez a úhel předchozího snímku. Bez vlastního pohledu se takhle kamera umisťuje přímo.
- Půl centimetru umí jen pohled hráče, který bere mez z `wh_pl_NearZ` a úhel z `cl_fov`, i když čas stojí. Mod proto nechá hráče nakreslit jeden snímek a s jeho mezí letí dál (`M.TakeCamera`). Pokus trvá nejvýš sekundu.
- Ten jeden snímek nesmí být vidět. `ImageGhosting_Amount` 1 místo něj ukáže předchozí, ale jen když běžel už dřív, proto dva kroky na 0.1. (hra: ze 14 snímků ve hraní a 14 ve filmečku žádný neukázal cizí místo) Dokud je `M.still.take` nastavené, neměř nic z polohy kamery.
- V dialogu patří úhel dialogové kameře a skript na něj nedosáhne. S jiným ohniskem nebo zoomem zůstane mez 25 cm a kamera ustoupí (`M.StepBack`).
- Hra ukládá úhel do profilu a `cl_fov` s `cl_hfov` se přepočítávají navzájem. Mění se jen na pár snímků, mod vrací `cl_hfov`.
- `CryAction.ResetToNormalCamera` vrátí kameru až v dalším snímku. Do té doby platí `M.isReturning` a nic se neměří.
- Poloha se drží v krocích asi čtvrt milimetru, hrubších dál od rohu mapy. Malé posuny počítej od výchozího bodu, ne od souřadnice mapy. Zblízka by pomalý let škubal, `M.Steadied` to vyrovnává natočením.
- `System.GetViewCameraFov()` vrací svislý úhel v radiánech, `wh_photomode_CameraFoV` a `cl_fov` jsou ve stupních.

## Lidé, kosti, paprsky a tvary

- `System.GetEntitiesInSphere` prochází celý svět a stojí 3.5 až 4.6 ms, smí se volat nejvýš jednou za sekundu. `System.GetPhysicalEntitiesInBoxByClass` s třídami `NPC`, `NPC_Female` a `Player` i s měřením 12 lidí vyjde na 0.083 ms. (hra)
- Hlava je kost `Head` a leží u základny lebky, obličej sahá asi 9 cm před ni. Oči se jmenují `LeftEye` a `RightEye`, nebo `eye_left_bone` a `eye_right_bone`. Ženy mají levou a pravou prohozenou, muži mají kosti očí hlouběji.
- Neznámá kost vrátí nil a zapíše řádek do logu. Neptej se na ni v každém snímku. (kód hry)
- `Physics.RayWorldIntersection(od, smer, ...)` bere směr s délkou, `System.RayWorldIntersection` koncový bod. První umí přeskočit nejvýš dvě entity a vrací `entity`. (kód hry)
- V dialogu paprsek projde lidmi, ve hraném světě narazí na široký svislý tvar dlouho před obličejem. Proto má mod vlastní tvary z koulí a válců mezi kostmi (`HEAD_BALLS`, `BARS`, `M.Bodies`). Jsou stejné pro všechny a neznají široké klobouky, chocholy, zbraně ani koše. (hra)
- Paprsek pro obličej začíná 25 cm před kamerou, protože některé kamery hry stojí uvnitř sloupku. Plamenem paprsek projde a zaostří za něj.
- Zmrazený Jindřich ve hraném světě nemá hlavu a zvenku je to vidět. (hra)

## Čas, zvuk a co po F3 běží dál

- `t_Scale` 0 zastaví hru (hra) i hodiny rozhraní, hlášky hry se pak neukazují vůbec. `t_GameScale` by zastavil jen herní čas. (kód hry)
- Skutečný čas dává `os.clock()`, herní `System.GetCurrTime()`. Pohyb kamery, opakování kláves i mizení hlášek po F3 musí jet podle `os.clock()`.
- Dál běží časovač modu, vlastní filmy, klávesy a zvuk. Zvuk zastavuje `wh_snd_pauseall` a pouští samostatný příkaz `wh_snd_unpauseall`, `wh_snd_pauseall 0` ho nepustí.
- Dál píše i kamera filmečku, proto `Movie.PauseSequences()` a `Movie.ResumeSequences()`. Po puštění začne psát až za pár snímků, mezeru překlenuje `M.bridgedUntil`.
- Skripty entit po F3 kroky nedostávají.
- Hlášky hry a jiných modů počítají čas herními hodinami a visely by po celou pauzu. Ve fotomódu je zavírá `HideInfoText`, ve zmrazené scéně pomůže jen skrýt klip `InfoText`. Vlastní hlášky proto kreslí `M.Say`.
- Pšenice a tráva se pro nový pohled připravují jen za běhu. Bez `e_MergedMeshesForceUpdate` 1 po otočení nebo zoomu zmizí. (hra)
- Ruce a hlavy lidí zůstávají v poslední póze. Kdo zatím nebyl animovaný, má rozpažené ruce. (hra)

## Počasí

- `EnvironmentModule.BlendTimeOfDay` nepoužívej. Zahodí frontu počasí hry, ta se ukládá, a původní počasí z Lua přečíst nejde. (kód hry)
- Mod místo toho nahraje celý seznam počasí znovu tak, že všechny profily vypadají stejně (`tools/weather.py`). Fronta zůstane netknutá a původní seznam vrátí přesně to, co chtěla.
- Při stojícím čase si hra počasí z nového seznamu sama nevezme. `mix` proto na okamžik posune `e_TimeOfDay` a vrátí ji. První snímek ještě ukáže starou směs.
- Déšť se bez běhu času nemění, vynucuje ho `wh_env_RainIntensityOverride` (-1 je vypnuto).
- Mraky se po návratu překreslí nově. Když se počasí hry zrovna měnilo, nebudou stejné jako předtím. (hra)
- Řádek se ukáže, jen když je seznam mapy shodný s tím v modu (`M.HasWeather`). Po aktualizaci hry nebo s jiným modem počasí proto tiše zmizí.
- `EnvironmentModule.ForceImmediateWeatherUpdate()` je v této verzi prázdná, i když ji dokumentace popisuje. (kód hry)

## Uložené pozice a profil

- Do uložené pozice se nesmí dostat pomocné entity ani změněné počasí. Entita po filmečku i světlo na objektivu dostávají `SetFlags(ENTITY_FLAG_NO_SAVE, 0)`, každá další musí také. `CinemaLensesView` příznak nemá, mod ji jen maže po puštění scény.
- V testovací hře se nikdy neukládalo. Že se do pozice nic nedostane, plyne z kódu a z hodnot po návratu, ne z pokusu.
- Do profilu patří úhel pohledu a volby hráče. `r_DepthOfField`, `i_mouse_sensitivity` ani nosiče řádků v něm nejsou.
- `Calendar.SetWorldTime` hýbe skutečným časem světa a ten jde jen dopředu. Nevolat.

## Texty a jazyky

- Texty jsou v `Localization/<Jazyk>_xml.pak`, soubor `text_ui_menus__cinema_lenses.xml`. Řádek má klíč, anglický text a překlad. Mod dodává všech 16 jazyků, které má složka hry. Steam na stránce hry uvádí 15, vietnamština tam chybí, ve hře ale je. (data hry, 1.5.6)
- Česky a anglicky se píše do `T` a `STATES` v `tools/buildgame.py`, ostatních 14 jazyků má soubor v `mod/texts`. U každého překladu leží anglický text, ze kterého vznikl. Když se angličtina změní nebo překlad chybí, mod ukáže angličtinu a `test/languages.py` selže.
- Stejné slovo jako v angličtině musí být v souboru vyjmenované v `same`, jinak ho test bere jako zapomenuté. V `game` jsou lepší názvy řádků hry, které má hra přeložené špatně (náklon kamery jako "Galerie").
- Písmo vybírá hra podle jazyka (`Libs/UI/fontconfig.xml`): čínština, japonština a korejština mají vlastní, všechny ostatní jazyky `Kingdom Come Regular`, které umí cyrilici, vietnamštinu i turečtinu. Tučný řez čínská, japonská a korejská písma nemají, vybraný řádek je tam proto stejně silný. (data hry, viděno v přehrávači menu)
- Popisek se do svého místa zúží sám, hodnota, části záložky, zpráva ani nápověda oken ne. Místa hlídá `test/languages.py` podle šířek znaků ze skutečných písem hry.
- Klíč se píše se zavináčem, `@ui_lens_...`, a překládá se i uvnitř delšího textu.
- Text do XML projde `escape`, protože "Teal & Orange" by jinak soubor rozbil.
- Desetinnou čárku má jen čeština (`P.hasComma` v panelu a vzdálenosti v `buildgame.py`), ostatní jazyky tečku.

## Načítání modu, paků a shaderů

### Mods a Engine

- `Mods/cinema_lenses/Data/*.pak` se připojí pod `data\`. Skript `Scripts/Mods/cinema_lenses.lua` hra spustí sama. Volné soubory vydaná hra nečte, kromě `mod.manifest` a `mod.cfg`.
- Shadery čte hra jen z `engine\`, ze složky `Mods` je dodat nejde. Pak proto leží v `Engine/`. Později otevřený pak vyhrává.
- Ke každému řádku `X.pak` v `Data/pak.cfg` hra nejdřív zkusí `IPL_X.pak` a pak teprve `X.pak`, obojí i po částech `-part0`, `-part1` až do první chybějící. Tak má sama rozdělené `Characters` nebo `Objects`. `Engine/IPL_ShadersBin-part0.pak` se proto otevře bez úpravy `pak.cfg`. Celý `IPL_ShadersBin.pak` vedle částí být nesmí, hra to hlásí jako chybu. (kód hry `1804d45c4` a `1804d46fc`, hra)
- Řádek v `pak.cfg` bez souboru hra přeskočí, sama jich tam pár má. S vykřičníkem na začátku by byl povinný.
- Když `Mods/mod_order.txt` existuje, hra načte jen mody, které jsou v něm. Říká to i oficiální wiki. Mod v něm proto musí být také.
- Tabulku fotomódu smí měnit jen jeden mod, celé soubory se neslučují.
- `IPL_ShadersBin` se otevře před `ShadersBin.pak` a pozdější vyhrává. Přebít jím jde přeložené shadery a tabulku `lookupdata.bin`, ty jsou jen v `ShaderCache.pak` a ten má nejnižší pořadí. Soubory `.cfxb` jsou i v `ShadersBin.pak`, takže na ty je pořád potřeba řádek v `pak.cfg`, jako to dělá RainLightingFix. (hra)
- Hotový shader hledá hra nejdřív v `Saved Games/kingdomcome2/shaders/cache` a teprve potom v pacích. Ukládá si tam varianty, které v pacích chybí, tedy i původní shadery bez modu, a ty by naše zakryly. Při instalaci se proto maže, složka `saves` zůstává. První start pak trvá déle. Přeskočit ji umí jen `r_ShadersAllowCompilation 0`, a to by hra nepřeložila ani to, co jí chybí. (kód hry, hra)
- Náš pak má všechny varianty svých pěti shaderů, takže si je hra při hraní s modem sama nepřekládá a při aktualizaci modu se cache mazat nemusí.
- Pak shaderů a `lens_pack.lua` jsou dvojice z jednoho sestavení. Skript kontroluje číslo verze v `cinema_lenses_version.txt` a při neshodě vypíše hlášku (`M.ShaderProblem`).
- Soubory neměň pod běžící hrou. Jednou po tom přestala odpovídat, příčina je pravděpodobná, ne prokázaná.

### RainLightingFix a jiné mody se shadery

- Hra porovná kontrolní číslo zdroje shaderu v `lookupdata.bin` s načteným `.cfxb`. Když nesedí, zahodí všechny hotové varianty z toho souboru a přeloží si zdroj sama.
- RainLightingFix nahrazuje `posteffectsgame.cfxb`. Bez opravy obraz jen zoomoval a zkreslení, aberace ani viněta nefungovaly, rozostření ano. Příznaky ukázal Mazi na videu, příčina je z kódu hry a oprava je vyzkoušená v testovací hře vedle toho modu.
- Malý pak z `tools/rain.py` dá číslo toho modu jen řádku našeho shaderu. Musí vzniknout z téhož paku shaderů, jinak hra nenajde ani objektivy. Musí se otevřít až po hlavním, proto je z něj `IPL_ShadersBin-part1.pak`. V zipu leží ve složce `CinemaLenses-RainLightingFix`, bez toho modu v `Engine` být nesmí.
- Číslo RainLightingFix je v `tools/rain.py` napevno. Jeho jiná verze okna, profily a zkreslení tiše vypne. Po přidání nebo odebrání toho modu se ten soubor zkopíruje nebo smaže a k tomu se smaže cache.

### Aktualizace hry

Po nové verzi hry zkontroluj: jestli nezačala dodávat vlastní `Engine/IPL_ShadersBin*.pak` (jména by se srazila a odinstalace by smazala soubor hry), soubory hry, ze kterých se staví pak shaderů (`toolchain/`), tabulku fotomódu, seznam počasí ve všech třech mapách, priority v `defaultProfile.xml`, nosiče a `<version>1.5*</version>` v manifestu. Tabulka shaderů v paku je úplná kopie z 1.5.6 a novou by zakryla.

## Volání, která hru shodí, zatuhnou nebo rozbijí

| Volání | Co udělá |
|---|---|
| `human:ForceMount(...)` | Shodilo hru. (hra) |
| `ActionMapManager.IsFilterEnabled(...)` | Hra zatuhla a musela se zabít. (hra) |
| `human:InterruptDialogs()` | Pád po ní nikdo nezapsal, postavu zvedla ze sezení. Zasahuje do běžícího rozhovoru, nevolat. |
| `CryAction.PauseGame(true)` | Mod přestane dostávat klávesy. `false` zruší i cizí pauzy. (kód hry) |
| `t_Scale` 0 bez mapy nad `fader` | Zatuhnutí na konci lekce, viz výše. (hra) |
| `EnvironmentModule.BlendTimeOfDay(...)` | Zničí ukládanou frontu počasí. (kód hry) |
| `System.SetViewCameraFov(...)` | Uřízne krajinu za 1024 m. (hra) |

- Hra bere kolem 9 GB paměti. Když systém zabil proces hry, byla to dvakrát plná paměť počítače, ne mod.
- Pády `gamescope` při druhém nahrávání obrazu patří testovací sestavě, log hry v nich chybu nemá.

## Otevřené jevy hry a co nikdo nezkusil

- Člověk blízko kamery při puštění F3 někdy na jeden snímek trhne hlavou. Není rozhodnuto, jestli to dělá hra, nebo mod.
- Hranaté čtverce na bělmu oka z centimetru kreslí hra, jsou vidět i bez rozostření a bez stínů.
- Po puštění odletěné kamery může být první snímek rozmazaný, nejspíš pohybovým rozmazáním hry.
- Bez vyzkoušení ve hře zůstává HDR obrazovka (kontrast tam má jinou proměnnou, `M.IsHdr`), skutečná Windows s NVIDIA při vydání 1.8.0, nahrání pozice uprostřed F3, odchod do hlavního menu a pád hry uprostřed F3.
