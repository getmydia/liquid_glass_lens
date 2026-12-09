import os
import sys, json, numpy as np
from scipy.optimize import least_squares
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from pngload import load
S=2; R=48.0
G=[0,8,16,24,32,40,48,56,64,80,96,112,128,144,160,176,192,208,224,232,240,248,252,255]
w,h,P=load(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'captures', 'mac-calibration.png'))
data=[]
for i,g in enumerate(G):
    cx=((i%6)*70+35)*S; cy=(40+(i//6)*74+37)*S
    for py in range(cy-50,cy+50):
        for px in range(cx-50,cx+1):
            data.append((g/255, px+0.5-cx, py+0.5-cy, P(px,py)[0]/255))
D=np.array(data); g,X,Y,V=D.T
def body(g,c): return c[0]+c[1]*g+c[2]*g*g
names=['c0','c1','c2','ox','oy','S','w','Gl','tau','Bl','kt','kb','Vr','ss','Db','taub','pt']
def model(p,g,X,Y):
    c0,c1,c2,ox,oy,Sp,wd,Gl,tau,Bl,kt,kb,Vr,ss,Db,taub,pt=p
    x=X-ox; y=Y-oy; r=np.hypot(x,y); inside=R-r
    nx=x/np.maximum(r,1e-6); ny=y/np.maximum(r,1e-6)
    b=body(g,(c0,c1,c2))
    top=np.maximum(-ny,0)**pt; bot=np.maximum(ny,0)**pt
    rg=np.exp(-(inside/wd)**2); gl=np.exp(-np.maximum(inside,0)/tau)
    light=(Sp*rg+Gl*gl)
    v=b+top*light*(1-kt*b)+bot*Bl*light*(1-kb*b)
    v-= b*Vr*(r/R)**2
    v-= ss*np.abs(nx)**3*rg
    v-= b*Db*bot*np.exp(-np.maximum(inside,0)/taub)
    return v
p0=[0.1247,0.9539,-0.3618,0,0,0.15,1.5,0.04,6,1,0.5,0.9,0.02,0.01,0.03,10,2]
lo=[-1,-1,-2,-3,-3,0,0.3,0,0.5,0,-2,-2,-0.5,-0.5,-0.5,0.5,0.5]
hi=[1,2,2,3,3,2,6,1,40,3,3,3,0.5,0.5,0.5,60,8]
def mask(p):
    ox,oy=p[3],p[4]; r=np.hypot(X-ox,Y-oy); return (R-r)>1.5
m=mask(p0)
for it in range(3):
    f=lambda p: (model(p,g[m],X[m],Y[m])-V[m])*255
    res=least_squares(f,p0,bounds=(lo,hi))
    p0=res.x; m=mask(p0)
r=(model(p0,g[m],X[m],Y[m])-V[m])*255
print('pixels',m.sum(),'rms %.2f max %.2f p99 %.2f'%(np.sqrt((r**2).mean()),np.abs(r).max(),np.percentile(np.abs(r),99)))
for n,v in zip(names,p0): print(' %5s %.4f'%(n,v))
json.dump(dict(zip(names,list(p0))),open('fit2d.json','w'))
