import json, math
N = json.load(open('native-cal.json'))
G=[(o['ground'][0]/255, o['body'][0]/255) for o in N[:24]]
def solve(A,y):
    n=len(A[0]); M=[[sum(r[i]*r[j] for r in A) for j in range(n)]+[sum(r[i]*v for r,v in zip(A,y))] for i in range(n)]
    for i in range(n):
        p=max(range(i,n),key=lambda r:abs(M[r][i])); M[i],M[p]=M[p],M[i]
        for r in range(n):
            if r!=i:
                f=M[r][i]/M[i][i]; M[r]=[a-f*b for a,b in zip(M[r],M[i])]
    return [M[i][n]/M[i][i] for i in range(n)]
for deg in (2,3,4):
    c=solve([[g**k for k in range(deg+1)] for g,_ in G],[b for _,b in G])
    f=lambda g:sum(ci*g**k for k,ci in enumerate(c))
    r=[255*(f(g)-b) for g,b in G]
    print(deg,[round(x,4) for x in c],"rms %.2f max %.2f"%(math.sqrt(sum(x*x for x in r)/len(r)),max(map(abs,r))))
    if deg==3: c3=c
f=lambda g:sum(ci*g**k for k,ci in enumerate(c3))
print("colours: ground -> native body | per-channel poly prediction")
for o in N[24:]:
    g=[v/255 for v in o['ground']]; pred=[round(255*f(v)) for v in g]
    print(o['ground'], [round(v) for v in o['body']], pred)
