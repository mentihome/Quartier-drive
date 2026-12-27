"""Optional German shorthand for profiles. Explicit controls take priority."""

ACTIVITIES = {
    "Grill": ("grill", "barbecue"),
    "Football": ("fussball", "fußball", "kick", "ballspiel"),
    "Garden": ("garten", "rasen", "laub", "pflanz"),
    "Craft": ("handwerk", "bauen", "umbau", "repar", "zimmer"),
    "Dance": ("party", "tanz", "musik", "fest"),
}


def complete(source):
    data = dict(source)
    years = float(data["years"])
    notes = []
    if "base" not in data:
        notes.append("Grundform aus Standardprofil")
    if "mobility" not in data:
        notes.append("Altersübliche Bewegung")
    if "head" not in data:
        notes.append("Kopfgrösse aus Körpergrösse")
    if "bulk" not in data:
        data["bulk"] = {"schmal": 0.15, "mittel": 0.37, "kräftig": 0.82}.get(
            str(data.get("build", "")).lower(), 0.37
        )
    clothing = str(data.get("clothing", "")).lower()
    for word, field, value in [
        ("kleid", "outfit", "dress"),
        ("tank", "outfit", "tank"),
        ("langarm", "outfit", "long"),
        ("pulli", "outfit", "long"),
        ("karo", "pattern", "check"),
        ("weste", "pattern", "vest"),
        ("jeans", "hem", 0.13),
        ("shorts", "hem", 0.60),
        ("brille", "accessory", "glasses"),
        ("mütze", "accessory", "beanie"),
        ("cap", "accessory", "cap"),
        ("helm", "accessory", "helmet"),
    ]:
        if word in clothing:
            data.setdefault(field, value)
    interests = (
        str(data.get("favorites", "")) + " " + str(data.get("skills", ""))
    ).lower()
    if data.get("activity", "auto") == "auto":
        data["activity"] = next(
            (
                act
                for act, words in ACTIVITIES.items()
                if any(w in interests for w in words)
            ),
            "Gesture",
        )
    if years < 2:
        data["activity"] = "Gesture"
    if years < 18 and data["activity"] == "Grill":
        data["activity"] = "Smile"
    data["assumptions"] = notes
    return data
