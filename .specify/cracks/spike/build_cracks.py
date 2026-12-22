"""Writes cracks.maxpat (cracks spike in Max); the script is gl_cracks.js, edited by hand."""
import json, os
HERE=os.path.dirname(os.path.abspath(__file__))
B=[];L=[];VER=dict(major=9,minor=1,revision=4,architecture='x64',modernui=1)
def box(id,text,x,y,w,ni,no,cls='newobj',**k):
    b=dict(id=id,maxclass=cls,numinlets=ni,numoutlets=no,patching_rect=[float(x),float(y),float(w),k.pop('h',22.)],**k)
    if no: b.setdefault('outlettype',['']*no)
    if text is not None: b['text']=text
    B.append({'box':b})
def c(s,o,d,i=0): L.append({'patchline':{'source':[s,o],'destination':[d,i]}})
def note(id,t,x,y,w,h=20.): box(id,t,x,y,w,1,0,'comment',h=h)
def bp(id,name,x,y,w,h,ni,no): box(id,None,x,y,w,ni,no,'bpatcher',h=h,name=name,viewvisibility=1,bgmode=1,border=1,enablehscroll=0,enablevscroll=0,offset=[0.,0.])

P=lambda f: open(os.path.join(HERE,f)).read()
def pix(id,name,f,dim,x,y):
    sub=dict(fileversion=1,appversion=VER,classnamespace='jit.gen',rect=[100.,100.,700.,600.],
      boxes=[{'box':dict(id='g%d'%i,maxclass='newobj',numinlets=0,numoutlets=1,outlettype=[''],patching_rect=[22.+58*i,30.,28.,22.],text='in %d'%(i+1))} for i in (0,1)]
       +[{'box':dict(id='g2',maxclass='codebox',code=P(f),fontface=0,fontname='<Monospaced>',fontsize=12.,numinlets=2,numoutlets=1,outlettype=[''],patching_rect=[22.,80.,620.,400.])},
         {'box':dict(id='g3',maxclass='newobj',numinlets=1,numoutlets=0,patching_rect=[22.,500.,35.,22.],text='out 1')}],
      lines=[{'patchline':dict(source=['g0',0],destination=['g2',0])},{'patchline':dict(source=['g1',0],destination=['g2',1])},{'patchline':dict(source=['g2',0],destination=['g3',0])}])
    box(id,'jit.gl.pix vsynth @name %s @adapt 0 @dim %s @type float32'%(name,dim),x,y,430,2,2,outlettype=['jit_gl_texture',''],patcher=sub)

note('t1','CRACKS: turn the render module ON. A drying film cracks; a wet band sweeps down, closes the cracks, and new ones form behind it.',30,12,740)
bp('rnd','vs_render.maxpat',30,40,95.,147.,1,1)
box('go','restart',150,45,60,2,1,'message'); note('t3','a new, uncracked film',215,45,240)
rows=(('heal','js',0,'Picture heals: cracks close where it is bright (try with Band at 0)'),('steer','js',0,'Picture steers: dark areas crack more finely'),('own','pic',0,'Use my picture (patch it into inlet 1 below)'),
 ('level','js',.5,'Level: how bright counts as bright, 0 to 1'),('band','js',9,'Band: wet sweeps per minute, 0 (off) to 60'),('shrink','js',.1,'Shrink: how hard the film pulls, 0 to 0.2'),
 ('bond','js',.05,'Bond: grip on the surface, 0.01 (large cells) to 0.2 (small)'),('dry','js',.02,'Dry: how fast the pull returns after healing, 0.002 to 0.2'),('run','js',.5,'Run: 0.3 long cracks, 1 scattered dashes'),
 ('width','js',1,'Width of the cracks, 0.1 to 3'),('spacing','js',22,'Spacing of the net, 16 to 60 px (starts over)'),('behind','line',.25,'Show the picture behind the cracks, 0 to 1'))
for i,(k,to,v,t) in enumerate(rows):
    y=72+i*24; tog=k in('own','heal','steer')
    box(k,None,150,y,22 if tog else 60,1,1 if tog else 2,'toggle' if tog else 'flonum',parameter_enable=0,outlettype=['int'] if tog else ['','bang'])
    note('n_'+k,t,215,y,400)
    box('p_'+k,'prepend '+(k if to=='js' else 'param '+k),620,y,130,1,1); c(k,0,'p_'+k); c('p_'+k,0,to)
    box('i_'+k,'loadmess %s'%v,760,y,90,1,1); c('i_'+k,0,k)
note('t2','Every second, then a 30 second summary (also saved to cracks_result.txt)',880,12,460)
for i in range(2): box('r%d'%i,'',880,40+i*26,600,2,1,'message'); c('rep',i,'r%d'%i)
box('rep','route 0 1',880,100,80,1,3)
note('tp','YOUR PICTURE: patch any Vsynth texture into inlet 1 (the right one) of this object, then turn on Use my picture',30,365,680)
box('draw','r draw',30,388,50,0,1,outlettype=['bang'])
pix('pic','ck_pic','codebox_pic.gen','64 36',30,418); c('js',3,'pic')
box('order','t b b',90,388,40,1,2,outlettype=['bang','bang']); c('draw',0,'order'); c('order',1,'js'); c('order',0,'pic')
box('rd','jit.gl.asyncread vsynth @enable 1',500,418,220,1,2,outlettype=['jit_matrix','']); c('pic',0,'rd')
box('pp','prepend pic',500,448,90,1,1); c('rd',0,'pp'); c('pp',0,'js')
box('js','v8 gl_cracks.js',30,478,560,1,5); c('go',0,'js'); c('js',4,'rep')
box('mesh','jit.gl.mesh ck_draw @draw_mode triangles @usebvh 0 @auto_normals 0 @auto_colors 0 @lighting_enable 0 @depth_enable 1 @blend_enable 0 @cull_face 0 @transform_reset 2',30,513,640,9,2)
c('js',1,'mesh',3); c('js',0,'mesh',0)
box('node','jit.gl.node vsynth @name ck_draw @capture 1 @type float32 @adapt 0 @dim 1280 720 @erase_color 0 0 0 0',30,548,620,1,3,outlettype=['jit_gl_texture','',''])
pix('line','ck_line','codebox_cracks.gen','1280 720',30,583); c('node',0,'line'); c('js',2,'line'); c('pic',0,'line',1)
note('pv1','The cracks',880,130,200); box('prev',None,880,150,640,1,2,'jit.pwindow',h=360.,outlettype=['jit_matrix',''],sync=0); c('line',0,'prev')
note('pv3','The cracks in the standard preview',290,618,240); bp('prev3','vs_preview.maxpat',290,638,236.,249.,1,1); c('line',0,'prev3')
note('pv2','The picture',30,618,200); bp('prev2','vs_preview.maxpat',30,638,236.,249.,1,1); c('pic',0,'prev2')
p=dict(fileversion=1,appversion=VER,classnamespace='box',rect=[60.,80.,1540.,900.],boxes=B,lines=L)
open(os.path.join(HERE,'cracks.maxpat'),'w').write(json.dumps({'patcher':p},indent=1))
ids={b['box']['id']:b['box'] for b in B}; assert len(ids)==len(B)
for l in L:
    (s,o),(d,i)=l['patchline']['source'],l['patchline']['destination']; assert o<ids[s]['numoutlets'] and i<ids[d]['numinlets'],l
print(len(B),'boxes',len(L),'cords ok')
