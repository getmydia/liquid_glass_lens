import os
import sys, json, numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from pngload import load
S=2; R=48
G=[0,8,16,24,32,40,48,56,64,80,96,112,128,144,160,176,192,208,224,232,240,248,252,255]
_,_,N=load(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'captures', 'mac-calibration.png')); _,_,O=load(sys.argv[1])
ox=-0.26
rs=[]; worst=[]
for i,g in enumerate(G):
    cx=((i%6)*70+35)*S; cy=(40+(i//6)*74+37)*S; cr=[]
    for py in range(cy-50,cy+50):
        for px in range(cx-50,cx+1):
            r=np.hypot(px+0.5-cx-ox,py+0.5-cy)
            if R-r>1.5: cr.append(O(px,py)[0]-N(px,py)[0])
    cr=np.array(cr); rs.append(cr)
    print('g%3d body native %3d ours %3d  rms %.2f max %d'%(g,N(cx,cy)[0],O(cx,cy)[0],np.sqrt((cr**2).mean()),np.abs(cr).max()))
a=np.concatenate(rs); print('ALL greys: rms %.2f p99 %.1f max %d'%(np.sqrt((a**2).mean()),np.percentile(np.abs(a),99),np.abs(a).max()))
# shadow below, 255 cell
i=23; cx=((i%6)*70+35)*S; cy=(40+(i//6)*74+37)*S
print('shadow below native',[N(cx,cy+49+d)[0] for d in range(0,24,2)])
print('shadow below ours  ',[O(cx,cy+49+d)[0] for d in range(0,24,2)])
print('side native',[N(cx-49-d,cy)[0] for d in range(0,12,2)],'ours',[O(cx-49-d,cy)[0] for d in range(0,12,2)])
cres=[]
for i in range(24,54):
    cx=((i%6)*70+35)*S; cy=(40+(i//6)*74+37)*S
    n=N(cx,cy); o=O(cx,cy); d=[o[k]-n[k] for k in range(3)]; cres+=d
    print('colour',i,'native',n,'ours',o,'diff',d)
c=np.array(cres); print('colours centre rms %.2f max %d'%(np.sqrt((c**2).mean()),np.abs(c).max()))
