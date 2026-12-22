"""Stills of the growing line beside the library's own labyrinths -> grow_sheet.png"""
import json
from pathlib import Path
from PIL import Image, ImageDraw
H=Path(__file__).parent; M=H.parents[2]/'package/media'; w,h=640,360
def still(name,k,width=5):
    X,Y=json.load(open(H/f'grow_{name}.json'))[str(k)]
    im=Image.new('L',(1280,720)); P=list(zip(X,Y)); P+=P[:2]
    ImageDraw.Draw(im).line(P,fill=255,width=width*2 if width<4 else width,joint='curve')
    return im.resize((w,h),Image.LANCZOS).convert('RGB')
def lib(f):
    im=Image.open(M/f).convert('RGB'); s=max(w/im.width,h/im.height); im=im.resize((round(im.width*s),round(im.height*s))); return im.crop((0,0,w,h))
rows=[[('even, step 300',still('even',300)),('even, step 600',still('even',600)),('even, step 4000',still('even',4000))],
 [('stiff',still('stiff',4000)),('loose',still('loose',4000)),('fine',still('fine',4000))],
 [('grows at bends, step 600',still('bends',600)),('picture (two bright blobs), step 600',still('picture',600)),('picture, step 1200',still('picture',1200))],
 [('LIBRARY: f_gs Maze',lib('f_gs_regime_1.png')),('LIBRARY: f_ks',lib('thumbs/f_ks_thumb.png')),('LIBRARY: f_wc',lib('thumbs/f_wc_thumb.png'))]]
S=Image.new('RGB',(3*(w+8)+8,4*(h+30)+8),(70,70,70)); D=ImageDraw.Draw(S)
for j,r in enumerate(rows):
    for i,(t,im) in enumerate(r):
        x,y=8+i*(w+8),8+j*(h+30); D.text((x+2,y+4),t,fill=(255,255,255),font_size=16); S.paste(im,(x,y+24))
S.save(H/'grow_sheet.png')
