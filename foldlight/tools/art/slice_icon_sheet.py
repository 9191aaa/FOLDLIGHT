"""Cut a transparent icon sheet (3 columns, any number of rows) into square icons.

Usage: python3 slice_icon_sheet.py [--small=PX] SHEET.png OUT_DIR id1 id2 ...
Ids are in reading order (row by row); their count sets the rows (3 per row).
--small=PX also writes OUT_DIR/small/<id>.png at PX x PX for HUD-sized use. Each icon is trimmed to its alpha
bounds, centred on a square canvas with a small margin and saved at 256x256.
Shapes are grouped by connected component (after a small dilation, so sparks
and petals stay with their icon) and assigned to the cell holding their
centre, so an icon that pokes past its cell is kept whole. The script fails if
a cell ends up empty or an icon spans far more than one cell (icons merged).
"""
import os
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
    args = sys.argv[1:]
    small = 0
    if args and args[0].startswith("--small="):
        small = int(args.pop(0).split("=", 1)[1])
    sheet_path, out_dir, *ids = args
    if not ids or len(ids) % 3:
        sys.exit("need ids in rows of three")
    grid_cols, grid_rows = 3, len(ids) // 3
    if small:
        os.makedirs(f"{out_dir}/small", exist_ok=True)
    sheet = Image.open(sheet_path).convert("RGBA")
    rgba = np.asarray(sheet)
    alpha = rgba[..., 3]
    h, w = alpha.shape
    if (alpha < ALPHA_CUT).mean() < 0.3:
        sys.exit("sheet background is not transparent")
    mask = alpha >= ALPHA_CUT
    joined = ndimage.binary_dilation(mask, iterations=JOIN_RADIUS)
    labels, count = ndimage.label(joined)
    owners = [[] for _ in ids]
    for label in range(1, count + 1):
        part = (labels == label) & mask
        if part.sum() < MIN_PART:
            continue
        yy, xx = np.nonzero(part)
        row = min(grid_rows - 1, int(yy.mean() * grid_rows / h))
        col = min(grid_cols - 1, int(xx.mean() * grid_cols / w))
        owners[row * grid_cols + col].append(label)
    for index, content_id in enumerate(ids):
        if not owners[index]:
            sys.exit(f"cell {index + 1} ({content_id}) is empty")
        # Keep the soft edge too: everything inside this icon's joined region.
        own = np.isin(labels, owners[index]) & (alpha >= 8)
        rows = np.where(own.any(axis=1))[0]
        cols = np.where(own.any(axis=0))[0]
        if rows[-1] - rows[0] > 1.5 * h / grid_rows or cols[-1] - cols[0] > 1.5 * w / grid_cols:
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
        if small:
            full = Image.fromarray(canvas, "RGBA")
            full.resize((small, small), Image.LANCZOS).save(f"{out_dir}/small/{content_id}.png", optimize=True)
        print(f"{content_id}: cell {index + 1}, trimmed {crop.shape[1]}x{crop.shape[0]}")


if __name__ == "__main__":
    main()
