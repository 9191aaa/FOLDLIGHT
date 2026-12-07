# Upgrade icons

One icon per upgrade (折痕), named by `content_id`, shown in the emblem disc of the three-choice reward card (looked up through `scripts/ui/content_icons.gd`). Weapons and active skills have their own sets in [../weapons](../weapons/README.md) and [../active_skills](../active_skills/README.md). An upgrade without a file here falls back to the faceted vector symbols.

The icons were generated with OpenAI's `gpt-image-2.6-sunburst` model through the GPT Image Playground desktop app (December 2026): one 2048×2048 transparent PNG per upgrade family, laid out as a 3×3 sheet, then cut with `tools/art/slice_icon_sheet.py` (shapes grouped by the cell holding their centre, trimmed to alpha, 6% margin, 256×256). They are drawn untinted; the card's accent ring and rarity tag carry the colour coding.

## Shared style block

> A 3x3 sheet of nine game icons for the upgrades of a paper-craft roguelite, all in one consistent style. Style: each icon is a small origami sculpture folded from matte cream paper (#e6e4d5) with soft warm-grey shading on the shadowed facets, crisp fold creases, thin warm gold edges (#d7af70) on a few key lines, and soft white light where light is involved. Front view, gentle light from the top left, bold simple silhouette that stays readable at 64 pixels, minimal detail. Layout: an invisible 3x3 grid of equal square cells; each icon is centred in its own cell and fills about 70% of it, with clear empty space between icons. Transparent background, no grid lines, no frames, no circles or plates behind the icons, no shadows on the background, no text, no letters, no numbers.

## Icons by sheet (reading order)

| Family | Icons |
| --- | --- |
| Weapon | `luminous_pierce` beam through two sheets · `needle_eye` needle with a star eye · `rapid_crease` heavy faceted bullet · `steady_lantern` lantern with rapid rays · `hunter_mark` stamp with a crescent cut · `prism_echo` prism splitting a ray · `returning_edge` boomerang blade · `twin_fold` two parallel darts · `paper_storm` whirl of shards |
| Fold | `crescent_field` crescent fan · `dense_fold` concentric rings · `quiet_hinge` hinge with a gold pin · `wide_return` bowl of light orbs · `afterglow` glowing shield · `clean_crease` sheet shaking off ink · `mirror_tax` mirror balance · `sixfold_memory` six-pointed star · `perfect_release` flower releasing petals |
| Dash | `long_glide` glider with a trail · `slipstream` wind ribbons · `swift_wing` swallow · `foldstep` footprint with return arrow · `phase_feather` half-translucent feather · `quick_recovery` wing curling into a circle · `razor_wake` dash ending in shards · `double_step` two overlapping wings · `kinetic_paper` pinwheel |
| Survival | `calm_current` boat on a wave · `ink_immunity` waxed sheet shedding ink · `thick_paper` layered heart · `glimmer_guard` box of sparks · `mend_on_clear` page stitched with gold · `steady_heart` pinned heart · `tiny_silhouette` small moth in a large outline · `last_lantern` candle with a last flame · `large_burden` contract with a red wax seal |

To redo one family, regenerate its sheet with the style block plus its three rows, then run `python3 tools/art/slice_icon_sheet.py SHEET.png assets/icons/upgrades id1 … id9` with the ids in the order above.
