"""Writes zigzag.maxpat (line spike, goal 2). Box helpers as in scratch/jammed/build_probe2.py."""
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
note('t1','LINE SPIKE: turn the render module ON and wait about 15 seconds. It checks itself, then plays.',30,12,640)
bp('rnd','vs_render.maxpat',30,40,95.,147.,1,1)
note('t2','Results (also saved to zigzag_result.txt next to this patch)',760,12,420)
box('rep','route '+' '.join(map(str,range(14))),760,420,560,1,15)
for i in range(14): box('r%d'%i,'',760,40+i*26,640,2,1,'message'); c('rep',i,'r%d'%i)
box('go','check',150,45,50,2,1,'message'); note('t3','run the check again',205,45,140)
for i,(k,cls,v,t) in enumerate((('segments','flonum',24,'Segments, 1 to 3000'),('radius','flonum',12,'Radius in pixels, 0.5 to 60'),
                                ('scene','toggle',0,'off = folding zigzag, on = closed loop'),('depth','toggle',1,'Depth test: turn off to see the seams it removes'))):
    y=80+i*28
    box(k,None,150,y,22 if cls=='toggle' else 60,1,1 if cls=='toggle' else 2,cls,parameter_enable=0,outlettype=['int'] if cls=='toggle' else ['','bang'])
    note('n_'+k,t,215,y,300)
    box('p_'+k,'prepend '+k,540,y,110,1,1); c(k,0,'p_'+k); c('p_'+k,0,'js')
    box('i_'+k,'loadmess %d'%v,660,y,80,1,1); c('i_'+k,0,k)
box('draw','r draw',30,230,50,0,1,outlettype=['bang'])
box('js','v8 lz_lines.js',30,270,560,1,6); c('draw',0,'js'); c('go',0,'js')
box('mesh','jit.gl.mesh lz_draw @draw_mode triangles @usebvh 0 @auto_normals 0 @auto_colors 0 @lighting_enable 0 @depth_enable 1 @blend_enable 0 @cull_face 0 @transform_reset 2',30,320,640,9,2)
c('js',2,'mesh',0); c('js',1,'mesh',3); c('js',0,'mesh',0)
box('node','jit.gl.node vsynth @name lz_draw @capture 1 @type float32 @adapt 0 @dim 1280 720 @erase_color 0 0 0 0',30,360,620,1,3,outlettype=['jit_gl_texture','',''])
code=open(os.path.join(HERE,'codebox_line.gen')).read()
sub=dict(fileversion=1,appversion=VER,classnamespace='jit.gen',rect=[100.,100.,700.,600.],
  boxes=[{'box':dict(id='g1',maxclass='newobj',numinlets=0,numoutlets=1,outlettype=[''],patching_rect=[22.,30.,28.,22.],text='in 1')},
         {'box':dict(id='g2',maxclass='codebox',code=code,fontface=0,fontname='<Monospaced>',fontsize=12.,numinlets=1,numoutlets=1,outlettype=[''],patching_rect=[22.,80.,550.,400.])},
         {'box':dict(id='g3',maxclass='newobj',numinlets=1,numoutlets=0,patching_rect=[22.,500.,35.,22.],text='out 1')}],
  lines=[{'patchline':dict(source=['g1',0],destination=['g2',0])},{'patchline':dict(source=['g2',0],destination=['g3',0])}])
box('pix','jit.gl.pix vsynth @name lz_line @adapt 0 @dim 1280 720 @type float32',30,400,430,1,2,outlettype=['jit_gl_texture',''],patcher=sub)
c('node',0,'pix'); c('js',3,'pix')
for k,x,src in (('cap',480,'node'),('comp',30,'pix')):
    box('a_'+k,'jit.gl.asyncread vsynth @enable 1',x,440,220,1,2,outlettype=['jit_matrix','']); c(src,0,'a_'+k); c('js',4,'a_'+k)
    box('q_'+k,'prepend '+k,x,470,110,1,1); c('a_'+k,0,'q_'+k); c('q_'+k,0,'js')
c('js',5,'rep')
note('pv1','The line',30,505,100); bp('prev','vs_preview.maxpat',30,525,236.,249.,1,1); c('pix',0,'prev')
note('pv2','The raw capture: color = endpoints',290,505,260); bp('prev2','vs_preview.maxpat',290,525,236.,249.,1,1); c('node',0,'prev2')
p=dict(fileversion=1,appversion=VER,classnamespace='box',rect=[60.,80.,1430.,820.],boxes=B,lines=L)
open(os.path.join(HERE,'zigzag.maxpat'),'w').write(json.dumps({'patcher':p},indent=1))
ids={b['box']['id']:b['box'] for b in B}; assert len(ids)==len(B)
for l in L:
    (s,o),(d,i)=l['patchline']['source'],l['patchline']['destination']; assert o<ids[s]['numoutlets'] and i<ids[d]['numinlets'],l
json.load(open(os.path.join(HERE,'zigzag.maxpat'))); print(len(B),'boxes',len(L),'cords ok')
