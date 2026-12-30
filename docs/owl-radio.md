# Owl Radio

The painted Owlboys logo stays intact. Owl Radio Display echoes its brow in the Latin O with a shallow notch, a short hanging stroke and a taper at the base. The A has a higher bar and split feet. Try START, OPTIONS, PETRO and OLHA at 1152×648. Check whether the O still reads immediately beside U and 0, especially in the smaller buttons. The Ukrainian lettering reference informed the rhythm and terminal cuts. No specimen outlines were used.

The dialogue and banter use Owl Radio Regular. Both cuts retain the approved E F K L R T Y pixel patterns, the original 75-unit grid, advances, native tracking and line metrics. The garage uses two extra pixels between detail lines. Control themes are local. OwlCaps.tres enables OpenType ss01 (1936928817) to show ASCII lowercase as capitals in controls without rewriting their strings. HUD labels use Godot uppercase. The original radio Cyrillic shares some glyphs with Latin, so the build gives the changed Latin forms separate outlines. Both fonts also include the two garage markers ○ and ● for Web.

## Rebuild

From the repository root with Python 3.11 or newer in a virtual environment, run

```sh
python -m pip install fonttools==4.61.1
python tools/build_owl_radio.py
GODOT_BIN=/path/to/godot-4.8 bash tools/check.sh --import --audit
```

The script adapts the grid tracer and seven forms from OwlRadio-Refinement.py in OwlRadio-Concept-source.zip (SHA-256 c6e58da4edd55a645ee9b9f9b650799b7034ada397bc6faad84d25d37a75179d). It only needs the tracked art/fonts/TrailRadio-Regular.ttf (SHA-256 143e9c274ed81f2b0b937a38891f3ff00bdb509328be8d12df91e664c8f307f6). It writes two newly named TTFs beside it and checks original coverage and advances. Keep the source and import settings intact.

Derived from Trail Radio, based on Jersey 10. Copyright 2023 The Soft Type Project Authors (https://github.com/scfried/soft-type-jersey). Both derivatives retain the font copyright, designer and licence metadata and are distributed under the [SIL Open Font License 1.1](../art/fonts/OFL.txt).
