import json, math
exec(open('calfit2.py').read().split('for deg')[0])
N = json.load(open('native-cal.json'))
c=[0.1247, 0.9539, -0.3618]; T=lambda l:c[0]+c[1]*l+c[2]*l*l
cl=lambda v:min(max(v,0),1)
unc=[o for o in N[24:] if all(2<v<253 for v in o['body'])]
def run(W,deg,cells_fit):
    A=[];y=[]
    for o in cells_fit:
        g=[v/255 for v in o['ground']]; L=sum(a*b for a,b in zip(W,g))
        for ch in range(3): A.append([(g[ch]-L)*L**k for k in range(deg+1)]); y.append(o['body'][ch]/255-T(L))
    K=solve(A,y)
    def pred(g):
        L=sum(a*b for a,b in zip(W,g)); k=sum(kk*L**i for i,kk in enumerate(K)); return [cl(T(L)+k*(x-L)) for x in g]
    out=[]
    for cells in (unc,N[24:]):
        r=[255*p-o['body'][i] for o in cells for i,p in enumerate(pred([v/255 for v in o['ground']]))]
        out.append("rms %.2f max %.2f"%(math.sqrt(sum(x*x for x in r)/len(r)),max(map(abs,r))))
    return K,out,pred
for W in [(.2126,.7152,.0722),(.299,.587,.114)]:
    for deg in (0,1,2):
        K,out,_=run(W,deg,unc); print(W,deg,[round(k,3) for k in K],out)
K,out,pred=run((.2126,.7152,.0722),1,unc)
for o in N[24:]:
    p=[round(255*v) for v in pred([v/255 for v in o['ground']])]
    print(o['ground'],[round(v) for v in o['body']],p,[p[i]-round(o['body'][i]) for i in range(3)], "UNC" if o in unc else "")
