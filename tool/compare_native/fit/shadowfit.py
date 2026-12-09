import math
# native darkening (g=255,240 averaged), at pt distances 0.5,1.5,... from the edge
nb=[0.012,0.012,0.012,0.012,0.012,0.008,0.008,0.006,0.004,0.004,0,0,0]
na=[0.004]+[0]*12
ns=[0.004]+[0]*10
R=24.0
def shadow(x,y,a,sig,dy):
    # circle radius R centred (0,dy), blurred by gaussian sig: numeric integral over disc
    if sig<0.05: return a if x*x+(y-dy)**2<=R*R else 0
    s=0; n=0; step=sig/3
    rng=int(3*sig/step)+1
    tot=0
    for i in range(-rng,rng+1):
        for j in range(-rng,rng+1):
            u=i*step; v=j*step; wgt=math.exp(-(u*u+v*v)/(2*sig*sig)); tot+=wgt
            if (x+u)**2+(y+v-dy)**2<=R*R: s+=wgt
    return a*s/tot
def err(a,sig,dy):
    e=0
    for k,v in enumerate(nb): e+=(shadow(0,R+0.5+k,a,sig,dy)-v)**2
    for k,v in enumerate(na): e+=(shadow(0,-R-0.5-k,a,sig,dy)-v)**2
    for k,v in enumerate(ns): e+=(shadow(R+0.5+k,0,a,sig,dy)-v)**2
    return e
best=None
for a in [x/1000 for x in range(8,20)]:
  for sig in [x/4 for x in range(1,25)]:
    for dy in [x/4 for x in range(0,25)]:
      e=err(a,sig,dy)
      if not best or e<best[0]: best=(e,a,sig,dy)
e,a,sig,dy=best
print("best a=%.3f sigma=%.2fpt dy=%.2fpt rms=%.4f"%(a,sig,dy,math.sqrt(e/37)))
print("blurRadius (flutter sigma=0.57735*r+0.5):",round((sig-0.5)/0.57735,2))
print("pred below",[round(shadow(0,R+0.5+k,a,sig,dy),3) for k in range(13)])
print("centre under glass",round(shadow(0,0,a,sig,dy),4))
