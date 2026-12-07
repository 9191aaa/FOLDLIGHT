# Active skill icons

One icon per active skill, named by `content_id`, in the same folded-paper style as the [upgrade](../upgrades/README.md) and [weapon](../weapons/README.md) icons. Every place that shows a skill draws it through `draw_icon` in `scripts/roguelite/ui/active_skill_art.gd`: reward cards, the skill collection, the HUD skill tile, skill badges and touch controls.

- `<id>.png` (256×256) is used when the icon is drawn wider than 72 px (reward cards).
- `small/<id>.png` (64×64, downscaled offline with Lanczos) is used below that (collection rows, HUD tile, badges, touch controls).

A skill without a file falls back to the old vector silhouette.

Generated with `gpt-image-2.6-sunburst` in GPT Image Playground as one 2160×1440 transparent sheet (3 columns × 2 rows), using the shared style block from the upgrade icons with "readable at 32 pixels" and these cells:

1. `paper_burst` 纸潮迸灯: a round paper lantern bursting open, with a ring of shards flying outward
2. `mirror_step` 镜步: a small origami figure stepping out of an upright mirror, leaving a translucent copy behind
3. `ink_wash` 洗墨盏: a folded paper teacup with swirling clear water washing a curl of ink over its rim
4. `crease_anchor` 定折锚: an origami anchor under a faint dome of light
5. `tide_clock` 停潮钟: an origami hourglass holding a small frozen wave
6. `sun_stamp` 日印: a square paper seal stamp whose base glows with a sun emblem

Cut with `python3 tools/art/slice_icon_sheet.py --small=64 SHEET.png assets/icons/active_skills paper_burst mirror_step ink_wash crease_anchor tide_clock sun_stamp`.
