# Textures

These images were generated with OpenAI's `gpt-image-2.6-sunburst` model through the GPT Image Playground desktop app (December 2026), then processed with `tools/art/make_paper_textures.py`.

| File | Use | Source |
| --- | --- | --- |
| `paper_grain_sea.png` | Grain over every sea floor (`PaperSeascape.draw_region`): endless maps, room backdrops, the route atlas | 1024² deep teal paper, made seamless, halved to 512², drawn at 1024 world units per tile |
| `paper_grain_card.png` | Grain on reward cards (`FoldlightRewardCard._draw_paper_grain`) | 1024² cream paper, made seamless, halved to 512², drawn 1:1 |
| `title_key_art.webp` | Title screen backdrop (`FoldlightRogueVisualCanvas._draw_title_art`) | 2560×1440 key art, resized to 1920×1080, lossless (lossy WebP blocks up in the dark fog) |

## Grain overlays

The two grain files are not colour textures. Each pixel is white (lighter than the paper's average) or black (darker), and its alpha is how much lighter or darker. The alphas are calibrated for the luminance of the surface they are drawn over (about 48 for the rendered sea floors, about 228 for the card), so drawing them leaves the average colour unchanged and only adds paper texture. That keeps all three region palettes and the card's attention tint intact.

`PaperArt.draw_grain()` tiles them by clipping one tile at a time to the target shape, so the canvas item never needs texture repeat (which its labels would inherit).

## Prompts

- Cream paper: "Seamless tileable texture of handmade cream paper, base colour #e6e4d5, subtle long plant fibres and soft mottling, very low contrast, flat even lighting, straight top-down scan. No folds, no creases, no shadows, no stains, no vignette, no text, no border. All four edges must tile seamlessly." 1024×1024.
- Deep sea paper: "Seamless tileable texture of deep teal-black paper, colours between #091923 and #173844, faint paper fibres and very soft, shallow fold creases that suggest gentle water ripples, extremely low contrast, flat even lighting, straight top-down scan. No highlights, no objects, no vignette, no text, no border. All four edges must tile seamlessly." 1024×1024.
- Key art: "Wide cinematic key art for a minimalist roguelite game. A single small origami paper moth folded from cream paper (#e6e4d5) with a thin warm gold edge (#d7af70) glides low over an endless sea made of folded dark teal paper (#0b1b23 to #173844). Soft cyan light (#77d5c6) glows through the paper creases like bioluminescence and leaves a faint trail behind the moth. The moth sits in the right third; the left half is calm, dark and nearly empty for a title. Handmade paper-craft diorama look, visible paper fibres, shallow depth of field, light fog, quiet and atmospheric, low saturation. No text, no letters, no logo, no people." 2560×1440.

The model's "seamless" output still had visible seams; the script fixes that with a variance-preserving cross-fade against a half-offset copy.
