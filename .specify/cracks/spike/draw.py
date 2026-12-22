"""Draws sim_<case>.json through a NumPy copy of codebox_cracks.gen, taking the nearest segment per pixel as the depth test does."""
import json,sys,numpy as np
from PIL import Image,ImageDraw
W,H,S=1280,720,2
def pic(q,light,behind):
    w,h=W//S,H//S; X,Y=np.meshgrid((np.arange(w)+.5)*S,(np.arange(h)+.5)*S); D=np.full((h,w),1e9); R=np.zeros((h,w))
    q=np.float32(q); ka,kb=q[:,0]*256,q[:,2]*256; ra,rb=np.floor(ka)/8,np.floor(kb)/8
    A=np.stack([(ka%1*1.5-.25)*W,(q[:,1]*1.5-.25)*H,(kb%1*1.5-.25)*W,(q[:,3]*1.5-.25)*H],1); m=max(ra.max(),rb.max())+2
    for (ax,ay,bx,by),r0,r1 in zip(A,ra,rb):
        x0,x1=[int(np.clip(v/S,0,w)) for v in (min(ax,bx)-m,max(ax,bx)+m+S)]; y0,y1=[int(np.clip(v/S,0,h)) for v in (min(ay,by)-m,max(ay,by)+m+S)]
        if x0>=x1 or y0>=y1: continue
        x,y=X[y0:y1,x0:x1],Y[y0:y1,x0:x1]; dx,dy=bx-ax,by-ay; t=np.clip(((x-ax)*dx+(y-ay)*dy)/max(dx*dx+dy*dy,1e-6),0,1)
        d=np.hypot(x-ax-t*dx,y-ay-t*dy); k=d<D[y0:y1,x0:x1]; D[y0:y1,x0:x1][k]=d[k]; R[y0:y1,x0:x1][k]=(r0+(r1-r0)*t)[k]
    v=np.clip(.5-(D-R)/S,0,1)
    if behind:
        cx,cy=light
        f=lambda a,b,r:np.clip((r+50-np.hypot(X-a,Y-b))/100,0,1); s=lambda u:u*u*(3-2*u)
        v=np.maximum(v,.3*np.maximum(s(f(640+cx,360+cy,190)),s(f(640-cx,360-cy,150))))
    return Image.fromarray(np.uint8(v*255))
cases=sys.argv[1:]; out=None
for r,c in enumerate(cases):
    J=json.load(open(f'sim_{c}.json'))[1:]
    if out is None: out=Image.new('L',(len(J)*490,len(cases)*300),60); d=ImageDraw.Draw(out)
    for k,o in enumerate(J):
        out.paste(pic(o['q'],o['light'],c in('heal','both','steer')).resize((484,272),Image.LANCZOS),(k*490,r*300+22)); d.text((k*490+4,r*300+5),f"{c}, frame {o['f']}",fill=255)
out.save('sheet_max.png')
