"""Author repeating height, grain, and roughness data. Offline only (numpy, Pillow)."""
from pathlib import Path
import numpy as np
from PIL import Image

dest = Path(__file__).resolve().parents[1] / 'game/world/summer'
rng = np.random.default_rng(517)
size = 512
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


fine = noise(512, 512)
pebble = noise(190, 190)
base = noise(8, 8)
grain = noise(256, 12) + .6*noise(65, 5)
wood = .4*grain + .14*np.sin(2*np.pi*(x*79 + noise(12, 3)))
bake('timber', .2*wood, .65+wood+.08*fine, .69+.25*grain)
bake('lime', .13*fine+.08*pebble, .72+.13*base+.13*fine, .83+.18*pebble)
bake('gravel', .23*pebble+.13*fine, .59+.21*base+.28*pebble+.22*fine, .78+.28*pebble)
blade = noise(435, 165)+.46*noise(126, 97)
bake('meadow', .22*blade, .61+.41*blade+.22*base+.15*noise(43, 43), .8+.15*fine)
rib = np.cos(x*2*np.pi*14)
row = (y*10) % 1
tile = .13*rib + .3*row - .22*(row < .05)
bake('clay', tile, .5+.5*tile+.08*fine+.14*noise(14, 10), .7-.14*rib)
