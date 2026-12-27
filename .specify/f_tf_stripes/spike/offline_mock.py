import sys, numpy as np
from pathlib import Path
R=Path(__file__).resolve().parents[3]
sys.path[:0]=[str(R/'tests/lib'),str(R/'tests/modules/tf_hatch')]
import tf_hatch_mirror as m
from PIL import Image, ImageDraw
W,H=640,360; F=np.float32
yy,xx=np.mgrid[0:H,0:W].astype(F)+0.5
# line field with two loops and one delta (half-turn defects)
def ang(cx,cy,s): return s*0.5*np.arctan2(yy-cy*H, xx-cx*W)
grad = ang(.28,.45,1)+ang(.72,.45,1)+ang(.5,.8,-1)+0.3
jxx=np.cos(grad)**2; jyy=np.sin(grad)**2; jxy=np.cos(grad)*np.sin(grad)
tex=np.stack([jxx,jxy*0.5+0.5,jyy,np.ones_like(jxx)],-1).astype(F)
aux=m.stage_e1(tex,aux_mode="unsigned_nearest")
def hatch(line=0.6, **kw):
    a=dict(length=0.5,grain=0.5,fill=m.fill_from_density(0.7)); a.update(kw)
    a2=m.stage_e2(aux,aux_mode="unsigned_nearest",**a)
    return m.stage_e3(a2,contrast=0.5,line=line,fill=a['fill'])[0][...,0]
# --- feedback stripes: smear along the line, then sharpen across it
ax=aux[...,0]; ay=aux[...,1]
def bil(img,px,py):
    px=np.clip(px-0.5,0,W-1.001); py=np.clip(py-0.5,0,H-1.001)
    i=px.astype(int); j=py.astype(int); fx=px-i; fy=py-j
    return (img[j,i]*(1-fx)+img[j,i+1]*fx)*(1-fy)+(img[j+1,i]*(1-fx)+img[j+1,i+1]*fx)*fy
def along(img,n=6,h=2.0):
    acc=img.copy()
    for sg in (1,-1):
        px,py,dx,dy=xx.copy(),yy.copy(),sg*ax,sg*ay
        for k in range(n):
            ix=np.clip(px.astype(int),0,W-1); iy=np.clip(py.astype(int),0,H-1)
            bx,by=ax[iy,ix],ay[iy,ix]; f=np.where(bx*dx+by*dy<0,-1,1); dx,dy=bx*f,by*f
            px=px+h*dx; py=py+h*dy; acc+=bil(img,px,py)
    return acc/(2*n+1)
def across(img,d,gain):
    nx,ny=-ay,ax
    near=(img+bil(img,xx+nx,yy+ny)+bil(img,xx-nx,yy-ny))/3
    far=(bil(img,xx+d*nx,yy+d*ny)+bil(img,xx-d*nx,yy-d*ny))/2
    return np.clip(0.5+gain*(near-far),0,1)
def stripes(iters,spacing=10):
    v=np.random.default_rng(1).random((H,W)).astype(F)
    out={}
    for it in range(1,max(iters)+1):
        v=across(along(v),spacing/2,3.0).astype(F)
        if it in iters: out[it]=v.copy()
    return out
s=stripes({4,12,40})
panels=[("1 hatch today (defaults, Line .6)",hatch()),
 ("2 Length 1, Density 1",hatch(length=1.0,fill=m.fill_from_density(1.0))),
 ("3 two marches in a row (no code idea, extra pass)",None),
 ("4 feedback stripes, 4 frames",s[4]),
 ("5 feedback stripes, 12 frames",s[12]),
 ("6 feedback stripes, 40 frames",s[40])]
p1=hatch(line=0.0,length=1.0,fill=m.fill_from_density(1.0))
p3=along(along(p1,8,3.0),8,3.0)
p3=np.clip((p3-p3.mean())*2.5+0.5,0,1); t=np.clip((p3-0.35)/0.3,0,1)
panels[2]=("3 second smear pass over the soft output",t)
sheet=Image.new('L',(W*2+8,(H+20)*3),40); d=ImageDraw.Draw(sheet)
for i,(name,im) in enumerate(panels):
    x=(i%2)*(W+8); y=(i//2)*(H+20)
    d.text((x+4,y+5),name,fill=255); sheet.paste(Image.fromarray((np.clip(im,0,1)*255).astype(np.uint8)),(x,y+20))
sheet.save('mock.png')
