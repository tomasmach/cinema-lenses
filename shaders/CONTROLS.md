| ovladač | rozsah | krok | výchozí | 200 % | 300 % | význam |
|---|---|---|---|---|---|---|
| `shape` | 0 až 3 | 1 | 0 |  |  | 0 clona, 1 pěticípá hvězda, 2 čtyřcípá hvězda, 3 srdce |
| `blades` | 3 až 18 | 1 | 14 |  |  | počet lamel (platí při zakřivení pod 1) |
| `curvature` | 0 až 1 | 0.125 | 1 |  |  | zakřivení lamel; 1 = kruh |
| `rotation` | 0 až 0.917 | 0.0833 | 0 |  |  | natočení clony, díl jedné lamely |
| `squeeze` | 1 až 4 | 0.05 | 1 | 2.85 | 4 | poměr výšky a šířky disku |
| `swirl` | 0 až 3 | 0.05 | 0 | 2.25 | 3 | ořez pupily ke kraji obrazu; nad hodnotou objektivu protažení podél kružnice |
| `edge` | -1 až 1 | 0.05 | 0 |  |  | -1 krémový, 0 rovný, 1 bublina |
| `highlight` | 0 až 1 | 0.0625 | 0.5 |  |  | zesílení světel v rozostření |
| `flareColor` | 0 až 27 | 1 | 1 |  |  | 0 podle zdroje, 1 modrá, 2 jantarová, 3-26 odstín po 15 stupních, 27 podle vzhledu |
| `flareVariant` | 0 až 4 | 1 | 0 |  |  | 0 tenká linka, 1 široký měkký, 2 dvojitý, 3 s duchy (u Arcan jejich vlastní hybridní flare), 4 s protáhlým duchem |
| `flareGain` | jen v tabulce objektivu | | 0 | 1 |  | síla flare při 100 % |
| `flareLength` | jen v tabulce objektivu | | 0.5 | 1 |  | délka pruhu při 100 % |
| `clipShape` | jen v tabulce objektivu | | 0 |  |  | 0 kočičí oko, 1 rovně uříznutá kapka |
| `fringe` | jen v tabulce objektivu | | 0.2 |  |  | barevný lem disků |
| `fieldCurve` | jen v tabulce objektivu | | 0.2 |  |  | zakřivení roviny ostrosti |
| `flareThreshold` | jen v tabulce objektivu | | 1.5 |  |  | práh jasu zdroje v EV |
| `flareThickness` | jen v tabulce objektivu | | 0.2 |  |  | tloušťka linky |
| `distortH` | jen v tabulce objektivu | | 0 | 0.3 |  | vodorovné zkreslení, + soudek |
| `distortV` | jen v tabulce objektivu | | 0 | 0.42 |  | svislé zkreslení, + soudek |
| `bowV` | jen v tabulce objektivu | | 1 | 2.2 |  | kolik vodorovného zkreslení působí i podél výšky (prohnutí svislých čar) |
| `stretchV` | jen v tabulce objektivu | | 1 | 0 |  | kolik svislého zkreslení působí i podél výšky (natažení nahoře a dole) |
| `frontRadius` | jen v tabulce objektivu | | 0 |  |  | přední clona, poloměr ve výškách disku; 0 = model víru |
| `frontAspect` | jen v tabulce objektivu | | 1 |  |  | přední clona, šířka ku výšce |
| `frontMoveX` | jen v tabulce objektivu | | 0 |  |  | posun přední clony na výšku obrazu, vodorovně |
| `frontMoveY` | jen v tabulce objektivu | | 0 |  |  | posun přední clony na výšku obrazu, svisle |
| `fullStop` | jen v tabulce objektivu | | 1.3 |  |  | světelnost T |
| `flareLens` | jen v tabulce objektivu | | 0 |  |  | vlastní flare varianty 3: 0 žádný, 1 Arcana 32, 2 Arcana 45, 3 Arcana 75 |
| `chroma` | jen v tabulce objektivu | | 0 | 0.8 |  | laterální barevná vada |
| `chromaAxis` | jen v tabulce objektivu | | 0 |  |  | 0 radiální, 1 jen vodorovná |
| `edgeSoft` | jen v tabulce objektivu | | 0 |  |  | měkkost okrajů |
| `vignette` | jen v tabulce objektivu | | 0 | 1.17 |  | vinětace |
| `vignetteOpen` | jen v tabulce objektivu | | 2 |  |  | T, od kterého clonění vinětaci ubírá |
| `vignetteStops` | jen v tabulce objektivu | | 3 |  |  | o kolik clon dál už vinětace neklesá |
| `vignetteRest` | jen v tabulce objektivu | | 0.4 |  |  | díl vinětace, který zůstane po zaclonění |
| `veil` | jen v tabulce objektivu | | 0 |  |  | závoj, snižuje kontrast |
| `warmth` | jen v tabulce objektivu | | 0 |  |  | teplota světel, záporná = chladnější |
| `discRim` | jen v tabulce objektivu | | 0 |  |  | tenký světlejší lem disků |
| `discRings` | jen v tabulce objektivu | | 0 |  |  | cibulové kruhy uvnitř disků |
| `discLean` | jen v tabulce objektivu | | 0 |  |  | nerovnoměrné světlo disků mimo střed obrazu |
| `squeezeEdge` | jen v tabulce objektivu | | 0 |  |  | o kolik se disky zúží na boku obrazu 16:9, podíl ze squeeze nad 1 |
| `glow` | jen v tabulce objektivu | | 0.5 |  |  | záře skla kolem silných světel, 1 = staré sklo bez moderních vrstev |
| `astigmatism` | jen v tabulce objektivu | | 0 |  |  | disky za ostrostí se ke kraji zplošťují do kružnice, disky před ní do paprsků; 0 = pevné protažení |
| `softness` | jen v tabulce objektivu | | 0 |  |  | měkkost a jemná záře ostré kresby při plné díře |
| `imageCircle` | jen v tabulce objektivu | | 0 |  |  | kam až sahá změřená vinětace, čtverec vzdálenosti od středu, 1 = roh 16:9; dál už obraz skoro netmavne a disky astigmatického objektivu se dál nezužují; 0 = bez hranice |
| `nearest` | jen v tabulce objektivu | | 0.2 |  |  | nejbližší ostření v metrech |
| `blurScale` | jen v tabulce objektivu | | 1 |  |  | nejmenší krok velikosti rozostření proti ostatním objektivům; sonda má malou čočku a ostří na centimetry |

| posuvník odlesků | rozsah | krok | výchozí | význam |
|---|---|---|---|---|
| `flareGain`, `flareLength` | 0 až 200 | 10 | 100 | síla a délka, 100 = podle objektivu a vzhledu |
| `softness` | 0 až 100 | 5 | 50 | rozmazání pruhů, 50 = podle vzhledu |
| `sensitivity` | 0 až 100 | 10 | 50 | citlivost na světla, 50 = podle vzhledu, 20 bodů = jeden stupeň EV |
| `streak` | 0 až 200 | 10 | 100 | hlavní pruh, 100 = podle vzhledu, 0 = vypnuto |
| `streakSize` | 0 až 200 | 25 | 100 | tloušťka pruhů, 0 = 0,4krát, 200 = 2,5krát, stejně jasné |
| `side` | 0 až 200 | 10 | 100 | vedlejší pruhy, 100 = podle vzhledu, 0 = vypnuto |
| `ghosts` | 0 až 200 | 10 | 100 | odlesky ve skle, 100 = podle vzhledu, 0 = vypnuto |
| `ghostSet` | 0 až 8 | 1 | 0 | sada odlesků ve skle, 0 = podle vzhledu, 1 až 8 řetězy z tabulky CHAINS |
| `variation` | 0 až 200 | 25 | 100 | pestrost odlesků ve skle, 0 = jen kotouče a kroužky, 100 = jak je sada navržená, 200 = divoce |
| `ghostSize` | 0 až 200 | 25 | 100 | velikost odlesků ve skle, 0 = polovina, 200 = dvojnásobek |
| `ghostSharp` | 0 až 100 | 12.5 | 50 | ostrost odlesků ve skle, 50 = podle vzhledu, 0 = bez obrysu |
| `ghostBlur` | 0 až 100 | 12.5 | 0 | rozmazání odlesků ve skle, 0 = podle vzhledu, 100 = úplně rozostřené |
| `glow` | 0 až 200 | 10 | 100 | závoj a žár, 100 = podle vzhledu, 0 = vypnuto |
| `halation` | 0 až 200 | 10 | 100 | halace, 100 = jak ji má objektiv, 0 = vypnuto, 200 = silná, u všech objektivů stejná |
| `torch` | 0 až 200 | 10 | 0 | baterka mimo záběr, 0 = vypnuto |
| `torchX` | -150 až 150 | 5 | -112 | baterka vodorovně, 100 = pravý kraj obrazu |
| `torchY` | -150 až 150 | 5 | -45 | baterka svisle, 100 = dolní kraj obrazu |
| `flareX` | -100 až 100 | 5 | 0 | posun pruhů a odlesků ve skle od světla vodorovně, 100 = polovina šířky obrazu |
| `flareY` | -100 až 100 | 5 | 0 | posun pruhů a odlesků ve skle od světla svisle, 100 = polovina výšky obrazu, + dolů |
| `streakTurn` | -90 až 90 | 5 | 0 | natočení pruhů ve stupních po směru hodin, 90 = svislé |
| `torchTint` | 0 až 8 | 1 | 0 | barva baterky: 0 podle vzhledu, 1 bílá, 2 teplá, 3 svíčka, 4 modrá, 5 azurová, 6 zelená, 7 fialová, 8 červená |

| vzhled odlesků | lens | arcana | candles | oldglass | startrek | scifi |
|---|---|---|---|---|---|---|
| `gain` | 100 | 70 | 100 | 100 | 130 | 130 |
| `length` | 100 | 80 | 60 | 50 | 150 | 200 |
| `softness` | 50 | 45 | 75 | 90 | 50 | 10 |
| `sensitivity` | 50 | 50 | 65 | 55 | 60 | 55 |
| `streak` | 100 | 70 | 45 | 35 | 120 | 170 |
| `side` | 100 | 50 | 30 | 40 | 170 | 110 |
| `ghosts` | 100 | 70 | 110 | 170 | 90 | 50 |
| `glow` | 100 | 60 | 140 | 180 | 110 | 50 |
| `ghostShift` | 0 | 0 | 0 | 25 | 0 | -25 |
| `ghostSet` | 2 | 1 | 8 | 7 | 6 | 5 |
| `ghostSharp` | 50 | 55 | 45 | 40 | 50 | 80 |
| `ghostBlur` | 0 | 0 | 25 | 40 | 0 | 0 |
| `torch` | 0 | 0 | 0 | 80 | 90 | 0 |
| `torchX` | -112 | -112 | -112 | 115 | -112 | -112 |
| `torchY` | -45 | -45 | -45 | -80 | -45 | -45 |
| `share` | 0 | 0 | 0.5 | 0.4 | 0.85 | 0.95 |
| `coating` | (1, 1, 1) | (1, 1, 1) | (1, 0.46, 0.1) | (1, 0.68, 0.3) | (0.1, 0.3, 1) | (0.08, 0.62, 1) |
| `accent` | (0.35, 0.9, 1) | (0.35, 0.9, 1) | (1, 0.6, 0.35) | (0.6, 1, 0.7) | (1, 0.45, 0.8) | (0.4, 0.6, 1) |
| `torchColor` | (1, 1, 1) | (1, 1, 1) | (1, 1, 1) | (1, 0.78, 0.45) | (1, 1, 1) | (1, 1, 1) |

| ovladač | DZOFilm Arcana 32mm | DZOFilm Arcana 45mm | DZOFilm Arcana 75mm | Helios 44-2 58mm | Petzval 85mm | DZOFilm X-Tract 18-28mm T8 Probe |
|---|---|---|---|---|---|---|
| `shape` | 0 | 0 | 0 | 0 | 0 | 0 |
| `blades` | 14 | 14 | 14 | 8 | 16 | 10 |
| `curvature` | 1 | 1 | 1 | 1 | 1 | 0.75 |
| `rotation` | 0 | 0 | 0 | 0 | 0 | 0 |
| `squeeze` | 1.9 | 1.95 | 1.9 | 1 | 1 | 1 |
| `swirl` | 1 | 1 | 1 | 1 | 1.2 | 0.25 |
| `edge` | 0 | 0 | 0 | 0.45 | 0.5 | -0.2 |
| `highlight` | 0.5 | 0.5 | 0.5 | 0.5 | 0.5 | 0.5 |
| `flareColor` | 0 | 0 | 0 | 1 | 1 | 1 |
| `flareVariant` | 3 | 3 | 3 | 0 | 0 | 0 |
| `flareGain` | 0.55 | 0.55 | 0.55 | 0 | 0 | 0 |
| `flareLength` | 0.8 | 0.8 | 0.8 | 0.5 | 0.5 | 0.5 |
| `clipShape` | 0 | 0 | 0 | 0 | 0 | 0 |
| `fringe` | 0.3 | 0.3 | 0.3 | 0.5 | 0.4 | 0.1 |
| `fieldCurve` | 0.25 | 0.2 | 0.15 | 0.6 | 0.85 | 0 |
| `flareThreshold` | 1.5 | 1.5 | 1.5 | 1.5 | 1.5 | 1.5 |
| `flareThickness` | 0.2 | 0.2 | 0.2 | 0.2 | 0.2 | 0.2 |
| `distortH` | 0.23 | 0.087 | 0.03 | 0.01 | -0.0104 | 0 |
| `distortV` | 0.19 | 0.064 | 0.01 | 0.01 | -0.0104 | 0 |
| `bowV` | 1.1 | 0 | 0.2 | 1 | 1 | 1 |
| `stretchV` | 0 | 0 | 0 | 1 | 1 | 1 |
| `frontRadius` | 0.98 | 1.02 | 1.08 | 0 | 0 | 0 |
| `frontAspect` | 1.1 | 0.88 | 0.76 | 1 | 1 | 1 |
| `frontMoveX` | 0.86 | 0.8 | 0.51 | 0 | 0 | 0 |
| `frontMoveY` | 1.35 | 0.9 | 1.2 | 0 | 0 | 0 |
| `fullStop` | 2.1 | 2.1 | 2.1 | 1.3 | 2.3 | 8 |
| `flareLens` | 1 | 2 | 3 | 0 | 0 | 0 |
| `chroma` | 0.21 | 0.18 | 0.15 | 0.24 | 0.14 | 0.06 |
| `chromaAxis` | 0.65 | 0.65 | 0.65 | 0 | 0 | 0 |
| `edgeSoft` | 0.25 | 0.15 | 0.1 | 0.6 | 0.85 | 0.1 |
| `vignette` | 0.38 | 0.36 | 0.23 | 0.5 | 1.2 | 0.15 |
| `vignetteOpen` | 2.1 | 2.1 | 2.1 | 2.2 | 2.3 | 8 |
| `vignetteStops` | 4 | 4 | 4 | 1 | 1.15 | 1 |
| `vignetteRest` | 0.5 | 0.45 | 0.35 | 0.1 | 0.12 | 0.7 |
| `veil` | 0 | 0 | 0 | 0.045 | 0 | 0.01 |
| `warmth` | 0.08 | 0.08 | 0.08 | 0.4 | 0.05 | 0 |
| `discRim` | 0.9 | 0.9 | 0.9 | 0 | 0 | 0 |
| `discRings` | 0 | 0 | 0 | 0.16 | 0 | 0 |
| `discLean` | 0.4 | 0.4 | 0.4 | 0.35 | 0 | 0 |
| `squeezeEdge` | 0.3 | 0.25 | 0.2 | 0 | 0 | 0 |
| `glow` | 0.5 | 0.45 | 0.4 | 1 | 0.7 | 0.4 |
| `astigmatism` | 0 | 0 | 0 | 0 | 0.24 | 0 |
| `softness` | 0 | 0 | 0 | 0 | 0.85 | 0 |
| `imageCircle` | 0 | 0 | 0 | 0 | 0.7 | 0 |
| `nearest` | 0.2 | 0.2 | 0.2 | 0.2 | 0.2 | 0.01 |
| `blurScale` | 1 | 1 | 1 | 1 | 1 | 0.1 |

## Clona: `focus.stop`

`Lens.build(preset, modifiers, blurMetres, focus, aspect)`, pole `focus.stop`:

- **Hodnota:** číslo T tak, jak ho ukazuje menu, například `2.1`. Bez jednotky, není to index ani f/.
- **Rozsah:** 1.3 až 16. Hodnoty mimo se oříznou na kraj.
- **Když chybí** (`nil`): plná díra daného objektivu (DZOFilm Arcana 32mm T2.1, DZOFilm Arcana 45mm T2.1, DZOFilm Arcana 75mm T2.1, Helios 44-2 58mm T1.3, Petzval 85mm T2.3, DZOFilm X-Tract 18-28mm T8 Probe T8). Stejně se zachová i číslo místo tabulky `focus`.
- **Jemnost:** 256 stupňů, jeden je 1.0 %. Seznam z menu se přenese jako 1.3 jako 1.30, 1.5 jako 1.51, 1.8 jako 1.80, 2.1 jako 2.11, 2.4 jako 2.39, 2.8 jako 2.80, 3.4 jako 3.41, 4 jako 3.99, 4.8 jako 4.81, 5.6 jako 5.58, 8 jako 8.03, 11 jako 11.01, 16 jako 16.00.
- **Co dělá:** u tří objektivů Arcana zmenší řez disků a zkrátí čárky a závoj flare. Otevřenější clona než plná díra objektivu se počítá jako plná díra. Ostatním objektivům tvar nemění.
- **Co nedělá:** velikost rozostření. Tu dál určuje `blurMetres`, tedy `Lens.blurStrength(fov, T, boost)`. Posílejte stejné T do obou.

## Pořadí objektivů

0 vypnuto, 1 `arcana32`, 2 `arcana45`, 3 `arcana75`, 4 `helios44`, 5 `petzval85`, 6 `xtract24`.
