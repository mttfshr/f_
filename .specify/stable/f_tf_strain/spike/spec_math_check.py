"""Offline math check behind four specs: f_tf_strain, f_tf_author, f_tf_mix, f_stipple spec_tensor.
2026-12-24, Claude. Prints numbers; not a test, and not a mirror of any codebox. Run:
  uv run --no-project --with numpy python .specify/stable/f_tf_strain/spike/spec_math_check.py
"""
import numpy as np
rng=np.random.default_rng(0)
def eig(J):
    a,b,c=J; t=a+c; r=np.hypot(a-c,2*b); return t,(t+r)/2,(t-r)/2,np.where(t>1e-12,r/np.maximum(t,1e-12),0),.5*np.arctan2(2*b,a-c)
def strain(ux,uy,vx,vy):
    sxx,syy,sxy=ux,vy,(uy+vx)/2
    p=abs(sxx+syy)/2; d=np.hypot((sxx-syy)/2,sxy); E=p+d
    return E/2-(sxx-syy)/4, -sxy/2, E/2+(sxx-syy)/4
print("STRAIN  name trace coh structure_axis_deg(theta+90)")
for n,g in dict(shear=(0,1,0,0),stretch_x=(1,0,0,-1),expand=(1,0,0,1),contract=(-1,0,0,-1),rotate=(0,-1,1,0),stretch_x_only=(1,0,0,0)).items():
    t,l1,l2,c,th=eig(tuple(np.array(float(x)) for x in strain(*g))); print(n,round(float(t),3),round(float(c),3),round(float(np.degrees(th)+90)%180,1))
g=rng.normal(size=(4,200000)); t,l1,l2,c,th=eig(strain(*g)); print("random min lambda2",l2.min(),"coh max",c.max())
S=np.stack([np.stack([g[0],(g[1]+g[2])/2],-1),np.stack([(g[1]+g[2])/2,g[3]],-1)],-2); w,v=np.linalg.eigh(S)
s=v[:,:,1]; k=np.stack([np.cos(th+np.pi/2),np.sin(th+np.pi/2)],-1); print("structure axis vs most-stretched eigvec, min |cos|",abs((s*k).sum(-1)).min())
# rotation invariance
a=.7;R=np.array([[np.cos(a),-np.sin(a)],[np.sin(a),np.cos(a)]]); G=g.reshape(2,2,-1); G2=np.einsum('ij,jkn,lk->iln',R,G,R)
t2,_,_,c2,th2=eig(strain(G2[0,0],G2[0,1],G2[1,0],G2[1,1])); print("rot invariance trace,coh",abs(t-t2).max(),abs(c-c2).max(),"axis",abs(np.sin(th2-th-a)).max())
# author
print("AUTHOR winding, coh range")
def author(x,y,sites,ang):
    z=np.exp(2j*ang)*np.ones_like(x,dtype=complex); co=np.ones_like(x)
    for (sx,sy,k) in sites:
        w=(x-sx)+1j*(y-sy); r=abs(w); z=z*(w/np.maximum(r,1e-9))**int(round(2*k)); co=co*r*r/(r*r+.02**2)
    return z,co
for k in(.5,-.5,1,-1):
    f=np.linspace(0,2*np.pi,721); z,_=author(.5+.1*np.cos(f),.5+.1*np.sin(f),[(.5,.5,k)],.3); d=np.angle(z[1:]/z[:-1]); print(k,"measured",round(d.sum()/4/np.pi,4),"max step rad",round(abs(d).max(),4))
f=np.linspace(0,2*np.pi,2001); z,_=author(.5+.4*np.cos(f),.5+.4*np.sin(f),[(.4,.5,.5),(.6,.5,-.5)],0); print("pair total",round(np.angle(z[1:]/z[:-1]).sum()/4/np.pi,4))
# mix
print("MIX: picture trace T, authored trace 1, perpendicular axes, equal mix; coherence and which wins")
def ten(tr,co,th): return np.array([tr/2*(1+co*np.cos(2*th)),tr/2*co*np.sin(2*th),tr/2*(1-co*np.cos(2*th))])
for T in(1,5,64):
    A=ten(T,.9,0);B=ten(1,.9,np.pi/3); m=.5*A+.5*B; t,_,_,c,th=eig(m); cA=A/(1+T);cB=B/2; m2=.5*cA+.5*cB; _,_,_,c2,th2=eig(m2); print(T,"plain axis",round(float(np.degrees(th)),1),"| levelled E/(1+E) axis",round(float(np.degrees(th2)),1))
# stipple
print("STIPPLE local line direction error when one global coordinate is rotated per pixel")
n=512;y,x=np.mgrid[0:n,0:n]/n
for span in(10,45,90):
    th=np.radians(span)*x
    al=x*np.cos(th)+y*np.sin(th); gy,gx=np.gradient(al,1/n); e=np.degrees(np.angle(np.exp(2j*(np.arctan2(gy,gx)-th)))/2); print(span,"deg turn across frame: mean |err|",round(abs(e).mean(),1),"max",round(abs(e).max(),1))
u=rng.random((2,400000)); w=rng.random(400000); 
for nme,h in(("average",.5*u[0]+.5*u[1]),("pick one",np.where(w<.5,u[0],u[1]))): print(nme,"share below .2:",round((h<.2).mean(),3))
