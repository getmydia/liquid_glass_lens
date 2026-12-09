import zlib,struct,sys
def load(p):
    d=open(p,'rb').read();i=8;idat=b''
    while i<len(d):
        n,t=struct.unpack('>I4s',d[i:i+8]);c=d[i+8:i+8+n];i+=12+n
        if t==b'IHDR': w,h,bd,ct,_,_,il=struct.unpack('>IIBBBBB',c)
        elif t==b'IDAT': idat+=c
    bpp={2:3,6:4}[ct]*(bd//8);raw=zlib.decompress(idat);s=w*bpp;rows=[];prev=bytearray(s);o=0
    for y in range(h):
        f=raw[o];r=bytearray(raw[o+1:o+1+s]);o+=1+s
        for x in range(s):
            a=r[x-bpp] if x>=bpp else 0;b=prev[x];cc=prev[x-bpp] if x>=bpp else 0
            if f==1:r[x]=(r[x]+a)&255
            elif f==2:r[x]=(r[x]+b)&255
            elif f==3:r[x]=(r[x]+(a+b)//2)&255
            elif f==4:
                pp=a+b-cc;pa,pb,pc=abs(pp-a),abs(pp-b),abs(pp-cc)
                r[x]=(r[x]+(a if pa<=pb and pa<=pc else b if pb<=pc else cc))&255
        rows.append(r);prev=r
    st=bd//8
    return w,h,lambda x,y:tuple(rows[y][x*bpp+k*st] for k in range(3))
