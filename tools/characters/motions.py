"""Action timings at 24 fps. Shared by all compatible rigs."""

from math import pi, sin, cos


def actions(wheel, crawl, grill, years):
    clips = {
        "Idle": 96,
        "Walk": 28,
        "Run": 20,
        "Sit": 72,
        "Gesture": 56,
        "Talk": 64,
        "Smile": 52,
        "Concern": 54,
        "Dance": 48,
    }
    if not crawl:
        clips.update(
            Reach=32,
            Carry=64,
            Pickup=40,
            PutDown=40,
            OpenDoor=40,
            Eat=64,
            Drink=72,
            Football=42,
            Craft=36,
            Garden=60,
        )
    if not wheel and not crawl:
        clips["Jump"] = 20
    if grill:
        clips["Grill"] = 84
    if years < 12 and not wheel and not crawl:
        # Plant and lift must land on whole frames for both feet.
        # Shorter strides already increase cadence at a given speed.
        clips.update(Walk=24)
    return clips.items()


def expression(clip, t, intensity):
    g = (1 - cos(t * 2 * pi)) * 0.5
    talking = clip == "Talk"
    smile = (
        intensity
        * g
        * (
            1
            if clip in ("Smile", "Dance", "Gesture")
            else -0.55 if clip == "Concern" else 0.42 if talking else 0.09
        )
    )
    jaw = 0.004 * g if clip == "Eat" else 0
    if talking:
        # Distinct syllables, a pause and a softer second phrase.
        jaw = sum(
            amplitude * cos(pi * (t - centre) / (2 * width)) ** 2
            for centre, width, amplitude in (
                (.10, .09, .006), (.22, .10, .010), (.36, .085, .005),
                (.63, .115, .008), (.77, .08, .004), (.88, .095, .006),
            )
            if abs(t - centre) < width
        )
    return {
        "Jaw": (0, 0, -jaw),
        "Cheeks": (0, -smile * 0.002, smile * 0.008),
        "Brow": (0, 0, 0.005 * g if clip == "Concern" else 0.003 * smile),
    }


def bounce(name, g, u):
    if name == "Jump":
        return 0.29 * g
    if name == "Dance":
        return -0.036 * u * u
    if name in ("Pickup", "PutDown"):
        return -0.24 * g
    return 0


def accent(name, ph, A, X, Y, Z, wheel, crawl):
    g = (1 - cos(ph)) * 0.5
    if name == "Dance":
        A["spine01"] = Z(16 * sin(ph)) @ Y(9 * sin(ph))
    if name == "Garden":
        A["spine02"] = X(18 + 6 * sin(ph)) @ Z(24 * sin(ph))
    if name == "Craft":
        A["head"] = X(22 + 5 * sin(ph))
    if name == "OpenDoor":
        A["spine01"] = Z(23 * g)
    if wheel or crawl:
        return
    if name == "Football":
        A["upperleg01.R"] = X(24 - 81 * g)
        A["lowerleg01.R"] = X(54 - 98 * g)
        A["spine02"] = Y(-10 * g)
    if name in ("Jump", "Pickup", "PutDown", "Dance"):
        angle = (
            34 * g
            if name == "Jump"
            else 43 * g if name != "Dance" else 16 * abs(sin(ph))
        )
        for side in (".L", ".R"):
            A["upperleg01" + side] = X(-angle)
            A["lowerleg01" + side] = X(angle)
        if name in ("Pickup", "PutDown"):
            A["spine05"] = X(34 * g)
