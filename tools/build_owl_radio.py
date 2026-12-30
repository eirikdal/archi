from fontTools.ttLib import TTFont
from fontTools.pens.ttGlyphPen import TTGlyphPen
from string import ascii_lowercase
from fontTools.otlLib.builder import buildLookup, buildSingleSubstSubtable
from fontTools.ttLib.tables import otTables as ot

from pathlib import Path

# Original 75-unit pixel lattice, new Latin outline decisions. Preserve all advances.
# Existing Trail Radio is derived from Jersey 10, SIL OFL. Changes are a prototype.
patterns = {
    "E": ["######", "######", "##...#", "##....", "#####.", "#####.", "##....", "##....", "######", ".#####"],
    "F": ["######", "######", "##...#", "##....", "#####.", "#####.", "##....", "##....", "##....", "##...."],
    "T": ["######", "######", "#.##.#", "..##..", "..##..", "..##..", "..##..", "..##..", "..##..", "..##.."],
    "K": ["##..##", "##..##", "##.##.", "##.##.", "####..", "#####.", "##.###", "##..##", "##..##", "##..##"],
    "R": [
        "######.",
        "#######",
        "##...##",
        "##...##",
        "##...##",
        "######.",
        "#####..",
        "##.###.",
        "##..###",
        "##...##",
    ],
    "Y": [
        "##....##",
        "##....##",
        "##....##",
        "##....##",
        ".##..##.",
        ".######.",
        "..####..",
        "...##...",
        "...##...",
        "...##...",
    ],
    "L": ["##...", "##...", "##...", "##...", "##...", "##...", "##...", "##...", "#####", ".####"],
}


def trace(pattern):
    # Union grid pixels by eliminating shared edges, retaining clockwise contours.
    edges = set()
    for j, row in enumerate(pattern):
        for i, c in enumerate(row):
            if c != "#":
                continue
            y = 10 - j - 1
            pts = [(i, y), (i, y + 1), (i + 1, y + 1), (i + 1, y)]
            for a, b in zip(pts, pts[1:] + pts[:1]):
                if (b, a) in edges:
                    edges.remove((b, a))
                else:
                    edges.add((a, b))
    pen = TTGlyphPen(None)
    while edges:
        start, cur = next(iter(edges))
        edges.remove((start, cur))
        points = [start, cur]
        prev = start
        while cur != start:
            nxt = [b for a, b in edges if a == cur]
            if not nxt:
                raise ValueError("broken contour")
            dx, dy = cur[0] - prev[0], cur[1] - prev[1]

            def key(b):
                bx, by = b[0] - cur[0], b[1] - cur[1]
                cross = dx * by - dy * bx
                return (cross, -(dx * bx + dy * by))

            b = min(nxt, key=key)
            edges.remove((cur, b))
            prev, cur = cur, b
            points.append(cur)
        points = points[:-1]
        # simplify collinear corners
        corners = []
        for k, p in enumerate(points):
            a, b = points[k - 1], points[(k + 1) % len(points)]
            if (p[0] - a[0]) * (b[1] - p[1]) != (p[1] - a[1]) * (b[0] - p[0]):
                corners.append(p)
        pen.moveTo(tuple(v * 75 for v in corners[0]))
        for p in corners[1:]:
            pen.lineTo(tuple(v * 75 for v in p))
        pen.closePath()
    return pen.glyph()


fonts = Path(__file__).resolve().parents[1] / "art/fonts"
display_shapes = {
    # Twin ears and a short central beak over one open counter.
    "O": [
        "###.###",
        "#######",
        "##.#.##",
        "##.#.##",
        "##...##",
        "##...##",
        "##...##",
        "##...##",
        ".#####.",
        "..###..",
    ],
    # High bar and a split, stepped foot.
    "A": [
        "..###..",
        ".#####.",
        "##...##",
        "##...##",
        "#######",
        "#######",
        "##...##",
        "##...##",
        "##...##",
        "#.....#",
    ],
}


def menu_caps(font):
    # Opt-in stylistic set for mixed-case controls. Retain the original GSUB rules.
    table = font["GSUB"].table
    cmap = font.getBestCmap()
    pairs = {cmap[ord(c)]: cmap[ord(c.upper())] for c in ascii_lowercase}
    lookup = buildLookup([buildSingleSubstSubtable(pairs)])
    record = ot.FeatureRecord()
    record.FeatureTag = "ss01"
    record.Feature = ot.Feature()
    record.Feature.FeatureParams = None
    record.Feature.LookupListIndex = [len(table.LookupList.Lookup)]
    table.LookupList.Lookup.append(lookup)
    # Insert before tnum to keep the feature list sorted.
    features = table.FeatureList.FeatureRecord
    index = next(i for i, item in enumerate(features) if item.FeatureTag > "ss01")
    features.insert(index, record)
    for script in table.ScriptList.ScriptRecord:
        for lang in [script.Script.DefaultLangSys] + [r.LangSys for r in script.Script.LangSysRecord]:
            if lang:
                lang.FeatureIndex = sorted([i + (i >= index) for i in lang.FeatureIndex] + [index])


def build(family, shapes):
    font = TTFont(fonts / "TrailRadio-Regular.ttf", recalcTimestamp=False)
    original = font.getBestCmap().copy()
    metrics = font["hmtx"].metrics.copy()
    for char, rows in shapes.items():
        code = ord(char)
        source = original[code]
        # Leave shared outlines and composites in place, including Cyrillic К Т О А.
        name = source + ".owl"
        font["glyf"][name] = trace(rows)
        font["hmtx"][name] = metrics[source]
        for table in font["cmap"].tables:
            if table.cmap.get(code) == source:
                table.cmap[code] = name
    # Embed both equipment markers for web targets without system fallback.
    for code, middle in [(0x25CB, "#....#"), (0x25CF, "######")]:
        name = f"uni{code:04X}"
        font["glyf"][name] = trace(["......"] * 2 + [".####.", "######", middle, middle, "######", ".####."])
        font["hmtx"][name] = (525, 0)
        for table in font["cmap"].tables:
            if table.isUnicode():
                table.cmap[code] = name
    menu_caps(font)
    stem = family.replace(" ", "") + "-Regular"
    names = {
        1: family,
        2: "Regular",
        3: stem + " 1.0",
        4: family + " Regular",
        6: stem,
        16: family,
        17: "Regular",
    }
    for record in list(font["name"].names):
        if record.nameID in names:
            font["name"].setName(
                names[record.nameID], record.nameID, record.platformID, record.platEncID, record.langID
            )
    path = fonts / (stem + ".ttf")
    font.save(path)
    result = TTFont(path)
    cmap = result.getBestCmap()
    assert cmap.keys() - original.keys() == {0x25CB, 0x25CF}
    for code, glyph in original.items():
        assert result["hmtx"][cmap[code]] == metrics[glyph]
        if chr(code) not in shapes:
            assert cmap[code] == glyph


if __name__ == "__main__":
    build("Owl Radio", patterns)
    build("Owl Radio Display", patterns | display_shapes)
