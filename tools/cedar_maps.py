"""Seamless sawn boards, 1.28 m x 2.56 m. Original colour, relief and roughness."""
from pathlib import Path
import numpy as np
from scipy.ndimage import gaussian_filter
from PIL import Image

dest=Path(__file__).resolve().parents[1]/'game/world/homes'
rng=np.random.default_rng(147)
y,x=np.mgrid[0:1024,0:512]
def band(sy,sx):
    a=gaussian_filter(rng.standard_normal(x.shape),(sy,sx),mode='wrap')
    return a/a.std()
grain=band(36,.74)
shift=band(72,12)*1.4
knot=np.zeros_like(shift)
for i in range(14):
    u=(x-rng.integers(512)+256)%512-256
    v=(y-rng.integers(1024)+512)%1024-512
    radius=np.hypot(u,v*.54)
    shift+=u*.72*np.exp(-radius**2/360)
    knot+=np.exp(-radius**2/29)
ring=np.cos((x+shift)*np.pi*.5+.38*grain)
board=(x//64)
joint=np.minimum(x%64,63-x%64)
fibre=band(8,.37)
height=.23*grain+.11*ring+.12*fibre-.44*knot-2*np.exp(-joint)
gy,gx=np.gradient(height)
n=np.stack((-gx,gy,np.ones_like(gx)*1.7),axis=2)
n/=np.linalg.norm(n,axis=2,keepdims=True)
rough=.66+.053*fibre+.05*grain+.13*knot
color=1+.09*grain+.054*ring+.038*fibre-.31*knot+.05*band(61,21)+rng.uniform(-.13,.13,8)[board]
color*=1-.48*np.exp(-joint)
def write(name,a):
    Image.fromarray(np.clip(a*255,0,255).astype(np.uint8)).save(dest/(name+'.png'))
write('fir_colour',color[:,:,None]*np.array([.62,.438,.306]))
write('fir_relief',np.dstack([n*.5+.5,rough]))
