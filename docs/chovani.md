# Co mod dělá a proč

Stav odpovídá verzi 1.8.1. Dokument popisuje chování, které musí zůstat, kdo ho chtěl a čemu brání. Přesný návod pro hráče je v `mod/package/` česky v `CinemaLenses-NAVOD.txt` a anglicky v `CinemaLenses-README.txt`, seznam změn v `CinemaLenses-ZMENY.txt` a `CinemaLenses-CHANGELOG.txt`. Když se chování změní, patří změna do všech čtyř, do textu stránky v `docs/nexus/` a do `README.md` v kořeni repa. V `README.md` se při každém vydání mění i číslo poslední verze a název zipu. Co ještě nevyšlo, má tam u sebe číslo verze, se kterou to přijde.

## Jak číst tento dokument

- **Mazi** je streamer a profesionální kameraman, pro kterého mod vznikl. **Mach** je majitel projektu. Mach většinu Maziho připomínek předává, takže "chtěl Mach" může znamenat i Maziho přání řečené Machem.
- Značka za tvrzením říká, odkud ho víme:
  - `[hra]` viděno nebo změřeno v testovací hře (Linux, grafika AMD, většinou 3440x1440),
  - `[test]` prokázáno jen v simulované hře ve složce `test/` nebo ve vykreslování mimo hru,
  - `[kód]` jen přečteno z kódu.
- **Scéna** je rozhovor nebo filmeček, který hra kreslí sama. **Zmrazený obraz** je stav po F3. **Hraní** je všechno mimo scénu, fotomód a zmrazený obraz.

## Přehled kláves

| Klávesa | Fotomód (F1) | Běžící scéna | Zmrazená scéna (F3) | Obraz zmrazený při hraní | Hraní |
|---|---|---|---|---|---|
| F2 | nic | rozostření hry, úplně vypnuto a dokola | totéž, vidět hned | nic | volba pro další scénu, "úplně vypnuto" platí hned |
| F4 | nic | ultra jemně, jemně, naplno a dokola | totéž, vidět hned | porovnání obrazů | volba pro další scénu |
| F3 | nic | zmrazí | pustí dál | pustí dál | zmrazí |
| F1 | klávesa hry | hra fotomód nepovolí | menu modu | menu modu | otevře fotomód hry |
| M | menu modu | nic | nic | nic | klávesa hry |

V menu: Q a E mění záložku, R vrátí otevřenou záložku, T vrátí všechno, X menu schová, O nechá v obraze jen okno.

## Ovladač

Chtěl Mach. Klávesy a myš se kvůli němu nezměnily. Celé rozložení je vyzkoušené s virtuálním ovladačem Xbox `[hra]`, PlayStation jen `[test]`. Skutečný ovladač v ruce zatím nikdo neměl.

| Tlačítko (Xbox / PlayStation) | Fotomód, menu | Běžící scéna | Zmrazená scéna bez menu | Zmrazená scéna, menu |
|---|---|---|---|---|
| View / touchpad | s Menu otevře fotomód (hra) | hra | nic | nic |
| Menu / Options | zavře menu | hra | otevře menu | zavře menu |
| kříž | řádky a hodnoty | hra | nahoru a dolů ostří | řádky a hodnoty |
| LB, RB / L1, R1 | záložky | F2, F4 | F2, F4 | záložky |
| Y / trojúhelník | stisk R, podržení T | hra | nic | stisk R, podržení T |
| X / čtverec | skrýt | zmrazí | otevře menu | zavře menu |
| A / křížek | vyfotí (hra) | hra | nic | nic |
| B / kolečko | zavře menu, pak fotomód | hra | pustí dál | zavře menu |
| páčky, LT a RT | hra | hra | let, otáčení, nahoru a dolů | totéž |
| stisk levé páčky | nic | hra | rychlejší let, dokud ji nepustíš | totéž |

- Rozložení kopíruje fotomód hry: Menu, X, Y, A, B i LT a RT tam dělají totéž. Mod přidal jen tlačítka, která hra v daném stavu nemá.
- **Při hraní mod nebere žádné tlačítko.** Volné tam není ani jedno, a tak zmrazení při hraní zůstává jen na F3. Stisk obou páček by hráče přikrčil, View otevře čekání.
- X scénu zmrazí a B ji pustí až při **puštění** tlačítka. Hra tak vždy dostane stisk i puštění, nebo nic, a rozhovor se nepřeskočí.
- Tlačítka scén jsou v mapách se stejnou prioritou jako rozhovor a filmeček. Přes rozhovor proto obchod, menu hry i stmívačka dostanou X, LB a RB samy. Mapa filmečku stojí nad obchodem a minihrami, ty se při filmečku neotvírají.
- **View scénu nezastavuje schválně.** V rozhovorech se zkouškou dovedností jím hra otevírá svou nápovědu a jindy zavírá vyskakovací rady, zastavila by se zároveň.
- Nápovědu v menu řídí `wh_ui_InputDevice`, podle které přepíná i hra sama. Přes Steam Input se ovladač PlayStation může hlásit jako Xbox, pak má tlačítka Xboxu i hra.
- Okna se na ovladači netáhnou, mají řádky v části "Místo a velikost". Úprava bez menu (O) je jen na myš a klávesnici.
- Po klávesnici první stisk A nebo Menu v otevřeném fotomódu jen přepne na ovladač, zabere až druhý. Hra tlačítko nepřijme, když ho začala držet pod mapou modu.
- Nezkoušené: příběhový filmeček a kostky, kde X zapisuje body. Jestli mod kostky považuje za scénu, nevíme. Rozostření scén při nich hra podle všeho nezapíná (kód hry).

## Fotomód (F1)

### První otevření
- Arcana 45, 21 mm, T2.1, ostření na obličej, halation 0, flares vypnuté, mřížka vypnutá, rychlost kamery 100, lampička 0. Chtěl Mazi pro 1.8.0: fotka má začínat čistě a široce. `[hra]`
- Objektiv je nasazený hned po F1, bez výběru v menu. Mach se u první verze ptal, proč musí hráč po F1 ještě otevírat menu.
- Tyto hodnoty jsou v `PHOTO` v `tools/buildgame.py` a v `M.photoUsual`. Nesmí se přepsat do `DEFAULTS`: z těch vychází vzhled scén a význam čísla 100 na posuvnících. Scény by jinak dostaly 21 mm. Hlídá to `test/photo.lua`.
- Mřížku si fotomód hry při každém otevření nastaví podle svého řádku. Kdo si ji zapne, má ji i u dalších fotek, dokud nestiskne T nebo nevypne hru (`M.grid`). `[hra]`

### Co si fotomód pamatuje
- Objektiv, flares, okna a barevný profil zůstávají pro další fotku i po načtení pozice, do vypnutí hry. Na disk se nezapisuje nic. `[kód]`
- Fotky a scény mají oddělené nastavení včetně oken. Chtěl Mazi: fotku si může "přeboostit" a nechce si pamatovat, co má vracet.
- Jiný objektiv si vždy nastaví své vlastní ohnisko. Brání to stížnosti, že 45 mm vypadá jako 32 a rozdíl mezi 45 a 75 je malý. Důsledek: po vyzkoušení jiného objektivu se 21 mm samo nevrátí, vrátí ho řádek Ohnisko nebo T. Je to schválně.

### R, T a menu
- R vrací jen otevřenou záložku, T všechno. T chtěl Mach, aby nebylo nutné procházet záložky.
- Řádky hry (expozice, sytost, zrno, světla na postavu) se vracejí na hodnoty z doby před první změnou. Sytost, zrno a barvy světel si totiž hra pamatuje i pro další fotku, takže "hodnota při otevření" by mohla být ta změněná. Hlídá to `test/keep.lua`.
- R a T nezapínají flares a nemění ohnisko podle objektivu (`M.hasReset`), jinak by reset sám spustil další změny.
- Sedm záložek: Objektiv, Kresba, Flares, Okna, Obraz, Světlo, Formát. Vzniklo to z Machovy stížnosti na "nekonečné menu". Každá věc je v menu jen jednou: aberace, viněta, hloubka ostrosti a zorné pole hry nemají vlastní řádky, řídí je řádky objektivu.
- Menu má jen lehký průhledný podklad a malé písmo, protože přes tmavé menu nebylo vidět půlku obrazu (Mach, verze 1.5.1).
- Když pohneš řádkem flares a flares jsou vypnuté, zapnou se samy. Stejně se zapne vypnuté okno. Brání to dojmu, že řádek nefunguje.
- Rychlá kliknutí se nesmí ztratit. Hra hlásí druhý stisk dvojkliku jako puštění, film panelu to opravuje. `[hra]`

### Uložená fotka
- Hra fotí klávesou E. Dokud je menu otevřené, E přepíná záložky, proto se před focením zavírá přes M nebo schová přes X.
- Na fotce nesmí být menu, čáry oken ani rámeček ostření. Ověřeno na souborech, které hra opravdu uložila, i se sondou, oknem a profilem najednou. `[hra]`
- X následované hned E dřív vyfotilo i menu. Hlídá to `test/random.lua`.

### Bez objektivu
- Volba "Bez objektivu" je původní obraz hry, dokud se hráč nedotkne řádků. Intenzita rozostření nad 100 přidá rozostření hry. Okna, profil, světlo a formát fungují i bez objektivu.

## Hraní

- **Při hraní mod nekreslí žádný objektiv, rozostření, vinětu ani flares, v žádném stavu.** Rozhodl Mazi pro 1.8.0: "nepotrebujeme rozmazani behem gameplaye". Verze 1.2 až 1.7 to uměly, kód je odstraněný. `[hra]`
- Jediná výjimka je "úplně vypnuto": to při hraní schová i rozostření, které dělá sama hra. Menu hry, páčení zámků a kapsářství si ho nechají, protože tam patří k obrazovce. Menu, mapa a inventář `[hra]`, zámky a kapsářství jen `[test]`.
- Po fotomódu, po F3 a po scéně se vrací všechno, co mod změnil: hloubka ostrosti, úhel, blízká hrana obrazu, rychlost a citlivost myši, jas a ostatní řádky hry, počasí, lampička, zvuk, čas. Řídí to `M.Leave`, `M.StopStill`, `M.DriveRig()` bez parametru a `M.LetGo` po chybě skriptu. `[hra]`
- `r_DepthOfField` je nastavení hráče. Má jediného vlastníka, `holdBlur`. Nikdy ho nenastavuj jinde, jinak hráči zůstane vypnuté rozostření. Do profilu hry se neukládá. `[hra]`
- Mod nezapisuje nic do uložených pozic. Pomocné entity mají `ENTITY_FLAG_NO_SAVE`. `[kód]`

## Běžící rozhovory a filmečky

### Stav na začátku
- Každé spuštění hry začíná ve stavu 2, "Arcana ultra jemně". Rozostření se zapne samo, jakmile scéna začne. Chtěl Mazi: dřívější "naplno" bylo v běžící scéně moc.
- Stav je jeden pro všechny scény (`M.strength.scene`) a drží do vypnutí hry.

| Stav | Název v menu | Co je vidět |
|---|---|---|
| 0 | Úplně vypnuto | všechno ostré, i bez rozostření hry |
| 1 | Podle hry | původní rozostření hry, bez objektivu |
| 2 | Arcana ultra jemně | podíl 0,12 plného rozostření, tmavé rohy 0,4 |
| 3 | Arcana jemně | podíl 0,4, tmavé rohy 0,4 |
| 4 | Arcana naplno | podíl 1, tmavé rohy 0,7 |

- Podíl 0,12 není překlep. Viditelné rozostření neroste rovnoměrně: s podílem 0,2 vyšlo ultra jemně na 64 až 73 procent jemného. S 0,12 vyšlo ve třech záběrech na 67, 45 a 43 procent, Mazi chtěl polovinu. `[hra]`
- "Naplno" má pozadí rozostřit zhruba jako hra, jen s kresbou skla. Náš objektiv rozostření hry **nahrazuje, nesčítá se s ním**. Z klipu to vypadalo jako dvě rozostření na sobě, příčinou ale byly příliš velké oválné disky ve verzi 1.6. `[hra]`

### F2 a F4
- F2: první stisk vždy rozostření hry, další vypnuto, pak dokola. F4 zesiluje náš objektiv. Z vypnuta nebo z rozostření hry zapne F4 ultra jemně. Pořadí určil Mazi.
- Po spuštění hry už ultra jemně platí, proto první F4 přidá na "jemně". Není to chyba a je to napsané v návodu.
- Obě klávesy fungují i při hraní, protože Mazi si chce scénu připravit předem.

### Široké záběry jsou celé ostré
- Když je z těla vidět víc než asi tři čtvrtiny, zmizí každé rozostření, naše i to od hry. Chtěl Mazi jako hlavní věc verze 1.8.0: v širokém záběru vypadá jakýkoli blur "hrozně". Tmavé rohy a kresba skla zůstávají.
- Rozhoduje se podle kostí hlavní postavy, ne podle úhlu kamery. Široký i těsný záběr mívají ve hře stejných 22 stupňů. Vypíná se od 0,72 viditelné délky těla, vrací se pod 0,64. Mezera brání blikání, když se kamera houpe kolem hranice.
- Po střihu platí nový stav hned v prvním snímku, uvnitř záběru se mění plynule 0,4 s. `[hra]`
- Pohled bez lidí se měří podle vzdálenosti toho, co je vidět. Krajina je ostrá, věc zblízka si rozostření nechá.
- Když hlavní postavě něco na chvíli zakryje obličej, zůstává hlavní postavou ještě sekundu. Jinak by sloup nebo dveře na okamžik vypnuly rozostření.
- Zpráva po F2 a F4 v širokém záběru připomene, že zůstává ostrý. Jinak by klávesa vypadala mrtvá.
- Kód: `M.KeptBlur`, `findSubject`, `shownPart`. Skutečný rozhovor s odtaženou kamerou byl ostrý ve všech stavech `[hra]`, ručně postavený široký záběr z příběhového úkolu jsme nepotkali.

### Obličej musí být ostrý
- Hra v ručně postavených záběrech často ostří na kulaté číslo vedle obličeje a schová to širokým pásmem ostrosti. Objektiv takové pásmo nemá, takže obličej rozmazal. Nahlásil Mazi klipem, u nejsilnějšího stavu se to podle dat hry týkalo asi čtvrtiny ručních kamer.
- Pravidlo v `M.ShotFocus`: obličej, který hra ukazuje ostrý, dostane ostření přímo na oči. Obličej, který hra rozmazává záměrně, zůstane rozmazaný.
- Ostření neskáče s dechem postavy: mění se až při posunu o víc než 2 procenta vzdálenosti.
- Ověřeno na napodobených kamerách a 31 skutečných záběrech rozhovorů `[hra]`. Scéna z Maziho klipu znovu přehraná nebyla.

### Co v běžící scéně nejde
- Soudek, aberace, flares, halation, okna, barevný profil a split tone se kreslí jen ve zmrazeném obrazu. Zmrazená scéna proto začíná s těmito věcmi vypnutými, aby F3 nic v obrazu nezměnilo.
- Hotová videa ve hře (78 souborů) mod změnit nemůže.

## Zmrazená scéna (F3)

### K čemu je
- Hra v rozhovorech a filmečcích fotomód natvrdo zakazuje. F3 je náhrada: zastaví čas, zvuk i rozjetou větu a dá volnou kameru a stejné menu. Chtěli Mazi i Mach. Zvuk se musí zastavit také, dřív dialog běžel dál.
- **F3 nesmí změnit obraz.** Zmrazený záběr má stejné rozostření, rohy i úhel jako běžící a po druhém F3 obraz neproblikne. Porušení tohoto pravidla Mazi nahlásil hned, verze 1.6.0 až 1.6.2 po F3 náš objektiv vůbec nekreslily.
- Co se změní v menu zmrazené scény, platí i pro běžící scénu a další scény. Ostření, doostření a ohnisko patří jen danému záběru a u dalšího začínají znovu (`M.OpenSceneLook`).
- F3 při hraní sdílí vzhled s fotomódem, jen úhel zůstává z pohledu hráče. Řádek Ohnisko proto ukazuje "Výchozí", ne 21 mm.

### F4 v obrazu zmrazeném při hraní
- Jen tady zůstalo porovnání: náš objektiv, rozostření hry na stejné místo, bez rozostření. Mění se **jen rozostření**. Viněta, aberace, soudek, okna a profil zůstávají, jinak obraz při přepnutí blikne (stížnost Macha).
- Když jsou zapnuté flares nebo halation, první F4 je jen vypne, protože je rozostření hry nakreslit neumí. Čtvrté F4 je vrátí.
- F2 tu nic nedělá, protože síla scén tu nemá význam.

### Změny v menu a vypnutý stav
- Řádky, které tvoří rozostření (`M.blurRows`: objektiv, clona, ostření, doostření, intenzita, bokeh), ve stavu 0 a 1 zapnou ultra jemně, aby byla změna vidět.
- Okna, profil, světlo, počasí, soudek, viněta a flares rozostření nikdy nezapnou. Kdo si zvolil "úplně vypnuto" a přisvětlí obličej oknem, nesmí dostat rozostření zpátky.
- Kolečko ve stavu 0 a 1 neostří, jinak by potichu přestavilo ostření pro příště.

### Kamera a věci zblízka
- WASD, mezerník a C, Shift, myš. Kamera odletí nejvýš 5 m.
- Věci zblízka se nesmějí rozříznout a kamera do nich nesmí vletět: zastaví se nebo klouže. Chtěl Mazi, který chtěl vyfotit oko a viděl "částice", tedy vnitřek hlavy. Oko zblízka je celé a ostré. `[hra]`
- Lidé se neměří paprskem, ale koulemi a válci kolem kostí. Paprsky v rozhovoru lidmi projdou a při hraní narazí na široký sloup kolem postavy dávno před obličejem.
- **V rozhovoru platí těsná vzdálenost jen s ohniskem záběru.** Při jiném ohnisku nebo zoomu se kamera zastaví asi 30 cm před věcmi, a když už je blíž, sama couvne. Úhel tam patří kameře rozhovoru a skript ho nezmění.
- Zpomalená kamera se na posledních 20 cm před středem obrazu ještě zpomalí a u čelního nárazu stojí, neklouže. Jinak by sjela z oka nebo mince.
- Obilí a tráva při otočení zmrazené kamery nezmizí (`M.KeepPlants`). Stojí to asi 5 až 9 snímků za sekundu. `[hra]`

### Druhé F3
- Vrátí čas, zvuk, kameru, řádky hry, počasí i texty hry. Vzhled objektivu zůstane pro scény. Co hra odmítne přijmout, mod zkouší znovu (`M.GiveBack`, `M.SettleOwed`), aby nezůstal stát čas.
- Klávesy zmrazeného obrazu mají v `KEYS` v `tools/buildgame.py` prioritu `platform_interrupt`, tedy nad zatmíváním hry. Se starou nižší prioritou se hra po F3 na konci placené lekce zasekla natrvalo: zatmívačka vzala všechny klávesy a sama skončit nemohla, protože čas stál. `[hra]` Hlídá to `test/repairs.lua`.
- Při běžícím zatmívání F3 schválně nefunguje.

## Rychlost kamery a lampička

- Řádek Rychlost kamery jde do 2 procent, platí pro pohyb i myš, s každým objektivem. Chtěl Mazi kvůli jemným nájezdům.
- Ve fotomódu čte hra rychlost jen při stisku klávesy. Proto tam není měkký rozjezd, změna platí od dalšího stisku a pohyb má spodní hranici asi 3 cm za sekundu. Na nejpomalejší jízdu je F3. `[hra]`
- Ukazatel v menu se nikdy nezpomaluje, jen otáčení kamery.
- Lampička je naše světlo na konci objektivu, začíná na nule, nevrhá stíny a neukládá se.

## Makro sonda (DZO X-Tract 18-28)

- Při výběru nastaví 24 mm, T8, ostření na střed a řádek rychlosti na 20 (asi 4 procenta). Jiný objektiv vrátí clonu, ostření a rychlost, pokud jimi hráč mezitím nepohnul. Ohnisko nevrátí.
- Vzdálenosti 2 až 10 cm nabízí jen sonda, ostatní objektivy je v řádku přeskočí.
- Ve zmrazené scéně řídí rozostření jen clona, ne F4. Zpráva to řekne. V běžící scéně je se sondou skoro všechno ostré.
- Ve zmrazeném obrazu se do 0,6 m od věci rozostření vrátí, i kdyby za ní byl široký záběr.
- Ve fotomódu drží hra kameru dál od zdí a lidí, hodnota je zamčená. Skutečné makro proto patří do F3.

## Okna (power windows)

- Čtyři okna, každé se svým vypínačem, a jeden vypínač na všechna. Tvar a vzhled jsou samostatné řádky. Mazi je kameraman zvyklý na DaVinci Resolve, okna označil Mach za největší žádost.
- V záložce Okna je tvar vidět v obrazu a chytá se myší: uvnitř posun, okraj a body velikost, tenká čára měkkost, kroužek natočení. **Pohyb myši bez stisku nic nemění.** Verze 1.5 až 1.7 táhly okno za myší samy, to se nesmí vrátit.
- Co se chytí, se rozsvítí ještě před stiskem. Klik na stejné místo postupně vybírá všechna překrytá okna.
- Čáry nesmí zůstat na fotce ani ve hře. Mizí s menu, v jiné záložce, po X a na 0,8 s po změně světla nebo barvy, aby se barva posuzovala na čistém obrazu.
- Když menu zmizí uprostřed tažení, kamera 0,6 s počká. Jinak by stejný pohyb ruky otočil záběr.
- Vzhledy s obličejem se na obličej posadí jen při výběru, pak ho nesledují.
- Scény mají jiná okna než fotky. Hlídá to `test/hands.lua` a `test/together.lua`.

## Barevné profily a split tone

- Deset vzhledů, síla 0 až 100 a split tone -100 až 100. Chtěl Mazi. Jsou to vlastní vzorce v `shaders/looks.py`, žádné převzaté LUT ani názvy filmů.
- Profil jde na obraz jako poslední, i přes flares a okna, protože tak pracuje kolorista. Barvy pleti jsou chráněné kromě Americké noci.
- Bez profilu je obraz bit po bitu stejný jako dřív. `[test]` Při hraní a v běžící scéně se profil nepoužije.

## Flares a halation

- Flares se řídí skutečnými světly ve scéně. Ztmavení expozice je nesmí samo zapnout, to ukázal jeden z klipů. Skript proto posílá shaderu expozici, kontrast a vyvážení bílé.
- Studené flares mají být organické, ne futuristické. Vzhled pochodní, svíček a slunce Mazi schválil, neměň ho bez důvodu. Star Trek a Sci-fi zůstávají na konci seznamu a nikdy nejsou výchozí.
- Halation je teplý červenooranžový lem **kolem všeho světlého v celé fotce**, ne jen kolem lamp. Mazi záři jen kolem světel odmítl.
- Helios, Petzval a sonda nemají anamorfní flares ani ovály. Flares se u nich ukážou, až když se vybere vzhled, barva nebo baterka.

## Počasí

- Chtěl Mach. Řádek je ve fotomódu a ve zmrazeném obrazu. "Podle hry", R v záložce Světlo, T, konec fotomódu i druhé F3 vrátí počasí hry. Brání to tomu, aby hráči zůstala bouřka zapnutá kvůli fotce. `[hra]`
- V běžící scéně zvolené počasí schválně nezůstává. Ve zmrazeném filmečku nebylo zkoušené.
- Mod nesahá na frontu počasí, kterou hra ukládá. Funkci `BlendTimeOfDay` nepoužívej, frontu zničí.
- Když má úroveň jiný seznam počasí než mod (jiný mod nebo jiná verze hry), řádek zmizí. Jinak by nebylo k čemu se vrátit. `[test]`
- Když se počasí ve hře právě měnilo, mraky se po návratu nakreslí znovu a mohou vypadat jinak. Jinou cestu jsme nenašli.

## Zprávy a texty

- Zprávy po F2 a F4 kreslí vlastní film `CinemaLensesMessage`. Řádek hry vynechával rychlé stisky a ve zmrazeném obrazu neukázal nic. `[hra]`
- Zpráva jmenuje skutečný objektiv. Řádek v menu říká vždy "Arcana", i s Heliosem. Návod to vysvětluje.
- Nápisy hry a jiných modů se ve fotomódu po 4 sekundách skryjí a po F3 hned. Odpočítávají se herním časem, takže by v zastavené hře nikdy nezmizely (hlášeno u přepínání DLSS).
- Texty hry (titulky, odpovědi) mizí, dokud je menu zmrazené scény otevřené, protože leží na stejném místě.
- Texty pro hráče jsou krátké a bez žargonu, ve všech 16 jazycích hry. Chtěl Mach kvůli Nexus Mods. Česky a anglicky jsou v `T` v `tools/buildgame.py`, ostatní v `mod/texts`, chybějící a zastaralé hledá `test/languages.py`. Názvy objektivů, klávesy a čísla jsou všude stejné.

## Instalace a aktualizace

- Hráč má dvě rovnocenné možnosti se stejným výsledkem, hlídá to `test/install.sh`. Návody i stránka pro Nexus je uvádějí hned na začátku a v tomhle pořadí:
  - A, jednoduchá: rozbalit celý zip do složky hry a spustit `CinemaLenses-INSTALL.bat`.
  - B, ruční: zkopírovat složky `Mods` a `Engine` a smazat cache shaderů. Pro toho, kdo nechce spouštět soubor od neznámého autora. Nic se nespouští, žádný soubor hry se neupravuje a u každého kroku je důvod.
- `.bat` zůstávají v hlavním zipu, rozhodl Mach. Mají anglické komentáře a návod říká, že si je každý může předem přečíst. Hráče nepřemlouváme a návod, jak vypnout ochranu Windows, tam nepatří. Jestli Windows u staženého `.bat` ukáže varování, jsme neověřili, texty o tom proto mlčí.
- Jen přes složku `Mods` to nejde, shadery musí ležet v `Engine`. Zbylé podmíněné kroky odstranit nejde: `mod_order.txt` vybírá mody a RainLightingFix potřebuje jiné číslo v tabulce shaderů než hra bez něj.
- Zkompilovaná kopie shaderů ve složce Uložené hry má přednost před modem, proto se při instalaci maže, taky po verzi 1.8.0 a starší a po změně RainLightingFix. První start hry je pak delší. Složky `saves` se nikdo nedotkne. INSTALL ji smaže pokaždé.
- Po verzi 1.8.0 a starší musí pryč `Engine/cinema_lenses_shaders.pak` a `cinema_lenses_rain.pak`, jinak vyhrají staré objektivy. Mod to po startu ohlásí jako jinou verzi.
- Když shadery chybí nebo jsou z jiné verze, mod to po startu napíše na obrazovku (`M.ShaderProblem`).
- Ve hře (Linux, AMD, fotomód) zkoušeno 1.8.1: ruční instalace bez RainLightingFix i s ním vypadá stejně jako 1.8.0. Když se cache nesmaže a jsou v ní původní shadery hry, rozmaže se i obličej a viněta nic nedělá.
- Mimo hru zkoušeno: ručně i přes INSTALL čistá instalace, přechod z 1.8.0, 1.7.0, 1.6.3 a 1.3.0, RainLightingFix od začátku, přidaný i odebraný, složka s mezerami a závorkami, soubory jen pro čtení, odinstalace. Tyhle případy pouští `test/install.sh` ve wine. Po verzi 1.3 zůstane po odinstalaci v `pak.cfg` jeden neškodný prázdný řádek.
- Po aktualizaci hry nebo po ověření souborů ve Steamu se nic neopakuje, `pak.cfg` už mod nepotřebuje. Výjimka je RainLightingFix: Steam vrátí původní `pak.cfg`, řádek toho modu zmizí, náš `IPL_ShadersBin-part1.pak` zůstane a okna tiše přestanou fungovat. Hráč musí vrátit jeho řádek a smazat cache, návod to říká. Že Steam cizí soubory v `Engine` nechá, jsme nezkoušeli.

## Soužití s modem RainLightingFix

- Mazi ho používá a oba mody musí fungovat zároveň. Ten mod nahrazuje soubor celoobrazovkových efektů, a hra pak naše shadery z toho souboru zahodí. Projevilo se to tak, že soudek "jen zoomoval" a viněta nedělala nic.
- Soudek, aberace a viněta se proto kreslí společně s rozostřením. Okna a profily potřebují `Engine/IPL_ShadersBin-part1.pak`, který si hráč zkopíruje (nebo INSTALL) jen vedle RainLightingFix.
- Po přidání nebo odebrání RainLightingFix se musí ten soubor přidat nebo smazat a k tomu smazat cache shaderů.
- Pak platí jen pro verzi 1.0.2 toho modu (soubor z 15. 12. 2025, na Nexusu v záložce Files; hlavička jeho stránky chybně ukazuje 1.0.1). Číslo jejího zdroje je v `tools/rain.py`. Jiná verze by bez hlášky vypnula okna a nejspíš i profily. `[kód]`
- Ten soubor se musí stavět vždy z vydávaného paku shaderů. Starý kus z jiné verze rozbije všechny objektivy. `tools/release_game.py` to dělá sám.

## Známá omezení 1.8.1

- Mod drží jedno nastavení pro fotky a jedno pro scény a po vypnutí hry se obě ztratí. Vlastní předvolby nejsou.
- HDR není podporované. Viz otevřené body.
- Filmeček, který začne rovnou širokým záběrem, má první dva snímky ještě s rozostřením hry. Poznat ho dřív by znamenalo splést si s ním jiné změny. `[test]`
- Zblízka chybí detail textur. Kamera může projít krempou klobouku, širokou sukní u země, peřím, zbraní a košíkem, protože ty v tvarech těla nejsou.
- Ostření na střed projde plamenem. Pomůže vzdálenost v centimetrech.
- Ve zmrazené scéně chybí tři světla na postavu a ořez, skripty na ně nedosáhnou. Logo místa ukazuje vždy krajinu.
- Skript neumí přečíst sytost: při nízké sytosti zhasne flare slunce. Extrémní kombinace posuvníků umí ve dne vyrobit falešný flare. `[test]`
- Déšť na zastaveném obrazu nesmáčí zem a blesky jsme neviděli.
- F3 jde stisknout i na obrazovce obchodu. Objektiv se nakreslí přes ni, druhé F3 to vrátí. `[hra]`
- Rychlost na testovacím stroji, 1.7.0 proti 1.8.0: hraní 69 a 69 snímků za sekundu, fotomód s Arcanou 24 až 26 a 26, po F3 37 a 37. `[hra]`

## Otevřené a sporné body

Seřazeno podle důležitosti.

1. **Viněta při hraní: vyřešeno, neotvírat.** Mazi ji při hraní nechtěl a starší seznam přání ji vede jako zapomenutou. Od 1.8.0 se při hraní nekreslí nic. Tmavé rohy ve scénách a v širokých záběrech jsou záměr.
2. **Ztracené stisky M.** Ve fotomódu tři z asi 75 stisků nezavřely menu, další stisk ano. V druhém kole se z asi 125 neztratil žádný. Příčina není známá. Z kódu: `onLetter` v `mod/panel.lua.in` zahodí M, které přijde do 0,6 s po předchozím M, a zavření čeká na puštění klávesy ve hře. Že je to příčina, prokázané není.
3. **Cuknutí hlavy na jeden snímek.** Po druhém F3 se člověku asi 1,5 m od kamery na jeden snímek pootočila hlava, ve třech ze čtyř pokusů se sondou při hraní. V rozhovoru se to neopakovalo. Jestli to dělala i 1.7.0, nevíme. Neopraveno.
4. **Hranaté plošky na bělmu oka** úplně zblízka. Jsou tam i bez rozostření a bez stínů, kreslí je hra. Od 5 cm jsou asi třetinové. Naše chyba to není, ale vypadá tak.
5. **HDR.** Ve hře nezkoušené. Shader v `LensFromDisplay` ořezává obraz na 0 až 1, v simulaci tak zešedla obloha. Mod HDR pozná jen pro řádek kontrastu. Oprava by potřebovala předat shaderu, že je HDR zapnuté.
6. **Dlouhé příběhové filmečky.** Testovací pozice je neumí spustit. Vyzkoušené jsou dvě krátké scény, obě široké a s jednou kamerou. Střihy a detaily tváří ve filmečku, přeskočení a načtení pozice při F3 ve hře nikdo neviděl.
7. **Předvolby, které přežijí vypnutí hry.** Mazi mluvil o "nějakých presets". Oddělené fotky a scény to řeší jen zčásti.
8. **Ukončení nebo pád hry po F3** nezkoušené. Úhel `cl_fov` hra ukládá do profilu, mod ho proto mění jen na několik snímků.
9. **Pochodeň.** Pulzování záře v noci z Maziho klipu jsme nedokázali vyvolat ani vyvrátit. Plamen ostré pochodně ve dne může zůstat měkký.
10. **Jemné listí na fotce** může s rozostřením blikat a Helios na T1.3 kreslí na větvičkách proti nebi bílé tečky. Známé od 1.7.0.
11. **Petzval 85** je blízko skutečnému sklu, ne totožný. Okraj disků je měkčí a tlustší.
12. **R stisknuté téměř současně se šipkou** v řádku Počasí může skončit na "Jasno" místo "Podle hry". Pomůže druhé R.
13. **Rozmazaný první snímek po F3**, když kamera předtím odletěla. Nejspíš rozmazání pohybem od hry. Ve videu ze hry ho má 1.8.1 i 1.8.2 stejně, i bez letu.
14. **Počasí v běžícím filmečku.** Mach se ptal, jestli to jde. Odpověď byla, že jen ve zmrazeném, a nabídka samostatné volby zůstala bez rozhodnutí.

## Odmítnutá a zrušená přání, která se nemají vracet

- **Objektivy** Blazar Remus 45 a 65, Atlas Mercury 42, ARRI Signature a Meyer Trioplan 100. Odstraněné na přání ve verzi 1.4.0, místo nich je Petzval 85.
- **"Ohnisko podle kamery"** ve fotomódu s objektivem. Mazi ho označil za zbytečnou položku a způsobovalo špatná ohniska. "Výchozí" po F3 je něco jiného: úhel zmrazeného záběru.
- **Objektiv, rozostření a flares při hraní**, záložka Hraní a řádek pro převzetí vzhledu z fotky.
- **Porovnávání přes F4 ve scénách.** Zůstalo jen v obrazu zmrazeném při hraní.
- **Druhé řádky hry** pro aberaci, vinětu, hloubku ostrosti a zorné pole.
- **Jeden dlouhý seznam nastavení**, tmavý podklad přes půl obrazu a velké písmo.
- **Okno, které jezdí za myší bez stisku.**
- **Opačný swirly bokeh.** Doprava je víc víru. Soudek má bříška ven, dovnitř prohnutý obraz Mazi odmítl hned u prvních fotek.
- **Směr tří světel ve zmrazené scéně.** Řádky nic nedělaly.
- **Halation, flares a mřížka zapnuté od začátku fotky.**
- **24 mm v řádku Ohnisko.** Posunulo by čísla všech delších ohnisek. Návod radí 25 mm.
- **Klávesa F6** pro přepínání objektivu. Mach ji nechal ve verzi 1.2.2 změnit na F2.

## Jak Mazi hlásí věci

Mazi posílá krátké klipy ze streamu, na kterých mluví, nebo pár vět bez diakritiky. Mach je přepošle, někdy se svým výkladem. Hraje česky na širokém monitoru 21:9 a na Windows.

Postup u nové připomínky:
1. Zjisti verzi modu a jestli instaloval přes `INSTALL.bat` a co mu napsal, nebo ručně a zkopíroval `Mods` i `Engine`. U přechodu z 1.8.0 i jestli smazal staré soubory. Několikrát šlo o hlášení ze starší verze, než se zrovna řešila.
2. Projdi klip po snímcích: která záložka je otevřená, jaká čísla mají řádky, jaký je objektiv a stav, jestli je to fotomód, běžící scéna nebo F3.
3. Přepis řeči ber s rezervou. Z viněty udělal "Minitace", ze swirly "svrly". Důležitá slova si ověř podle obrazu.
4. Odděl, co řekl Mazi, od Machova odhadu příčiny. Pozorování bývá přesné, odhad ne vždy.
5. Nadávky i velká písmena jsou běžný tón. Pochvala ("mega happy") znamená, že se daná věc nemá měnit.

| Co řekne | Co tím obvykle myslí |
|---|---|
| "default blur", "defaultní rozmazání" | rozostření hry, stav 1 |
| "náš jemný", "plný" | stavy 3 a 4 |
| "in game", "gameplay" | hraní mimo scény |
| "cutscéna" | filmeček i rozhovor, zeptej se nebo to poznej z klipu |
| "free mód", někdy i "fotomód" | zmrazený obraz po F3 |
| "nefunguje", "nic to nedělá" | řádek nemá viditelný účinek: vypnutý stav, špatný objektiv, nebo se nenačetl náš shader |
| "soudek jen zoomuje" | náš shader neběží, hledej konflikt s jiným modem nebo starou mezipaměť |
| "bliká" | drobné ostré body skáčou mezi snímky na stojícím obrazu |
| "problikne", "přeblikne" | jeden špatný snímek při přepnutí |
| "rozpadne se na částice" | kamera vletěla do věci nebo ji rozřízla blízká hrana obrazu |
| "rozbije se ostření" | měkký obličej v blízkém záběru |
| "víc do extrému" | delší posuvník, výchozí hodnota má zůstat |
| "feather" | měkkost okraje okna |
| "šílená aberace" | příliš silné nebo hrubé barevné okraje, hlavně ve dne |

## Historie verzí

| Verze | Hlavní změna |
|---|---|
| 1.0 až 1.2.3 | Před začátkem seznamu změn: objektivy ve fotomódu, od 1.2 i při hraní, 1.2.2 klávesa F2, 1.2.3 oprava obličeje na T1.3. |
| 1.3.0 | F3 zmrazí scénu a dá volnou kameru. Soudek i na širokém monitoru, silnější viněta. |
| 1.3.1 | Objektiv v rozhovorech, F4 porovnává, hraní a fotky mají oddělené nastavení. |
| 1.3.2 | Soudek, aberace a viněta se kreslí s rozostřením. První dvě okna. F3 zastaví i zvuk. |
| 1.4.0 | Funguje s RainLightingFix. Každá věc v menu jednou. Nová sada objektivů s Petzvalem 85. |
| 1.4.1 | Menu ve zmrazené scéně (F1), objektiv i ve filmečcích, spolehlivější instalace. |
| 1.5.0 | Nové menu se záložkami, čtyři okna, klávesa O, zaseklé nápisy mizí. |
| 1.5.1 | Menší menu s průhledným podkladem. |
| 1.5.2 | Swirly bokeh správným směrem a do 300 procent, jemnější aberace. |
| 1.5.3 | Opravené stromy proti nebi, Petzval podle skutečného skla. |
| 1.5.4 | Po F3 je vidět stejně daleko jako ve hře. |
| 1.6.0 | Nové flares, scény mají objektiv od začátku a vlastní nastavení, řádky hry ve zmrazené scéně. |
| 1.6.1 | Vypínač "Světla na postavu", ostré písmo vybraného řádku. |
| 1.6.2 | Halation na celou fotku, klávesa T. |
| 1.6.3 | Oprava: po F3 je zase vidět objektiv, změny z menu a volná kamera. |
| 1.7.0 | Počasí, zmrazená scéna vypadá jako běžící, F4 bez probliknutí, klidnější stromy a pochodně, rychlejší kreslení. |
| 1.8.0 | Okna myší, barevné profily, makro sonda, rychlost kamery, ostré široké záběry a obličeje, nové F2 a F4, při hraní se nekreslí nic. |
| 1.8.1 | Ovladač Xbox a PlayStation, menu ve všech 16 jazycích hry, ruční instalace vedle INSTALL.bat, `pak.cfg` se už neupravuje, anglický návod a seznam změn. |
