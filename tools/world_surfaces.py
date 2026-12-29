"""Author repeating height, grain, and roughness data. Offline only (numpy, Pillow)."""
from pathlib import Path
import numpy as np
from PIL import Image

dest = Path(__file__).resolve().parents[1] / 'game/world/summer'
rng = np.random.default_rng(517)
size = 1024
y, x = np.mgrid[:size, :size] / size


def noise(w, h):
    # Periodic interpolation over a padded tile
    a = rng.random((h, w)).astype('float32')
    img = Image.fromarray(np.tile(a, (3, 3))).resize((3*size, 3*size), Image.Resampling.BICUBIC)
    return np.asarray(img)[size:2*size, size:2*size] - .5


def bake(name, height, value, roughness):
    u, v = [np.roll(height, 1, axis) - np.roll(height, -1, axis) for axis in (1, 0)]
    data = np.stack([.5 + u, .5 + v, value, roughness], axis=-1)
    Image.fromarray((data.clip(.01, .99) * 255).astype('uint8')).save(dest / (name + '.png'))


# One tile spans two metres on walls and paving. All inputs are periodic.
fine = noise(1024, 1024)
pebble = noise(295, 295)
base = noise(8, 8)
grain = noise(390, 14) + .58*noise(65, 5)
# Fibre swirls and alternating earlywood/latewood rings on split larch.
warp = .47*noise(12, 4)+.11*noise(28, 12)
rings = np.sin(2*np.pi*(x*85 + warp + .075*grain))
wood = .30*grain + .095*rings + .12*noise(16, 2)
bake('timber', .21*wood+.025*fine, .68+wood+.07*fine, .72+.18*grain-.08*rings)
# Roughcast plaster with aggregate, limewash and small pitted recesses.
pores = np.maximum(0, -pebble-.31)
plaster = .105*fine+.083*pebble-.22*pores
bake('lime', plaster, .70+.092*base+.095*fine-.32*pores, .83+.14*pebble)
# Two aggregate scales and subtly polished binder on the approach.
chip = noise(183, 183)
stone = np.clip((chip+.22*pebble+.08)*3.2,0,1)
binder = .13*pebble+.07*fine+.079*stone
bake('gravel', binder, .605+.085*base+.11*chip+.16*pebble+.19*fine+.08*stone,
     .76+.13*stone+.12*fine-.1*base)
# Interleaved bent blades and patches of shorter grass.
blade = noise(847, 260)+.52*noise(158, 95)
thatch = noise(43, 43)
bake('meadow', .165*blade+.08*fine, .64+.39*blade+.16*base+.16*thatch+.1*fine, .8+.15*fine)
# Drainage channels, staggered tile edges and ceramic colour variation.
row = (y*6) % 1
u = (x*7 + .5*(np.floor(y*6)%2)) % 1
rib = np.cos(u*2*np.pi)
tile = .11*rib + .24*row - .19*(row < .032) - .07*(u < .025)
bake('clay', tile, .58+.54*tile+.08*fine+.15*noise(7, 6), .70-.095*rib+.07*pebble)
