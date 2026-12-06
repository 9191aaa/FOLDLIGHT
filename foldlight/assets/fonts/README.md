# Foldlight Sans SC

`FoldlightSansSC.woff2` is the bundled Chinese font for the Web export. Desktop builds continue to use their existing system fonts.

The font is derived from [Noto Sans SC](https://github.com/google/fonts/tree/main/ofl/notosanssc), distributed under the [SIL Open Font License 1.1](OFL-NotoSansSC.txt). The upstream variable TTF was instantiated at weight 400 and renamed to Foldlight Sans SC before WOFF2 compression. All 30,890 glyphs were retained; this is not a subset of the current game text.

Source: `https://raw.githubusercontent.com/google/fonts/main/ofl/notosanssc/NotoSansSC%5Bwght%5D.ttf`

Build tools: FontTools 4.65.0 (`varLib.instancer`, `TTFont`) and Brotli. Set `wght=400`, rename name-table IDs 1/3/4/6/16 to the Foldlight family, set IDs 2/17 to Regular, and save with `font.flavor = 'woff2'`. The original copyright and license records are preserved.

The license is included in the Web export alongside the font.

# Foldlight Serif SC

`FoldlightSerifSC.woff2` is the display face for headings and numbers (card titles, HUD numbers, screen titles). It is derived from [Noto Serif SC](https://github.com/google/fonts/tree/main/ofl/notoserifsc), distributed under the [SIL Open Font License 1.1](OFL-NotoSerifSC.txt).

Source: `https://raw.githubusercontent.com/google/fonts/main/ofl/notoserifsc/NotoSerifSC%5Bwght%5D.ttf`

Build: FontTools `varLib.instancer` at `wght=700`, then `subset` to every non-ASCII character found in the project's `.gd`, `.tres`, `.tscn`, `.csv`, `.cfg`, `.json` and `.md` files plus printable ASCII and common Chinese punctuation (1,913 glyphs), renamed to Foldlight Serif SC Bold and saved as WOFF2. Characters outside the subset fall back to the body font at runtime (`FoldlightTheme.heading_font()`), so new text never renders as missing glyphs; rebuild the subset when adding headings with new characters.
