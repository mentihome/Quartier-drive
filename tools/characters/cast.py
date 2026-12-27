"""Private profile input and reproducible build parameters."""

from pathlib import Path
import sys, json, re
from references import read_views, sample
from description import complete

root, tag = sys.argv[sys.argv.index("--") + 1 :]
if not re.fullmatch("[0-9]{2,6}", tag):
    raise ValueError("Numeric file ID required")
root = Path(root).resolve()
D = str(root / "data") + "/"
profile = json.loads((root / "profiles" / (tag + ".json")).read_text(encoding="utf8"))
profile = complete(profile)
views = read_views(root / "references" / tag)
profile["missing"] = [k for k in ["front", "side", "body"] if k not in views]
if profile.get("auto", True):
    profile.update(sample(views))
years = float(profile["years"])
age = min(1, max(0, (years - 5) / 13))
height = float(profile["height"])
if not (0.5 <= height <= 2.4 and 0 <= years <= 120):
    raise ValueError("Age or height out of range")
head = float(profile.get("head", min(1.82, max(1, 1.8 / height) ** 0.6)))
female = profile.get("base") == "feminine"
bulk = float(profile.get("bulk", 0.36))
jaw = float(profile.get("jaw", 0))
nose = float(profile.get("nose", 0.15))
hem = float(profile.get("hem", 0.55))
chair = profile.get("mobility") == "wheel"
infant = profile.get("mobility") == "crawl" or (years < 2 and not chair)
profile["mobility"] = "wheel" if chair else "crawl" if infant else "walk"
profile["playable"] = years >= 18
style = profile.get("style", "short")
outfit = profile.get("outfit", "tee")
pattern = profile.get("pattern", "plain")
accessory = profile.get("accessory", "none")
beard = profile.get("beard", "none")
bearded = beard != "none"
grilling = years >= 18 and not chair and not infant
stocky = bulk >= 0.75 and not female and age == 1
skin, haircol, iris, topcol, jean = [
    profile.get(key, default).lstrip("#")
    for key, default in zip(
        ["skin", "haircol", "iris", "topcol", "jean"],
        ["c68966", "492e22", "584133", "425775", "354159"],
    )
]
stage = root / "build" / tag
stage.mkdir(exist_ok=True, parents=True)
