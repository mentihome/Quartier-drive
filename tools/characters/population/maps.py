"""Prepare the three PBR resolutions from authorized, local Rocketbox source maps."""
import json
from pathlib import Path
from PIL import Image, ImageOps
import numpy as np

def map_set(source, out, person):
    out.mkdir(parents=True, exist_ok=True)
    for area in ('head','body','opacity'):
        for prop in ('color','normal','specular'):
            file = next(source.glob('*_'+area+'_'+prop+'.tga'),None)
            if not file: continue
            image=Image.open(file)
            if area=='opacity':
                image=image.convert('RGBA')
                if person['hair']=='silver':
                    alpha=image.getchannel('A')
                    image=ImageOps.colorize(image.convert('L'),(56,51,48),(253,247,231)).convert('RGBA')
                    image.putalpha(alpha)
            elif prop=='specular':
                image=image.convert('L').point(lambda x:max(93,212-x*1.38))
                prop='rough'
            elif prop=='normal':
                r,g,b=image.convert('RGB').split()
                image=Image.merge('RGB',(r,ImageOps.invert(g),b))
            else:
                pixels=np.array(image.convert('RGB'),np.float32)
                if area=='head':
                    pixels*=person['skin']
                    if person['years']>=60:
                        grey=pixels.mean(2)
                        neutral=(pixels.max(2)-pixels.min(2)<28)&(grey<115)
                        pixels[neutral]=pixels[neutral]*.75+[36,34,32]
                if area=='body':
                    r,g,b=np.moveaxis(pixels,2,0)
                    tint={'petrol':[.56,.94,.96],'sage':[.78,.93,.84],'plum':[1.09,.88,1.06],'work':[1.03,1,.92],'wine':[1.02,.98,.94],'track':[.97,.99,1.02]}[person['outfit']]
                    textile=(pixels.max(2)-pixels.min(2)<34)|(b>r*1.1)
                    pixels[textile]*=tint
                image=Image.fromarray(np.clip(pixels,0,255).astype('uint8'))
            for size in (1024,512,256):
                scaled=image.resize((size,size),Image.Resampling.LANCZOS)
                dst=out/f'{size}_{area}_{prop}'
                if area=='opacity':
                    scaled.save(dst.with_suffix('.png'),compress_level=3)
                else:
                    scaled.save(dst.with_suffix('.jpg'),quality=94 if size==1024 else 87,subsampling=0)
if __name__=='__main__':
    import sys
    for row in json.loads(Path(sys.argv[1]).read_text()):
        map_set(Path(sys.argv[2])/row['asset'],Path(sys.argv[3])/row['id'],row)
        print(row['id'],flush=True)
