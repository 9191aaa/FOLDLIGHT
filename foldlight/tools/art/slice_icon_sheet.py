"""Cut a 3x3 transparent icon sheet into nine square icons.

Usage: python3 slice_icon_sheet.py SHEET.png OUT_DIR id1 id2 ... id9
Ids are in reading order (row by row). Each icon is trimmed to its alpha
bounds, centred on a square canvas with a small margin and saved at 256x256.
Shapes are grouped by connected component (after a small dilation, so sparks
and petals stay with their icon) and assigned to the cell holding their
centre, so an icon that pokes past its cell is kept whole. The script fails if
a cell ends up empty or an icon spans far more than one cell (icons merged).
"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage

SIZE = 256
MARGIN = 0.06       # empty border kept around each trimmed icon
ALPHA_CUT = 24      # alpha below this counts as background
JOIN_RADIUS = 18     # pixels: parts closer than this belong to one icon
MIN_PART = 40       # pixels: smaller specks are dropped


def main() -> None:
    sheet_path, out_dir, *ids = sys.argv[1:]
    if len(ids) != 9:
        sys.exit("need exactly nine ids")
    sheet = Image.open(sheet_path).convert("RGBA")
    rgba = np.asarray(sheet)
    alpha = rgba[..., 3]
    h, w = alpha.shape
    if (alpha < ALPHA_CUT).mean() < 0.3:
        sys.exit("sheet background is not transparent")
    mask = alpha >= ALPHA_CUT
    joined = ndimage.binary_dilation(mask, iterations=JOIN_RADIUS)
    labels, count = ndimage.label(joined)
    owners = [[] for _ in range(9)]
    for label in range(1, count + 1):
        part = (labels == label) & mask
        if part.sum() < MIN_PART:
            continue
        yy, xx = np.nonzero(part)
        row = min(2, int(yy.mean() * 3 / h))
        col = min(2, int(xx.mean() * 3 / w))
        owners[row * 3 + col].append(label)
    for index, content_id in enumerate(ids):
        if not owners[index]:
            sys.exit(f"cell {index + 1} ({content_id}) is empty")
        # Keep the soft edge too: everything inside this icon's joined region.
        own = np.isin(labels, owners[index]) & (alpha >= 8)
        rows = np.where(own.any(axis=1))[0]
        cols = np.where(own.any(axis=0))[0]
        if rows[-1] - rows[0] > 1.5 * h / 3 or cols[-1] - cols[0] > 1.5 * w / 3:
            sys.exit(f"cell {index + 1} ({content_id}) is too large: icons probably merged")
        crop = rgba[rows[0]:rows[-1] + 1, cols[0]:cols[-1] + 1].copy()
        crop[~own[rows[0]:rows[-1] + 1, cols[0]:cols[-1] + 1]] = 0  # keep only this icon
        side = int(max(crop.shape[:2]) / (1.0 - 2 * MARGIN))
        canvas = np.zeros((side, side, 4), np.uint8)
        top = (side - crop.shape[0]) // 2
        left = (side - crop.shape[1]) // 2
        canvas[top:top + crop.shape[0], left:left + crop.shape[1]] = crop
        icon = Image.fromarray(canvas, "RGBA").resize((SIZE, SIZE), Image.LANCZOS)
        icon.save(f"{out_dir}/{content_id}.png", optimize=True)
        print(f"{content_id}: cell {index + 1}, trimmed {crop.shape[1]}x{crop.shape[0]}")


if __name__ == "__main__":
    main()
