"""Reflections of the lamp in the glass and the chains made of them. Place as a share of the lamp's distance on
the far side of the axis, sizes in picture heights, width over height for a 1.9x lens, edges and widths as a share of the radius."""
import math

DISC, RING, MOON, STAR, BAR = range(5)
CENTRE, ALWAYS, EDGE = -1, 0, 1
# name, place x, place y, half height, width/height, form, edge, rim, sides, cut or arc, light, coat, spread, trigger, share from
POOL = [
 ("pearl near",     -.72, -.70, .0095, .90, DISC, 1.0, 0.0, 0, 0,   .30, (.75, .92, 1),   .02, ALWAYS, .7),
 ("teal oval",      -.47, -.47, .027,  .66, DISC, .60, .30, 0, 0,   .17, (.25, .9, 1),    .035, ALWAYS, 0),
 ("ember arc",      -.37, -.34, .075,  .70, RING, .06, 0.0, 0, 3, .13, (1, .55, .3),    .05, EDGE,   .4),
 ("violet haze",    -.20, -.25, .095,  .62, DISC, .95, .10, 0, 0, .040, (.6, .45, 1),   .02, CENTRE, .5),
 ("needle",          .12,  .15, .0060, 4.6, BAR,  1.0, 0.0, 0, 0,   .24, (.4, .92, 1),    .00, ALWAYS, .7),
 ("green hexagon",   .27,  .30, .036,  .72, DISC, .50, .90, 1, 0, .08, (.35, 1, .65),   .035, ALWAYS, .1),
 ("amber grain",     .335, .335, .0100, .90, DISC, 1.0, 0.0, 0, 0, .40, (1, .75, .35),   .00, ALWAYS, .6),
 ("rose grain",      .40,  .36, .0062, .95, DISC, 1.0, 0.0, 0, 0,   .34, (1, .45, .6),    .00, CENTRE, .6),
 ("rose moon",       .50,  .52, .062,  .80, MOON, .30, .60, 0, .42, .22, (1, .38, .6),    .05, EDGE,   .3),
 ("blue hexagon",    .60,  .56, .078,  .76, DISC, .24, .90, 1, 0, .075, (.35, .45, 1),  .035, ALWAYS, .1),
 ("thin ring",       .68,  .66, .112,  .80, RING, .07, 0.0, 0, 2.2, .065, (.4, .78, 1),  .04, ALWAYS, .4),
 ("warm star",       .80,  .77, .050,  .84, STAR, .22, .35, 0, .5, .42, (1, .82, .6),    .04, EDGE,   .3),
 ("cyan pearl",      .79,  .84, .0145, .74, DISC, .90, .10, 0, 0, .70, (.5, .9, 1),     .02, ALWAYS, .4),
 ("white dust",      .87,  .80, .0055, 1.0, DISC, 1.0, 0.0, 0, 0, .95, (.85, .97, 1),   .00, CENTRE, .6),
 ("wide moon",       .90,  .87, .170,  .84, MOON, .20, .90, 0, .22, .085, (.25, .42, 1),  .04, EDGE,   .4),
 ("teal hexagon",   1.04, 1.06, .095,  .70, DISC, .45, .50, 1, 0, .065, (.2, .8, 1),    .035, ALWAYS, 0),
 ("mint ring",      1.17, 1.14, .026,  .76, RING, .17, 0.0, 0, 1.6, .19, (.45, 1, .8),   .06, ALWAYS, .4),
 ("violet hexagon", 1.28, 1.23, .044,  .72, DISC, .34, .90, 1, 0,   .15, (.8, .45, 1),    .035, ALWAYS, .3),
 ("magenta bar",    1.37, 1.30, .0085, 5.2, BAR,  1.0, 0.0, 0, 0,   .22, (1, .35, .8),    .00, CENTRE, .5),
 ("teal star",      1.42, 1.52, .085,  .78, STAR, .18, .45, 0, .8, .17, (.35, .95, .9),  .05, EDGE,   .5),
 ("amber moon",     1.52, 1.45, .036,  .80, MOON, .40, .50, 0, .50, .28, (1, .62, .25),   .05, EDGE,   .4),
 ("ice pearl",      1.60, 1.66, .011,  .80, DISC, 1.0, 0.0, 0, 0,   .30, (.7, .9, 1),     .02, ALWAYS, .7),
 ("amber veil",     1.75, 1.70, .210,  .76, DISC, .60, .60, 1, 0,   .036, (1, .62, .25),  .03, ALWAYS, .4),
 ("far disc",       2.10, 2.00, .120,  .74, DISC, .80, .20, 0, 0, .050, (1, .45, .55),  .05, CENTRE, .5),
 ("rainbow arc",     .30,  .30, .460, 1.00, RING, .037, 0.0, 0, 5,  .028, (.8, .9, 1),    .035, EDGE,   .45),
 ("outer hoop",     1.00, 1.00, .330,  .80, RING, .06, 0.0, 0, 2,   .026, (.6, .75, 1),   .06, CENTRE, .45),
]
NAMES = [p[0] for p in POOL]
CHAINS = {
 "1 clean":     ["teal oval", "needle", "amber grain", "blue hexagon", "cyan pearl", "teal hexagon", "mint ring", "ice pearl"],
 "2 classic":   ["pearl near", "teal oval", "violet haze", "needle", "green hexagon", "amber grain", "blue hexagon", "thin ring", "cyan pearl", "teal hexagon", "mint ring", "violet hexagon", "amber veil", "rainbow arc"],
 "3 moons":     ["teal oval", "ember arc", "rose grain", "rose moon", "cyan pearl", "white dust", "wide moon", "amber moon", "ice pearl", "outer hoop"],
 "4 stars":     ["pearl near", "amber grain", "warm star", "white dust", "teal hexagon", "teal star", "amber moon", "ice pearl", "far disc"],
 "5 lines":     ["pearl near", "needle", "rose grain", "thin ring", "cyan pearl", "mint ring", "magenta bar", "ice pearl", "outer hoop"],
 "6 cluster":   ["teal oval", "blue hexagon", "thin ring", "warm star", "cyan pearl", "white dust", "wide moon", "teal hexagon", "mint ring", "ice pearl"],
 "7 old glass": ["pearl near", "ember arc", "violet haze", "green hexagon", "amber grain", "rose moon", "thin ring", "warm star", "wide moon", "violet hexagon", "amber moon", "amber veil", "rainbow arc", "far disc"],
 "8 few":       ["violet haze", "rose grain", "cyan pearl", "white dust", "amber veil"],
}
SETS = list(CHAINS)

def hlsl():
    """Tables of the shader: four rows per element, then the chains with their widest elements first, padded with -1."""
    row = lambda *v: "float4(" + ", ".join(f"{float(x):g}" for x in v) + ")"
    rows = [r for n, kx, ky, h, asp, form, edge, rim, sides, cut, light, coat, spread, trigger, start in POOL
            for r in (row(kx, ky, h, asp), row(edge, rim, cut, light), row(*coat, spread), row(form, sides, trigger, start))]
    longest = max(map(len, CHAINS.values()))
    wide = lambda n: -POOL[NAMES.index(n)][3] * max(POOL[NAMES.index(n)][4], 1)
    sets = [str(NAMES.index(sorted(c, key=wide)[i])) if i < len(c) else "-1" for c in CHAINS.values() for i in range(longest)]
    return (f"static const int LENS_CHAIN_MOST = {longest};\n"
            "/// Reflections of the lamp, four rows each: place as a share of the distance of the lamp on the far side of the axis, sideways\n"
            "/// and upwards, half height in picture heights, width over height for a 1.9x lens; share of the radius over which the edge\n"
            "/// fades or half thickness of a ring, bright middle 0 to bright rim 1, how open the shape is, light; coating and how much larger\n"
            "/// red is than green; form (0 disc, 1 ring, 2 moon, 3 star, 4 bar), 1 for straight sides, where the lamp brightens it (-1 near\n"
            "/// the axis, 1 near the edge), share from which a lamp gets it.\n"
            f"static const float4 LENS_CHAIN_POOL[{len(rows)}] = {{ " + ", ".join(rows) + " };\n"
            "/// Rows of the pool in every chain, the widest first.\n"
            f"static const int LENS_CHAIN_SETS[{len(sets)}] = {{ " + ", ".join(sets) + " };\n")
