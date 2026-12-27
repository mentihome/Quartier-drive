"""Local estimates for tightly framed single-person reference views."""

import numpy as np


def frame(pixels, aspect, view):
    """Fit a single centred subject against transparency or a plain backdrop."""
    rgb = pixels[:, :, :3]
    if (pixels[:, :, 3] < 0.2).mean() > 0.03:
        mask = pixels[:, :, 3] > 0.65
    else:
        background = np.median(
            np.vstack([rgb[:10, :10].reshape(-1, 3), rgb[:10, -10:].reshape(-1, 3)]),
            axis=0,
        )
        mask = np.linalg.norm(rgb - background, axis=2) > 0.14
    h, w = mask.shape
    rows = np.where(mask[:, w // 4 : 3 * w // 4].mean(axis=1) > 0.07)[0]
    if rows.size < 50 or mask.mean() > 0.85:
        return rgb
    y = int(rows[0])
    bottom = int(rows[-1]) + 1
    if view == "body":
        cols = np.where(mask[y:bottom].mean(axis=0) > 0.08)[0]
        if not cols.size:
            return rgb
        return rgb[y:bottom, cols[0] : cols[-1] + 1]
    band = mask[y + int(0.22 * (bottom - y)) : y + int(0.46 * (bottom - y))]
    cols = np.where(band.mean(axis=0) > 0.48)[0]
    if len(cols) < 40:
        return rgb
    span = cols[-1] - cols[0]
    centre = (cols[0] + cols[-1]) // 2
    half = int(span * 0.62)
    end = min(bottom, y + int(span * aspect * (1.43 if view == "front" else 1.16)))
    if end - y < 65:
        return rgb
    return rgb[y:end, max(0, centre - half) : min(w, centre + half)]


def sample(images):
    result = {}

    def tone(a, x, y, w=0.04, h=0.035):
        rows, cols = a.shape[:2]
        patch = a[
            int((y - h) * rows) : int((y + h) * rows),
            int((x - w) * cols) : int((x + w) * cols),
        ]
        if not patch.size:
            patch = a[int(y * rows), int(x * cols)].reshape(1, 1, 3)
        return "".join("%02x" % v for v in np.median(patch, axis=(0, 1)).astype(int))

    def width(a, fraction):
        row = a[int(len(a) * fraction)].astype(float)
        bg = (row[:3].mean(0) + row[-3:].mean(0)) / 2
        hits = np.where(np.linalg.norm(row - bg, axis=1) > 40)[0]
        return (hits[-1] - hits[0]) / len(row) if len(hits) > 3 else None

    if "front" in images:
        a = images["front"]
        if __package__:
            from .sculpt import fit_front
        else:
            from sculpt import fit_front
        result.update(fit_front(a))
        result.update(
            skin=tone(a, 0.38, 0.59),
            haircol=tone(a, 0.51, 0.12),
            iris=tone(a, 0.337, 0.453, 0.009, 0.009),
        )
        cheek, chin = width(a, 0.53), width(a, 0.77)
        if cheek and chin:
            result["jaw"] = float(np.clip((chin / cheek - 0.78) * 2, -0.65, 0.65))
            result["face_width"] = float(np.clip(cheek / 0.72, 0.91, 1.1))
    if "body" in images:
        a = images["body"]
        result.update(topcol=tone(a, 0.50, 0.32), jean=tone(a, 0.57, 0.57))
        waist, shoulders = width(a, 0.422), width(a, 0.23)
        if waist and shoulders:
            result["bulk"] = float(
                np.clip((waist / shoulders - 0.52) * 1.6, 0.06, 0.96)
            )
    if "side" in images:
        a = images["side"]
        bridge, tip = width(a, 0.45), width(a, 0.56)
        if bridge and tip:
            result["projection"] = float(np.clip((tip - bridge) * 0.15, -0.009, 0.012))
    return result


def read_views(folder):
    import bpy

    images = {}
    for view in ["front", "side", "body"]:
        path = folder / (view + ".png")
        if not path.is_file():
            continue
        image = bpy.data.images.load(str(path))
        try:
            aspect = image.size[0] / image.size[1]
            image.scale(384, 384)
            a = np.empty(384 * 384 * 4, dtype=np.float32)
            image.pixels.foreach_get(a)
            a = frame(a.reshape(384, 384, 4)[::-1].clip(0, 1), aspect, view)
            images[view] = (
                255
                * np.where(a <= 0.0031308, 12.92 * a, 1.055 * a ** (1 / 2.4) - 0.055)
            ).astype("uint8")
        finally:
            bpy.data.images.remove(image)
    return images
