import glob
from PIL import Image
C={'OK':(30,132,73),'ALERTE':(185,119,14),'ECHEC':(146,43,33),'INFO':(93,109,126)}
for f in ['rapport_i','rapport_sans','rap_f']:
    pages=sorted(glob.glob('pg/%s-*.png'%f)); tot={k:0 for k in C}; par={}
    for i,pg in enumerate(pages,1):
        for n,c in Image.open(pg).convert('RGB').getcolors(10**7):
            for k,v in C.items():
                if max(abs(a-b) for a,b in zip(c,v))<=6: tot[k]+=n; par.setdefault(k,{}).setdefault(i,0); par[k][i]+=n
    print(f,len(pages),tot,{k:max(d,key=d.get) for k,d in par.items()})
