"""Blend layers only within corresponding UV islands on compatible atlases."""
from pathlib import Path
import json
import numpy as np
from PIL import Image

def finish(root, roster):
    actors=json.loads(roster.read_text())
    elderly=next(p['id'] for p in actors if p['asset']=='Male_Adult_03')
    donor=next(p['id'] for p in actors if p['asset']=='Male_Adult_05')
    def tex(key,prop='color'):
        return np.array(Image.open(root/key/('1024_head_'+prop+'.jpg')).convert('RGB'),dtype=np.float32)
    def ramp(t):
        t=np.clip(t,0.,1.)
        return t*t*(3-2*t)
    def blend(a,b,f):
        return a+(b-a)*f[...,None]
    y,x=np.indices((1024,1024),dtype=np.float32)/1024
    u=abs(x-.5)
    aged=tex(elderly)
    for p in actors:
        if p['years']<55 and p['gear']!='beard':continue
        key=p['id']
        for chan in ('color','normal','rough'):
            a=tex(key,chan)
            if p['gear']=='beard':
                # Match sideburns and chin, keep lips, mouth cavity and nostrils.
                rise=.372-.12*ramp((u-.061)/.105)
                mask=ramp((y-rise)/.031)*ramp((.58-1.95*u*u-y)/.053)*ramp((.20-u)/.04)
                mouth=ramp((.425-y)/.013)*ramp((y-.387)/.012)*ramp((.092-u)/.031)
                patch=tex(donor,chan)
                if chan=='color':patch=patch*[.92,.96,1.01]+[10,11,13]
                a=blend(a,patch,mask*(1.-mouth))
            if chan=='color' and p["hair"]=="silver":
                if p['asset'].startswith('Female'):
                    # Lift the original scalp, including the strips under the
                    # translucent cards. Leave the eye and mouth atlas intact.
                    face=.148+.119*ramp((y-.115)/.21)
                    hair=np.maximum(ramp((u-face)/.052),ramp((.146-y)/.055))
                    hair*=ramp((.48-y)/.085)
                    t=a.mean(axis=2)
                    hair*=ramp((138-t)/41)
                    a=blend(a,np.stack((t*1.57+29,t*1.51+30,t*1.43+32),axis=-1),hair)
                    # Use only high-frequency detail, preserving the base face.
                    from PIL import ImageFilter
                    smooth=np.array(Image.fromarray(aged.astype('uint8')).filter(ImageFilter.GaussianBlur(4)))
                    brow=ramp((.21-u)/.055)*ramp((y-.14)/.04)*ramp((.247-y)/.026)
                    cheek=ramp((.206-u)/.045)*ramp((u-.06)/.06)*ramp((y-.306)/.015)*ramp((.46-y)/.065)
                    a+=np.clip(aged-smooth,-15,15)*(brow+.72*cheek)[...,None]
                else:
                    scalp=ramp((.254-y)/.079)*np.maximum(ramp((.149-y)/.067),ramp((u-.119)/.063))
                    g=a.mean(axis=2)
                    a=blend(a,np.stack((g+16,g+11,g+7),axis=-1),scalp*.73)
            image=Image.fromarray(np.clip(a,0,255).astype('uint8'))
            for size in (1024,512,256):
                dst=root/key/f'{size}_head_{chan}.jpg'
                image.resize((size,size), Image.Resampling.LANCZOS).save(dst,quality=94 if size==1024 else 87,subsampling=0)

if __name__=='__main__':
    import sys
    finish(*map(Path,sys.argv[1:]))
