# Weapon icons

One icon per automatic weapon, named by `content_id`, in the same folded-paper style as the [upgrade icons](../upgrades/README.md). Looked up through `scripts/ui/content_icons.gd`:

- `<id>.png` (256×256): the emblem disc on weapon reward cards.
- `small/<id>.png` (64×64, downscaled offline with Lanczos): the HUD weapon bar, drawn at 44 px on desktop and 36 px on mobile. A pre-shrunk copy keeps the icon crisp there without mipmaps.

A weapon without a file falls back to the old vector symbol.

Generated with `gpt-image-2.6-sunburst` in GPT Image Playground as one 2160×1440 transparent sheet (3 columns × 2 rows), using the shared style block from the upgrade icons with "readable at 32 pixels" and these cells:

1. `crease_lantern` 折灯: a tall faceted paper lantern on a short handle with one bright straight beam from its top
2. `needle_orbit` 环针灯: a small glowing orb circled by four orbiting paper needles
3. `prism_fan` 棱光扇: an open folding fan whose ribs shoot three short prismatic beams
4. `returning_gull` 回潮鸥: an origami gull with M-shaped wings and a trail looping back toward it
5. `sun_thread` 日裁线: a paper sun disc cut diagonally by one taut golden thread
6. `tide_bell` 潮钟: an origami bell with a golden ring of light expanding from its rim

Cut with `python3 tools/art/slice_icon_sheet.py --small=64 SHEET.png assets/icons/weapons crease_lantern needle_orbit prism_fan returning_gull sun_thread tide_bell`.
